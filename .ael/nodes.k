import ael
import ael.ref
import ext

_nodes = ref.component("orchestration")

ael.Invariant("placement_exclusion") {
    aliases = ["maintenance_exclusion"]
    title = "Placement exclusion"
    assumes = [ref.assumption("node_observation"), ref.assumption("compute_host_identity")]
    category = "consistency"
    scope = [_nodes]
    statement = "Count an exclusion only after provider confirmation for the intended target. Exclusion alone cannot establish that existing work has moved."
}

ael.Assumption("failure_scope") {
    title = "Shared failure exposure"
    statement = "The service owner identifies which replicas can serve the same demand and what losses the service must tolerate. Infrastructure evidence identifies which placements can fail together."
    if_broken = "Count only independently supported capacity. Defer disruption when the remaining protection cannot be established."
}

ael.Invariant("disruption_capacity") {
    aliases = ["maintenance_capacity"]
    title = "Combined disruption impact"
    assumes = [ref.assumption("failure_scope")]
    description = "For each affected service, exclude the union of existing losses, committed disruptions and the proposed change. Check the remaining verified capacity against every required failure scenario. Multiple replicas sharing a failure domain may disappear together. A shortfall blocks the change without establishing an outage."
    category = "consistency"
    scope = [_nodes]
    statement = "Admit disruption only within the affected services' remaining capacity after failures and outstanding commitments. Retain the commitment while the impact is unresolved."
}

ael.Invariant("usable_capacity") {
    title = "Usable capacity"
    category = "consistency"
    scope = [_nodes]
    statement = "Count capacity only after observing that the admitted member can fulfil its assigned responsibilities. Registration alone is insufficient."
}

ael.State(_nodes, "members") {
    title = "Cloud membership"
    statement = "Current machine incarnations, outstanding claims and assigned responsibilities in one Sunbeam deployment."
    form = "model"
}

ael.State(_nodes, "exclusions") {
    title = "Placement restrictions"
    statement = "Each restriction retains its target and owner, including restrictions created outside Sunbeam."
    form = "model"
}

ael.State(_nodes, "disruptions") {
    title = "Availability commitments"
    statement = "Outstanding disruptions and known losses affecting each service, including changes to different members."
    form = "model"
}

ael.Operation(_nodes, "register") {
    title = "Admit a member"
    statement = "Reconcile registration against the original claim. Assign responsibilities and verify them before counting the new capacity."
    writes = [_nodes.state("members")]
    preserves = [ref.invariant("usable_capacity")]
}

ael.Operation(_nodes, "isolate") {
    title = "Protect service during disruption"
    statement = "Account for the combined impact before disruption. Confirm exclusion and account for remaining workloads and storage obligations separately."
    reads = [_nodes.state("members")]
    writes = [_nodes.state("disruptions"), _nodes.state("exclusions")]
    preserves = [ref.invariant("placement_exclusion"), ref.invariant("disruption_capacity")]
}

ael.Operation(_nodes, "retire") {
    title = "Retire a member"
    statement = "Release membership only after the member's responsibilities and data obligations are accounted for. Preserve unrelated restrictions."
    writes = [_nodes.state("members"), _nodes.state("disruptions"), _nodes.state("exclusions")]
}

ext.Lifecycle(_nodes, "visit") {
    title = "Maintenance visit"
    statement = "A visit spans entry and return on the same member. A pending request retains the last confirmed visit phase."
    phases = ["entering", "isolated", "ready", "returning", "released", "closed"]
    rules = [
        ext.Rule("entering", "isolated", _nodes.operation("enter")) {
            requires = ["our_exclusion_confirmed"]
        }
        ext.Rule("isolated", "ready", _nodes.operation("enter")) {
            requires = ["our_exclusion_confirmed", "work_accounted_for", "role_obligations_met"]
        }
        ext.Rule("entering", "closed", _nodes.operation("cancel")) {
            requires = ["no_effect", "nothing_outstanding", "placement_open"]
        }
        ext.Rule("isolated", "returning", _nodes.operation("cancel")) {
            requires = ["work_accounted_for", "nothing_outstanding"]
        }
        ext.Rule("ready", "returning", _nodes.operation("restore")) {
            requires = ["return_requested"]
        }
        ext.Rule("returning", "released", _nodes.operation("restore")) {
            requires = ["our_exclusion_removed"]
        }
        ext.Rule("released", "closed", _nodes.operation("restore")) {
            requires = ["same_target", "placement_open", "capacity_verified"]
        }
    ]
}

ael.Operation(_nodes, "enter") {
    title = "Open a maintenance visit"
    statement = "Retain the target and the last confirmed phase until return or cancellation."
    calls = [_nodes.operation("isolate")]
    writes = [_nodes.state("visit")]
}

ael.Operation(_nodes, "cancel") {
    title = "Cancel maintenance entry"
    statement = "Reconcile outstanding moves before undoing isolation. If no effect occurred, close the visit directly."
    writes = [_nodes.state("visit"), _nodes.state("disruptions")]
    calls = [_nodes.operation("restore")]
}

ael.Operation(_nodes, "restore") {
    title = "Return a member to service"
    statement = "Release only this visit's restrictions. Confirm usable capacity before releasing the corresponding disruption allowance."
    reads = [_nodes.state("members")]
    writes = [_nodes.state("visit"), _nodes.state("exclusions"), _nodes.state("disruptions")]
    preserves = [ref.invariant("usable_capacity")]
}

_disruption = [ref.invariant("placement_exclusion"), ref.invariant("disruption_capacity")]

ext.Change("join") {
    satisfies = [ref.requirement("cloud_expansion")]
    title = "Join a node"
    statement = "Admit the invited machine to the intended cloud exactly once, including after a lost registration reply."
    actions = [_nodes.operation("register")]
    obligations = [ref.invariant("usable_capacity")]
}

ext.Change("enter_maintenance") {
    satisfies = [ref.requirement("maintenance"), ref.requirement("high_availability")]
    title = "Enter maintenance"
    statement = "Make the member safe to service and retain its disruption allowance during maintenance."
    actions = [_nodes.operation("enter")]
    obligations = _disruption
}

ext.Change("cancel_maintenance") {
    satisfies = [ref.requirement("maintenance")]
    title = "Cancel incomplete maintenance"
    statement = "Settle any effects from entry and account for remaining restrictions before reporting recovery."
    actions = [_nodes.operation("cancel")]
    obligations = [ref.invariant("usable_capacity")]
}

ext.Change("leave_maintenance") {
    satisfies = [ref.requirement("maintenance")]
    title = "Leave maintenance"
    statement = "Return the original member to service without undoing another owner's exclusion."
    actions = [_nodes.operation("restore")]
    obligations = [ref.invariant("usable_capacity")]
}

ext.Change("remove") {
    satisfies = [ref.requirement("cloud_expansion"), ref.requirement("high_availability")]
    title = "Remove a node"
    statement = "Withdraw a member without abandoning its workloads or storage obligations."
    actions = [_nodes.operation("isolate"), _nodes.operation("retire")]
    obligations = _disruption
}
