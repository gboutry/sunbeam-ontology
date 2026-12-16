"""Exercise the proposed contracts against supplied facts, without a live cloud."""

import unittest

from hypothesis import given, settings, strategies as st
from hypothesis.stateful import RuleBasedStateMachine, invariant, rule

from contracts import effects, key, load_model, shared_state

# Compile once outside the timed Hypothesis examples.
MODEL = load_model()


def advance(phase, action, facts, state="request"):
    rules = MODEL[f"state.orchestration::{state}"]["entity"]["extra"]["rules"]
    destinations = [
        edge["destination"]
        for edge in rules
        if edge["source"] == phase
        and edge["operation"]["id"] == f"orchestration::{action}"
        and set(edge["requires"]) <= facts
    ]
    if len(destinations) > 1:
        raise ValueError("Conflicting evidence")
    return destinations[0] if destinations else phase


ACCEPTANCE = {"authorized", "same_target", "base_current", "valid_change"}
ADMISSION = {"authorized", "same_target", "same_intent", "compatible"}
COMPLETE = {"outcome_confirmed", "nothing_outstanding"}


class Contracts(unittest.TestCase):
    def test_composition(self):
        for name, item in MODEL.items():
            if item["entity"].get("subtype") != "change":
                continue
            with self.subTest(flow=name):
                relations = {edge["rel"] for edge in item["outgoing"]}
                self.assertFalse({"actions", "obligations"} & relations)
                flow = item["entity"]["body"]["Flow"]
                steps = [step["id"] for step in flow["steps"]]
                self.assertEqual(steps[0], "orchestration::admit")
                self.assertEqual(steps[-1], "orchestration::reconcile")
                obligations = effects(MODEL, name.removeprefix("flow."))[2]
                obligations.update({
                    "invariant.same_target",
                    "invariant.preserve_intent",
                    "invariant.confirmed_progress",
                    "invariant.deployment_convergence",
                })
                self.assertLessEqual(obligations, {key(r) for r in flow["preserves"]})

    @given(st.sets(st.sampled_from(sorted(ACCEPTANCE))))
    def test_accept_revision(self, facts):
        result = advance("proposed", "accept", facts, "intent")
        self.assertEqual(result, "accepted" if facts == ACCEPTANCE else "proposed")
        for terminal in ("superseded", "rejected"):
            self.assertEqual(advance(terminal, "accept", facts, "intent"), terminal)

    def test_replace_revision(self):
        for facts in ({"proposal_refused"}, {"successor_accepted"}, {"same_scope"}):
            self.assertEqual(advance("accepted", "accept", facts, "intent"), "accepted")
        successor = {"successor_accepted", "same_scope"}
        self.assertEqual(advance("accepted", "accept", successor, "intent"), "superseded")
        self.assertEqual(advance("proposed", "accept", {"proposal_refused"}, "intent"), "rejected")
        self.assertEqual(advance("confirmed", "reconcile", {"unsettled"}), "confirmed")

    def test_visit_recovery(self):
        isolated = advance("entering", "enter", {"our_exclusion_confirmed"}, "visit")
        self.assertEqual(isolated, "isolated")
        self.assertEqual(advance(isolated, "enter", {"our_exclusion_confirmed"}, "visit"), "isolated")
        settled = {"work_accounted_for", "nothing_outstanding"}
        self.assertEqual(advance(isolated, "cancel", {"work_accounted_for"}, "visit"), "isolated")
        returning = advance(isolated, "cancel", settled, "visit")
        self.assertEqual(returning, "returning")
        released = advance(returning, "restore", {"our_exclusion_removed"}, "visit")
        self.assertEqual(released, "released")
        facts = {"same_target", "capacity_verified"}
        self.assertEqual(advance(released, "restore", facts, "visit"), "released")
        self.assertEqual(advance(released, "restore", facts | {"placement_open"}, "visit"), "closed")

    def test_interactions(self):
        self.assertEqual(
            shared_state(MODEL, "enter_maintenance", "remove"),
            {"state.orchestration::disruptions", "state.orchestration::exclusions",
             "state.orchestration::members"},
        )
        self.assertEqual(
            shared_state(MODEL, "join", "enter_maintenance"),
            {"state.orchestration::members"},
        )

    def test_lost_reply(self):
        phase = advance("requested", "admit", ADMISSION)
        self.assertEqual(phase, "admitted")
        phase = advance(phase, "reconcile", {"unsettled"})
        self.assertEqual(phase, "pending")
        self.assertEqual(advance(phase, "admit", ADMISSION), "pending")
        self.assertEqual(advance(phase, "reconcile", {"no_effect"}), "pending")
        self.assertEqual(advance(phase, "reconcile", COMPLETE), "confirmed")
        self.assertEqual(advance(phase, "reconcile", {"no_effect", "nothing_outstanding"}), "refused")

    @given(st.sets(st.sampled_from(sorted(ADMISSION | {"safe_continuation"}))))
    def test_resume(self, evidence):
        result = advance("pending", "admit", evidence)
        if evidence == ADMISSION | {"safe_continuation"}:
            self.assertEqual(result, "admitted")
        else:
            self.assertEqual(result, "pending")


class CompetingChanges(RuleBasedStateMachine):
    """One service can lose one member. Admission is indivisible in this example."""

    def __init__(self):
        super().__init__()
        self.phases = {"enter_maintenance": "requested", "remove": "requested"}

    @rule(change=st.sampled_from(["enter_maintenance", "remove"]),
          same_target=st.booleans(), settled=st.booleans())
    def attempt(self, change, same_target, settled):
        facts = ADMISSION.copy()
        if not same_target:
            facts.remove("same_target")
        if settled:
            facts.add("safe_continuation")
        if any(other != change and phase in {"admitted", "pending", "confirmed"}
               for other, phase in self.phases.items()):
            facts.remove("compatible")
        before = self.phases[change]
        after = advance(before, "admit", facts)
        if before in {"confirmed", "refused"} or not same_target:
            assert after == before
        self.phases[change] = after

    @rule(change=st.sampled_from(["enter_maintenance", "remove"]),
          result=st.sampled_from(["lost", "done", "unused"]))
    def observe(self, change, result):
        facts = {"lost": {"unsettled"}, "done": COMPLETE,
                 "unused": {"no_effect", "nothing_outstanding"}}[result]
        before = self.phases[change]
        after = advance(before, "reconcile", facts)
        if before in {"confirmed", "refused", "requested"}:
            assert after == before
        self.phases[change] = after

    @invariant()
    def one_disruption(self):
        assert sum(p in {"admitted", "pending", "confirmed"} for p in self.phases.values()) <= 1


TestCompetition = CompetingChanges.TestCase
TestCompetition.settings = settings(max_examples=100, stateful_step_count=25, derandomize=True)
