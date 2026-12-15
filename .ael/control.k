import ael
import ael.ref
import ext

ext.Orchestrator("orchestration") {
    iri = "https://example.org/sunbeam#sunbeam"
    title = "Cloud orchestration"
    statement = "Cloud orchestration translates operator intent into a deployment and coordinates changes across services."
    description = "snap-openstack owns cloud-level decisions such as membership and placement. A node may hold several roles. Role assignment describes its responsibilities. Placement and observed readiness must be established separately."
    uses = [
        ael.Use(ref.component("terraform")) { via = [ref.interface("deployment_apply")] }
        ael.Use(ref.component("maas")) { via = [ref.interface("machine_allocation")] }
        ael.Use(ref.component("kubernetes")) { via = [ref.interface("node_scheduling")] }
        ael.Use(ref.component("openstack")) { via = [ref.interface("compute_placement")] }
        ael.Use(ref.component("juju")) { via = [ref.interface("application_model")] }
    ]
    consumes = [
        ref.interface("application_model"), ref.interface("deployment_apply"),
        ref.interface("machine_allocation"), ref.interface("node_scheduling"),
        ref.interface("compute_placement")
    ]
    preserves = [
        ref.invariant("deployment_convergence")
        ref.invariant("capability_available")
        ref.invariant("same_target")
        ref.invariant("confirmed_progress")
        ref.invariant("preserve_intent")
        ref.invariant("usable_capacity")
        ref.invariant("placement_exclusion")
        ref.invariant("disruption_capacity")
    ]
}

ext.Readiness("deployment_convergence", ref.component("orchestration")) {
    title = "Deployment convergence"
    statement = "Report convergence only when current evidence agrees with the accepted revision for every required aspect of the intended target."
    description = "A current mismatch is drift. Missing, stale or conflicting evidence leaves the affected aspect unknown. Record known differences even when another aspect is unknown. A later change in state does not rewrite a completed request."
    assumes = [ref.assumption("apply_scope"), ref.assumption("provider_evidence")]
    subject = "A change to a deployment"
    required_evidence = "Each required check has attributable, consistent evidence for the same target and revision within the applicable freshness window."
}

ael.Component("operators") {
    title = "Service operators"
    statement = "Charms reconcile service configuration and dependencies with the workloads they manage."
    description = "sunbeam-charms owns reconciliation and status reporting. Operators may manage containers, snaps or host services."
    uses = [ref.component("juju")]
    consumes = [ref.interface("application_model")]
    preserves = [ref.invariant("unit_ready")]
}

ext.Readiness("unit_ready", ref.component("operators")) {
    title = "Unit readiness"
    statement = "An operator reports readiness for the responsibilities of the individual unit it manages."
    assumes = [ref.assumption("model_identity")]
    subject = "One managed unit"
    required_evidence = "Required integrations and local workload checks satisfy the unit's contract at reconciliation."
}

ext.Operator("volume_operator") {
    iri = "https://example.org/sunbeam#cinderVolumeCharm"
    parent = ref.component("operators")
    title = "Volume operator"
    statement = "The volume operator translates service settings into configuration for the volume worker."
    uses = [ref.component("juju"), ref.component("snapd"), ref.component("volume_worker")]
    consumes = [ref.interface("volume_configuration"), ref.interface("snap_settings")]
    preserves = [ref.invariant("cache_limit")]
}

ael.Component("hypervisor_operator") {
    parent = ref.component("operators")
    title = "Hypervisor operator"
    statement = "The hypervisor operator supplies compute and networking configuration to the host workload."
    uses = [ref.component("juju"), ref.component("snapd"), ref.component("hypervisor")]
    consumes = [ref.interface("hypervisor_configuration"), ref.interface("snap_settings")]
}
