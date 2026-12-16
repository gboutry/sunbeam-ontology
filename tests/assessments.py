"""Evaluate the synthetic examples exported by AEL."""

from datetime import datetime
from graphlib import TopologicalSorter
from typing import NamedTuple

from contracts import key


def target(member):
    deployment = member["in_deployment"]
    region = deployment["in_region"]
    return (region["in_cloud"]["id"], region["id"], deployment["id"],
            member["id"], member["admits"]["id"])


def same_target(original, connections, members, hostname):
    candidates = set()
    for connection in connections:
        selected = connection.get("selects_region")
        for member in members:
            identity = target(member)
            if identity[0] != connection["selects_cloud"]["id"]:
                continue
            if selected and selected["id"] != identity[1]:
                continue
            if member["admits"].get("hostname") == hostname:
                candidates.add(identity)
    return candidates == {target(original)}


class Capacity(NamedTuple):
    target_placed: bool
    remaining: int
    worst: int
    sufficient: bool


def capacity(review, units):
    proposal = review["proposed_member"]["id"]
    excluded = {proposal}
    excluded.update(m["id"] for m in review["lost_member"] + review["committed_member"])
    verified = {unit["id"] for unit in review["verified_unit"]}
    placed = False
    remaining = {}
    for unit in units:
        if unit["unit_of"]["id"] != review["protects"]["id"]:
            continue
        member = unit.get("placed_on")
        if not member:
            continue
        placed |= member["id"] == proposal
        domains = {d["id"] for d in member["admits"].get("exposed_to", [])}
        if domains and unit["id"] in verified and member["id"] not in excluded:
            remaining[unit["id"]] = domains
    failures = set().union(*remaining.values())
    worst = min(
        (sum(failure not in domains for domains in remaining.values()) for failure in failures),
        default=0,
    )
    return Capacity(placed, len(remaining), worst, placed and worst >= review["minimum_survivors"])


def reconcile(window, samples):
    revision = window["accepted_revision"]
    start = datetime.fromisoformat(window["since"])
    end = datetime.fromisoformat(window["as_of"])
    if start > end:
        raise ValueError("Reversed evidence window")
    findings = {aspect["id"]: set() for aspect in revision["expects"]}
    for sample in samples:
        aspect = sample["checks"]["id"]
        if (aspect in findings
                and sample["resource"]["id"] == revision["resource"]["id"]
                and sample["for_revision"]["id"] == revision["id"]
                and start <= datetime.fromisoformat(sample["observed_at"]) <= end):
            value = sample["observed_value"]
            # Python treats False and zero as equal, unlike the declared settings.
            findings[aspect].add((type(value), value))
    results = {}
    for aspect in revision["expects"]:
        expected = aspect["desired_value"]
        values = findings[aspect["id"]]
        if len(values) != 1:
            result = "unknown"
        elif (type(expected), expected) in values:
            result = "match"
        else:
            result = "drift"
        results[aspect["id"]] = result
    return results


def dependencies(entities):
    graph = {}
    for entity in entities.values():
        if entity.get("subtype") not in {"capability", "core_capability", "option"}:
            continue
        extra = entity.get("extra", {})
        needs = {ref["id"] for ref in extra.get("depends_on", [])}
        if "option_for" in extra:
            needs.add(extra["option_for"]["id"])
        graph[entity["key"]["id"]] = needs
    paths = {}
    for outcome in TopologicalSorter(graph).static_order():
        needs = graph[outcome]
        paths[outcome] = needs.union(*(paths[need] for need in needs))
    return paths


def availability(option, paths, window, samples):
    results = reconcile(window, samples)
    outcomes = {}
    for aspect in window["accepted_revision"]["expects"]:
        if "checks_outcome" in aspect:
            outcome = aspect["checks_outcome"]["id"]
            outcomes.setdefault(outcome, set()).add(results[aspect["id"]])
    required = paths[option] | {option}
    failed = {name for name in required if "drift" in outcomes.get(name, set())}
    unknown = {name for name in required if name not in outcomes or "unknown" in outcomes[name]}
    return failed, unknown


def machine_index(references):
    index = {}
    for reference in references:
        address = (reference["in_model"]["id"], reference["machine_number"])
        member = reference["refers_to"]["id"]
        if index.setdefault(address, member) != member:
            raise ValueError(f"Ambiguous machine number in model {address}")
    return index


def check_observation(entities, observation):
    criterion = entities[key(observation["criterion"])]
    worker = observation["observes"]
    if criterion.get("subtype") != "readiness":
        raise ValueError("Unknown readiness criterion")
    if entities[key(worker)].get("subtype") != "configured_workload" or (
        worker not in criterion["body"]["Invariant"]["scope"]
    ):
        raise ValueError("Observation outside readiness scope")
