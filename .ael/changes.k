import ael
import ael.ref
import ext

_cloud = ref.component("orchestration")

ael.Assumption("provider_evidence") {
    title = "Attributable provider evidence"
    statement = "A provider can distinguish an effect on the intended resource from an earlier result or a replacement resource."
    if_broken = "The change may require manual reconciliation. A timeout alone cannot justify another effect."
}

ael.Invariant("same_target") {
    aliases = ["maintenance_target"]
    title = "Stable change target"
    category = "consistency"
    scope = [_cloud]
    statement = "Each effect must target the authorized cloud and one unambiguous resource incarnation. A new member needs a unique claim. Recheck identity before resuming."
    assumes = [ref.assumption("model_identity"), ref.assumption("allocation_identity")]
    description = "Resolve names within the intended cloud, region and Sunbeam deployment. Preserve the membership and machine incarnation across retries. A connection alias can change without changing the cloud. A reused hostname cannot authorize a replacement. Allocation checks apply only to provider-managed machines."
}

ael.Invariant("preserve_intent") {
    title = "Bounded change"
    category = "consistency"
    scope = [_cloud]
    statement = "Resume only the admitted intent. Reassess changed preconditions, preserve newer settings and release only restrictions owned by this change."
}

ael.Invariant("confirmed_progress") {
    title = "Reconcile uncertain effects"
    category = "consistency"
    scope = [_cloud]
    assumes = [ref.assumption("provider_evidence")]
    statement = "Preserve confirmed progress. An unanswered request remains pending until evidence resolves it. Repeat an effect only after confirming it did not occur and is no longer outstanding."
}

ext.Lifecycle(_cloud, "request") {
    title = "Change request"
    statement = "Track intent, authority, cloud, resource identity and outstanding effects across interruptions. A terminal result belongs to that request."
    phases = ["requested", "admitted", "pending", "confirmed", "refused"]
    rules = [
        ext.Rule("requested", "admitted", _cloud.operation("admit")) {
            requires = ["authorized", "same_intent", "same_target", "compatible"]
        }
        ext.Rule("requested", "refused", _cloud.operation("admit")) {
            requires = ["rejected_before_effects"]
        }
        ext.Rule("admitted", "pending", _cloud.operation("reconcile")) {
            requires = ["unsettled"]
        }
        ext.Rule("pending", "admitted", _cloud.operation("admit")) {
            requires = ["authorized", "same_intent", "same_target", "compatible", "safe_continuation"]
        }
        ext.Rule("admitted", "confirmed", _cloud.operation("reconcile")) {
            requires = ["outcome_confirmed", "nothing_outstanding"]
        }
        ext.Rule("pending", "confirmed", _cloud.operation("reconcile")) {
            requires = ["outcome_confirmed", "nothing_outstanding"]
        }
        ext.Rule("admitted", "refused", _cloud.operation("reconcile")) {
            requires = ["no_effect", "nothing_outstanding"]
        }
        ext.Rule("pending", "refused", _cloud.operation("reconcile")) {
            requires = ["no_effect", "nothing_outstanding"]
        }
    ]
}

ael.Operation(_cloud, "admit") {
    title = "Admit or resume a change"
    statement = "Establish authority, original intent, current target and compatible claims before work. A terminal request returns its recorded result."
    reads = [_cloud.state("request"), _cloud.state("members")]
    writes = [_cloud.state("request")]
}

ael.Operation(_cloud, "reconcile") {
    title = "Account for effects"
    statement = "Report what changed, what remains outstanding and whether continuation is safe. Confirmation requires evidence of the requested outcome."
    reads = [_cloud.state("request"), _cloud.state("intent"), _cloud.state("observations")]
    preserves = [ref.invariant("deployment_convergence")]
    writes = [_cloud.state("request")]
}
