import ael
import ael.ref
import ext

_owner = ref.component("orchestration")

ext.Lifecycle(_owner, "intent") {
    title = "Desired state"
    statement = "For each target and scope, the current accepted revision defines the desired outcome. A proposal names its starting revision and the change requested by the operator."
    description = "Acceptance establishes what should hold. It says nothing about which effects have reached the target. A superseded revision remains part of the history."
    phases = ["proposed", "accepted", "rejected", "superseded"]
    rules = [
        ext.Rule("proposed", "accepted", _owner.operation("accept")) {
            requires = ["authorized", "same_target", "base_current", "valid_change"]
        }
        ext.Rule("proposed", "rejected", _owner.operation("accept")) {
            requires = ["proposal_refused"]
        }
        ext.Rule("accepted", "superseded", _owner.operation("accept")) {
            requires = ["successor_accepted", "same_scope"]
        }
    ]
    preserves = [ref.invariant("preserve_intent")]
}

ael.State(_owner, "observations") {
    title = "Observed state"
    form = "model"
    statement = "An observation records what a source found on a concrete target, when it looked and which revision and aspect it checked."
    description = "A submitted setting and a successful apply are evidence about the request. Establishing effective state requires evidence from the target."
}

ael.Operation(_owner, "accept") {
    title = "Accept a proposed revision"
    statement = "Replace the desired state only for the authorized scope and only while its starting revision is current. Reassess a stale proposal against the new intent."
    reads = [_owner.state("intent")]
    writes = [_owner.state("intent")]
    preserves = [ref.invariant("preserve_intent")]
}

ael.Operation(_owner, "apply") {
    title = "Apply an accepted change"
    statement = "Act only on the current accepted revision. Recheck the target and outstanding effects before correcting drift. An observed mismatch alone grants no permission to retry."
    reads = [_owner.state("intent"), _owner.state("observations"), _owner.state("request")]
    preserves = [ref.invariant("same_target"), ref.invariant("confirmed_progress")]
}

ael.Operation(_owner, "observe") {
    title = "Observe the target"
    statement = "Collect scoped findings without changing the target, accepting a proposal or advancing a request."
    reads = [_owner.state("intent")]
    writes = [_owner.state("observations")]
}

ext.Change(
    "configure_cache",
    actions = [_owner.operation("accept"), _owner.operation("apply"), _owner.operation("observe")],
    obligations = [ref.invariant("cache_limit")]
) {
    title = "Reconcile the image cache limit"
    statement = "Carry the accepted size limit through the charm and snap. Check both the effective limit and the independent enable flag. Report unresolved differences without overwriting newer intent."
    satisfies = [ref.requirement("configuration_management")]
}
