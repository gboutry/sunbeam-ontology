"""Check the operator contracts using only the compiled AEL graph."""

import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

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
                rule = entity["extra"]
                domain = self.entities[key(rule["domain"])]
                self.assertEqual(domain["subtype"], "domain")
                owner = self.entities[key(rule["owner"])]["body"]["Component"]
                self.assertIn(rule["guarantee"], owner["preserves"])

    def test_scenario_paths(self):
        product = self.entities["component.sunbeam"]["body"]["Component"]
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
                            rule = self.entities[key(decision)]["extra"]
                            self.assertIn(rule["guarantee"], flow["preserves"])
        self.assertEqual(paths["return"], {"cancel_maintenance", "leave_maintenance"})
        self.assertEqual(paths["validate_boot"], set())

    def test_shared_confirmation(self):
        for owner, local in (
            ("volume_operator", "cache_limit"),
            ("hypervisor_operator", "network_mapping"),
        ):
            operator = self.entities[f"component.{owner}"]["body"]["Component"]
            guarantees = {ref["id"] for ref in operator["preserves"]}
            self.assertIn("confirm_effective_settings", guarantees)
            self.assertIn(local, guarantees)

    def test_model_local_numbers(self):
        machines = self.examples("machine_reference")
        first = machines["region_one_reference"]
        second = machines["region_two_reference"]
        self.assertEqual(first["machine_number"], second["machine_number"])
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
                case = reviews[review]
                unavailable = [case["proposed_member"]]
                unavailable.extend(case.get("committed_member", []))
                unavailable.extend(case.get("lost_member", []))
                remaining = [
                    unit["placed_on"]["admits"]["exposed_to"]
                    for unit in case["verified_unit"]
                    if unit["placed_on"] not in unavailable
                ]
                racks = self.examples("failure_domain").values()
                worst = min(sum(rack not in hosts for hosts in remaining) for rack in racks)
                self.assertEqual(worst >= case["minimum_survivors"], expected)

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

    def test_boot_dependencies(self):
        for option, required in (("boot_image", "images"), ("boot_volume", "block_storage")):
            path = self.entities[f"requirement.{option}"]["extra"]
            self.assertEqual(key(path["option_for"]), "requirement.compute")
            self.assertEqual([edge["id"] for edge in path["depends_on"]], [required])
            service = self.entities[f"requirement.{required}"]["extra"]
            self.assertIn("identity", {dep["id"] for dep in service["depends_on"]})

    def test_provider_premises(self):
        exposed = set()
        for entity in self.entities.values():
            if entity.get("subtype") == "external_system":
                for interface in entity["body"]["Component"]["implements"]:
                    exposed.add(key(interface))
                    contract = self.entities[key(interface)]
                    self.assertEqual(contract["subtype"], "provider_interface")
                    premise = contract["extra"]["premise"]
                    self.assertIn(key(premise), self.entities)
        for entity in self.entities.values():
            if entity.get("subtype") == "provider_interface":
                self.assertIn(key(entity["key"]), exposed)

    def test_invalid_examples(self):
        for file, before, after in (
            ("topology_examples", "minimum_survivors = 1", "minimum_survivors = 0"),
            ("topology_examples", "refers_to = _region_one_member", "refers_to = _region_two_member"),
            ("topology_examples", "assigned_role = [_storage_role]", "assigned_role = [_storage_role, _region_controller_role]"),
            ("evidence_examples", "12:03:00+00:00", "12:03:00"),
        ):
            with self.subTest(change=after), tempfile.TemporaryDirectory() as root:
                spec = Path(root) / ".ael"
                shutil.copytree(Path(__file__).resolve().parents[1] / ".ael", spec,
                                ignore=shutil.ignore_patterns(".gen", "verification.k", "ael.lock"))
                path = spec / f"{file}.k"
                text = path.read_text()
                self.assertIn(before, text)
                path.write_text(text.replace(before, after, 1))
                result = subprocess.run(
                    ["ael", "--no-daemon", "check", "--strict"],
                    cwd=root, capture_output=True, text=True,
                )
                self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
                self.assertIn("model/schema", result.stdout + result.stderr)
