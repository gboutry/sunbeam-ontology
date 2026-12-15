import ael.impl
import ael.ref

impl.Bind(ref.invariant("same_target")) {
    verified_by = [impl.symbol("Contracts::test_resume", file = "tests/test_changes.py")]
}

impl.Bind(ref.invariant("confirmed_progress")) {
    verified_by = [impl.symbol("Contracts::test_lost_reply", file = "tests/test_changes.py")]
}

impl.Bind(ref.invariant("disruption_capacity")) {
    verified_by = [impl.symbol("CompetingChanges::one_disruption", file = "tests/test_changes.py")]
}

impl.Bind(ref.invariant("placement_exclusion")) {
    verified_by = [impl.symbol("Contracts::test_visit_recovery", file = "tests/test_changes.py")]
}

impl.Bind(ref.invariant("preserve_intent")) {
    verified_by = [
        impl.symbol("Contracts::test_accept_revision", file = "tests/test_changes.py")
        impl.symbol("Contracts::test_replace_revision", file = "tests/test_changes.py")
    ]
}
