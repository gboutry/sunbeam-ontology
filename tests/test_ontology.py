"""Check the operator contracts using only the compiled AEL graph."""

from copy import deepcopy
from graphlib import CycleError
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

from assessments import (
    Capacity, availability, capacity, check_observation, dependencies,
    machine_index, reconcile, same_target,
)
from contracts import key, load_model


class Ontology(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.entities = {name: item["entity"] for name, item in load_model().items()}

    def examples(self, term):
        rows = self.entities[f"constraint.term_{term}"]["extra"]["examples"]
        return {row["id"]: row for row in rows}

    def test_decision_ownership(self):
        for name, entity in self.entities.items():
            if entity.get("subtype") != "responsibility":
                continue
            with self.subTest(decision=name):
                self.assertFalse({"domain", "owner", "guarantee"} & entity.get("extra", {}).keys())
                rule = entity["body"]["Decision"]
                motivations = {ref["kind"]: ref for ref in rule["motivated_by"]}
                self.assertCountEqual([ref["kind"] for ref in rule["motivated_by"]],
                                      ["constraint", "invariant"])
                domain = self.entities[key(motivations["constraint"])]
                self.assertEqual(domain["subtype"], "domain")
                owner_ref, = rule["governs"]
                component = self.entities[key(owner_ref)]
                self.assertIn(component["subtype"], {"orchestrator", "operator", "payload"})
                owner = component["body"]["Component"]
                self.assertIn(motivations["invariant"], owner["preserves"])

    def test_product_goals(self):
        goals = {entity["key"]["id"]: entity for entity in self.entities.values()
                 if entity.get("subtype") == "product_goal"}
        groups = {
            "outcome": {
                "cloud_deployment", "cloud_expansion", "infrastructure_integration",
                "decommissioning", "high_availability", "maintenance", "backup_recovery",
                "management_plane_lifecycle", "refresh_upgrade", "release_management",
                "configuration_management", "feature_lifecycle", "observability",
                "validation", "performance_capacity", "diagnostics", "resource_efficiency",
                "administrative_access", "security_compliance",
            },
            "management_contract": {
                "programmatic_management", "planning_approval", "operation_coordination",
                "audit_history", "predictable_change_execution",
            },
            "scope": {
                "cloud_boundary", "deployment_origin", "capability_provenance",
                "restricted_connectivity",
            },
        }
        self.assertEqual(set(goals), set.union(*groups.values()))
        for group, names in groups.items():
            for name in names:
                with self.subTest(goal=name):
                    goal = goals[name]
                    self.assertEqual(goal["extra"]["group"], group)
                    self.assertTrue(goal["extra"]["acceptance"].strip())
                    decision = goal["body"]["Decision"]
                    targets = {key(ref) for ref in decision["governs"]}
                    self.assertTrue({"component.orchestration", "component.sunbeam"} & targets)
                    if f"requirement.{name}" in self.entities:
                        self.assertIn(self.entities[f"requirement.{name}"]["key"],
                                      decision["motivated_by"])

    def test_scenario_paths(self):
        product = self.entities["component.sunbeam"]["body"]["Component"]
        self.assertEqual(len(product["satisfies"]), 13)
        for requirement in product["satisfies"]:
            self.assertEqual(self.entities[key(requirement)]["subtype"], "core_capability")
        paths = {}
        for name, entity in self.entities.items():
            if entity.get("subtype") != "core_capability":
                continue
            self.assertIn(entity["key"], product["satisfies"])
            for domain in entity["extra"]["domains"]:
                self.assertEqual(self.entities[key(domain)]["subtype"], "domain")
            for case in entity["extra"].get("scenarios", []):
                paths[case["id"]] = {flow["id"] for flow in case.get("workflows", [])}
                for ref in case.get("workflows", []):
                    with self.subTest(outcome=name, flow=key(ref)):
                        flow = self.entities[key(ref)]["body"]["Flow"]
                        self.assertIn(entity["key"], flow["satisfies"])
                        for decision in case["involves"]:
                            rule = self.entities[key(decision)]["body"]["Decision"]
                            guarantee, = (ref for ref in rule["motivated_by"]
                                          if ref["kind"] == "invariant")
                            self.assertIn(guarantee, flow["preserves"])
        self.assertEqual(set(paths), {"maintenance", "remove", "return", "join", "cache_change", "validate_boot"})
        self.assertEqual(paths["return"], {"cancel_maintenance", "leave_maintenance"})
        self.assertEqual(paths["validate_boot"], set())

    def test_shared_confirmation(self):
        for owner, local in (
            ("volume_operator", "cache_limit"),
            ("hypervisor_operator", "network_mapping"),
        ):
            entity = self.entities[f"component.{owner}"]
            self.assertFalse({"dependencies", "interfaces", "obligations"} & entity.get("extra", {}).keys())
            operator = entity["body"]["Component"]
            dependencies = {ref["id"] for ref in operator["uses"] if "target" not in ref}
            self.assertLessEqual({"juju", "snapd"}, dependencies)
            self.assertIn("snap_settings", {ref["id"] for ref in operator["consumes"]})
            guarantees = {ref["id"] for ref in operator["preserves"]}
            self.assertIn("confirm_effective_settings", guarantees)
            self.assertIn(local, guarantees)

    def test_shared_controller_and_multiple_roles(self):
        with tempfile.TemporaryDirectory() as root:
            spec = Path(root) / ".ael"
            shutil.copytree(Path(__file__).resolve().parents[1] / ".ael", spec,
                            ignore=shutil.ignore_patterns(".gen", "verification.k", "ael.pins"))
            path = spec / "topology_examples.k"
            text = path.read_text().replace("= _secondary_controller", "= _primary_controller")
            text = text.replace("assigned_role = [_storage_role]",
                                "assigned_role = [_storage_role, _compute_role, _network_role, _control_role]")
            path.write_text(text)
            subprocess.run(["ael", "--no-daemon", "check", "--strict"],
                           cwd=root, check=True, capture_output=True)
            refs = load_model(root)["constraint.term_machine_reference"]["entity"]["extra"]["examples"]
            self.assertEqual(len(machine_index(refs)), 2)
            self.assertEqual(len({r["in_model"]["managed_by"]["id"] for r in refs}), 1)
            self.assertEqual(len(refs[0]["refers_to"]["assigned_role"]), 4)

    def test_model_local_numbers(self):
        machines = self.examples("machine_reference")
        first = machines["region_one_reference"]
        second = machines["region_two_reference"]
        self.assertEqual(first["machine_number"], "0")
        self.assertEqual(first["machine_number"], second["machine_number"])
        self.assertEqual(first["refers_to"]["assigned_role"], second["refers_to"]["assigned_role"])
        placements = [unit["placed_on"]["id"] for unit in self.examples("unit").values()
                      if unit.get("runs")]
        self.assertEqual(placements, [first["refers_to"]["id"]])
        self.assertEqual(first["in_model"]["model_name"], second["in_model"]["model_name"])
        self.assertNotEqual(first["in_model"]["managed_by"], second["in_model"]["managed_by"])
        self.assertNotEqual(first["refers_to"]["id"], second["refers_to"]["id"])

    def test_overlapping_failures(self):
        reviews = self.examples("capacity_review")
        for review, expected in (
            ("planned_visit", True),
            ("degraded_visit", False),
            ("overlapping_removal", False),
        ):
            with self.subTest(review=review):
                result = capacity(reviews[review], self.examples("unit").values())
                self.assertEqual(result.worst >= reviews[review]["minimum_survivors"], expected)
                self.assertEqual(result.sufficient, expected)

    def test_accepted_revision_and_evidence(self):
        samples = self.examples("state_sample").values()
        assessments = self.examples("assessment")
        for case, check, expected in (
            ("cache_drift", "zero_limit", [False]),
            ("cache_applied", "zero_limit", [True]),
            ("interrupted_visit", "work_settled", []),
            ("boot_checks", "storage_check", [False]),
            ("boot_checks", "volume_boot_check", []),
            ("boot_checks", "image_boot_check", [True]),
        ):
            with self.subTest(case=case, check=check):
                window = assessments[case]
                revision = window["accepted_revision"]
                target = self.examples("expectation")[check]
                self.assertIn(target, revision["expects"])
                results = [
                    sample["observed_value"] == target["desired_value"]
                    for sample in samples
                    if sample["resource"] == revision["resource"]
                    and sample["for_revision"] == revision
                    and sample["checks"] == target
                    and window["since"] <= sample["observed_at"] <= window["as_of"]
                ]
                self.assertEqual(results, expected)
                status = "unknown" if not expected else "match" if expected[0] else "drift"
                self.assertEqual(reconcile(window, samples)[check], status)

    def test_boot_dependencies(self):
        for option, required in (("boot_image", "images"), ("boot_volume", "block_storage")):
            path = self.entities[f"requirement.{option}"]["extra"]
            self.assertEqual(key(path["option_for"]), "requirement.compute")
            self.assertEqual([edge["id"] for edge in path["depends_on"]], [required])
            service = self.entities[f"requirement.{required}"]["extra"]
            self.assertIn("identity", {dep["id"] for dep in service["depends_on"]})

    def test_provider_premises(self):
        owner = self.entities["component.orchestration"]["body"]["Component"]
        targets = {edge.get("target", edge)["id"] for edge in owner["uses"]}
        self.assertIn("juju", targets)
        self.assertNotIn("terraform", targets)
        self.assertNotIn("interface.deployment_apply", self.entities)
        expected = {
            "juju": ("application_model", "model_identity"),
            "kubernetes": ("node_scheduling", "node_observation"),
            "maas": ("machine_allocation", "allocation_identity"),
            "openstack": ("compute_placement", "compute_host_identity"),
            "snapd": ("snap_settings", "setting_fidelity"),
        }
        assumptions = {
            key(ref)
            for item in self.entities.values()
            for ref in item["body"].get("Invariant", {}).get("assumes", [])
        }
        exposed = set()
        providers = {}
        for entity in self.entities.values():
            if entity.get("subtype") == "external_system":
                for interface in entity["body"]["Component"]["implements"]:
                    exposed.add(key(interface))
                    contract = self.entities[key(interface)]
                    self.assertEqual(contract["subtype"], "provider_interface")
                    premise = contract["extra"]["premise"]
                    self.assertIn(key(premise), self.entities)
                    self.assertIn(key(premise), assumptions)
                    provider = entity["key"]["id"]
                    self.assertEqual((interface["id"], premise["id"]), expected[provider])
                    providers[interface["id"]] = provider
        self.assertEqual(set(providers.values()), set(expected))
        for entity in self.entities.values():
            component = entity["body"].get("Component", {})
            targets = {edge.get("target", edge)["id"] for edge in component.get("uses", [])}
            for interface in component.get("consumes", []):
                if interface["id"] in providers:
                    self.assertIn(providers[interface["id"]], targets)
        for entity in self.entities.values():
            if entity.get("subtype") == "provider_interface":
                self.assertIn(key(entity["key"]), exposed)

    def test_invalid_examples(self):
        for file, before, after in (
            ("responsibilities", 'motivated_by = [ref.constraint("availability"),',
             'motivated_by = [ref.constraint("availability"), ref.constraint("context"),'),
            ("responsibilities", 'ref.invariant("disruption_capacity")',
             'ref.constraint("context")'),
            ("responsibilities", 'governs = [ref.component("orchestration")]',
             'governs = [ref.component("orchestration"), ref.component("volume_operator")]'),
            ("responsibilities", 'governs = [ref.component("orchestration")]',
             'governs = [ref.constraint("context")]'),
            ("topology_examples", "managed_by = _primary_controller", "managed_by = _secondary_controller"),
            ("topology_examples", "placed_on = _region_one_member", "placed_on = _region_two_member"),
            ("topology_examples", "proposed_member = _member_c", "proposed_member = _region_two_member"),
            ("topology_examples", "lost_member = [_member_b]", "lost_member = [_region_two_member]"),
            ("topology_examples", "committed_member = [_member_c]", "committed_member = [_region_two_member]"),
            ("topology_examples", "verified_unit = [_replica_a1,", "verified_unit = [_volume_unit,"),
            ("topology_examples", "selects_region = _region_one", 'selects_region = ext.Region("other") {label = "other", in_cloud = ext.Cloud("other") {label = "other"}}'),
            ("topology_examples", 'label = "RegionTwo"\n    in_cloud = _example_cloud',
             'label = "RegionTwo"\n    in_cloud = ext.Cloud("foreign") {label = "other"}'),
            ("evidence_examples", 'observed_at = "2026-01-01T10:00:00Z"', ""),
            ("evidence_examples", 'criterion = ref.invariant("volume_ready")', 'criterion = ref.assumption("backend_response")'),
            ("topology_examples", "admits = _region_one_host", "admits = [_region_one_host, _region_two_host]"),
            ("topology_examples", "minimum_survivors = 1", "minimum_survivors = 0"),
            ("topology_examples", "refers_to = _region_one_member", "refers_to = _region_two_member"),
            ("topology_examples", "assigned_role = [_storage_role]", "assigned_role = [_storage_role, _region_controller_role]"),
            ("evidence_examples", "12:03:00+00:00", "12:03:00"),
        ):
            with self.subTest(change=after), tempfile.TemporaryDirectory() as root:
                spec = Path(root) / ".ael"
                shutil.copytree(Path(__file__).resolve().parents[1] / ".ael", spec,
                                ignore=shutil.ignore_patterns(".gen", "verification.k", "ael.pins"))
                path = spec / f"{file}.k"
                text = path.read_text()
                self.assertIn(before, text)
                path.write_text(text.replace(before, after, 1))
                result = subprocess.run(
                    ["ael", "--no-daemon", "check", "--strict"],
                    cwd=root, capture_output=True, text=True,
                )
                self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                self.assertIn("spec/schema", result.stdout + result.stderr)

    def test_retry_identity(self):
        connections = list(self.examples("connection").values())
        members = self.examples("membership")
        original = members["region_one_member"]
        self.assertEqual(len(connections), 2)
        self.assertTrue(same_target(original, connections, members.values(), "node-1"))
        self.assertFalse(same_target(original, connections, [], "node-1"))
        unscoped = [{"selects_cloud": c["selects_cloud"]} for c in connections]
        self.assertFalse(same_target(original, unscoped, members.values(), "node-1"))
        replacement = dict(original, admits=dict(original["admits"], id="replacement"))
        readmitted = dict(original, id="new_admission")
        for changed in (replacement, readmitted):
            self.assertFalse(same_target(original, connections, [changed], "node-1"))

    def test_unique_machine_numbers_per_model(self):
        references = list(self.examples("machine_reference").values())
        index = machine_index(references)
        self.assertEqual(len(index), 2)
        first = references[0]
        duplicate = dict(first, refers_to=self.examples("membership")["member_b"])
        with self.assertRaisesRegex(ValueError, "Ambiguous machine number"):
            machine_index([*references, duplicate])

    def test_capacity_evidence(self):
        units = self.examples("unit")
        cases = self.examples("capacity_review")
        plan = cases["planned_visit"]
        for name, result in (
            ("planned_visit", Capacity(True, 3, 1, True)),
            ("degraded_visit", Capacity(True, 2, 0, False)),
            ("overlapping_removal", Capacity(True, 2, 0, False)),
        ):
            self.assertEqual(capacity(cases[name], units.values()), result)

        stricter = dict(plan, minimum_survivors=2)
        self.assertEqual(capacity(stricter, units.values()), Capacity(True, 3, 1, False))
        member = self.examples("membership")["member_a2"]
        overlap = dict(plan, lost_member=[member], committed_member=[member])
        self.assertEqual(capacity(overlap, units.values()), Capacity(True, 2, 1, True))

        shared = deepcopy(units)
        for replica in ("replica_a1", "replica_a2", "replica_b"):
            shared[replica]["placed_on"]["admits"]["exposed_to"].append({"id": "power"})
        self.assertEqual(capacity(plan, shared.values()), Capacity(True, 3, 0, False))
        missing = deepcopy(units)
        del missing["replica_b"]["placed_on"]["admits"]["exposed_to"]
        self.assertEqual(capacity(plan, missing.values()), Capacity(True, 2, 0, False))
        del missing["replica_b"]["placed_on"]
        self.assertEqual(capacity(plan, missing.values()), Capacity(True, 2, 0, False))
        units = deepcopy(units)
        del units["replica_c"]["placed_on"]
        self.assertEqual(capacity(plan, units.values()), Capacity(False, 3, 1, False))

    def test_reconciliation_scope(self):
        cases = self.examples("assessment")
        samples = self.examples("state_sample")
        cache = cases["cache_applied"]
        visit = cases["interrupted_visit"]
        self.assertEqual(reconcile(cache, samples.values()),
                         {"zero_limit": "match", "cache_enabled": "match"})
        self.assertEqual(reconcile(cases["cache_drift"], samples.values()),
                         {"zero_limit": "drift", "cache_enabled": "match"})
        report = dict(samples["exclusion_report"], checks=self.examples("expectation")["work_settled"])
        foreign = dict(report, resource=self.examples("membership")["region_two_member"])
        stale = dict(report, observed_at="2026-01-01T10:59:00Z")
        self.assertEqual(reconcile(visit, [*samples.values(), foreign, stale]),
                         {"excluded": "match", "work_settled": "unknown"})
        proposal = dict(samples["new_flag"], observed_value=False,
                        for_revision=self.examples("intent_revision")["cache_proposal"])
        for value in (100, False):
            conflict = dict(samples["new_limit"], observed_value=value)
            self.assertEqual(reconcile(cache, [*samples.values(), proposal, conflict]),
                             {"zero_limit": "unknown", "cache_enabled": "match"})
        with self.assertRaisesRegex(ValueError, "Reversed evidence window"):
            reconcile(dict(visit, as_of="2026-01-01T10:02:00Z"), [])

    def test_availability(self):
        window = deepcopy(self.examples("assessment")["boot_checks"])
        paths = dependencies(self.entities)
        samples = deepcopy(self.examples("state_sample"))
        self.assertEqual(availability("boot_image", paths, window, samples.values()), (set(), set()))
        self.assertEqual(availability("boot_volume", paths, window, samples.values()),
                         ({"block_storage"}, {"boot_volume"}))
        samples["storage_result"]["observed_value"] = True
        boot = dict(samples["image_boot_result"], checks=self.examples("expectation")["volume_boot_check"],
                    resource=self.examples("region")["region_two"])
        samples["volume_boot_result"] = boot
        self.assertEqual(availability("boot_volume", paths, window, samples.values()),
                         (set(), {"boot_volume"}))
        boot["resource"] = self.examples("region")["region_one"]
        self.assertEqual(availability("boot_volume", paths, window, samples.values()), (set(), set()))
        samples["identity_result"]["observed_value"] = False
        revision = window["accepted_revision"]
        revision["expects"] = [c for c in revision["expects"] if c["id"] != "compute_check"]
        for option in ("boot_image", "boot_volume"):
            self.assertEqual(availability(option, paths, window, samples.values()),
                             ({"identity"}, {"compute"}))

    def test_dependency_cycles(self):
        entities = deepcopy(self.entities)
        entities["requirement.identity"]["extra"] = {
            "depends_on": [entities["requirement.compute"]["key"]]
        }
        with self.assertRaises(CycleError):
            dependencies(entities)

    def test_observation_scope(self):
        probe = self.examples("workload_observation")["backend_probe"]
        check_observation(self.entities, probe)
        with self.assertRaisesRegex(ValueError, "Unknown readiness criterion"):
            check_observation(self.entities, dict(probe, criterion=self.entities["invariant.cache_limit"]["key"]))
        with self.assertRaisesRegex(ValueError, "outside readiness scope"):
            check_observation(self.entities, dict(probe, criterion=self.entities["invariant.hypervisor_ready"]["key"]))
        with self.assertRaisesRegex(ValueError, "outside readiness scope"):
            check_observation(self.entities, dict(probe, observes=self.entities["component.hypervisor"]["key"]))

    def test_service_exposure(self):
        integrations = set()
        for entity in self.entities.values():
            if entity.get("subtype") == "service":
                for ref in entity["body"]["Component"]["satisfies"]:
                    kind = self.entities[key(ref)]["subtype"]
                    self.assertIn(kind, {"capability", "option"})
                    if kind == "capability":
                        integrations.add(ref["id"])
        self.assertEqual(integrations, {"identity", "images", "compute", "block_storage"})

        service = self.entities["component.block_storage_service"]["body"]["Component"]
        worker = self.entities["component.volume_worker"]
        self.assertIn(worker["key"], [edge["target"] for edge in service["uses"]])
        self.assertIn(self.entities["requirement.block_storage"]["key"], service["satisfies"])
        body = worker["body"]["Component"]
        self.assertEqual(key(body["parent"]), "component.volume_snap")
        self.assertIn(self.entities["component.storage_backend"]["key"], body["uses"])
        config = self.entities["interface.volume_configuration"]["key"]
        self.assertIn(config, body["implements"])
        operator = self.entities["component.volume_operator"]["body"]["Component"]
        self.assertIn(config, operator["consumes"])
        self.assertIn({"target": worker["key"], "via": [config]}, operator["uses"])
        paths = dependencies(self.entities)
        self.assertEqual({name for name, needs in paths.items() if "block_storage" in needs},
                         {"boot_volume"})

    def test_isolated_payloads(self):
        source = Path(__file__).resolve().parents[1] / ".ael"
        for payload, workload in (("volume", "volume_worker"), ("hypervisor", "hypervisor")):
            with self.subTest(payload=payload), tempfile.TemporaryDirectory() as root:
                spec = Path(root) / ".ael"
                shutil.copytree(source / "ext", spec / "ext")
                for name in ("kcl.mod", "payload.k", f"{payload}.k"):
                    shutil.copy(source / name, spec)
                subprocess.run(["ael", "--no-daemon", "check", "--strict"],
                               cwd=root, check=True, capture_output=True)
                subprocess.run(["ael", "--no-daemon", "vet"],
                               cwd=root, check=True, capture_output=True)
                model = load_model(root)
                self.assertIn(f"component.{workload}", model)
                self.assertNotIn("constraint.term_cloud", model)
                self.assertNotIn("component.orchestration", model)
                providers = {name for name, item in model.items()
                             if item["entity"].get("subtype") == "external_system"}
                self.assertEqual(providers, {"component.snapd"})
                if payload == "volume":
                    self.assertIn("invariant.cache_limit", model)
                with (spec / f"{payload}.k").open("a") as out:
                    out.write('\nael.Component("leak") {\n    title = "Invalid dependency"\n'
                              '    statement = "This payload requires an external orchestration component."\n'
                              '    uses = [ref.component("orchestration")]\n}\n')
                result = subprocess.run(["ael", "--no-daemon", "check", "--strict"],
                                        cwd=root, capture_output=True, text=True)
                self.assertEqual(result.returncode, 1)
                self.assertIn("spec/unresolved-ref", result.stdout + result.stderr)
