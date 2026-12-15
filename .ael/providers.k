import ael
import ael.ref
import ext

ext.ExternalSystem("juju") {
    iri = "https://example.org/sunbeam#juju"
    title = "Juju"
    statement = "Juju manages applications, units and machines within models."
    implements = [ref.interface("application_model")]
}

ext.ProviderInterface("application_model") {
    iri = "https://example.org/sunbeam#applicationModel"
    title = "Application model"
    statement = "Sunbeam submits application configuration and placement and reads the units and machines in the selected model."
    premise = ref.assumption("model_identity")
}

ael.Assumption("model_identity") {
    title = "Model-scoped identity"
    statement = "Juju observations identify the controller, the model it manages and the current machine or unit within that model."
    if_broken = "The same model name and machine number can occur on different controllers. Stop until the binding is established."
}

ext.ExternalSystem("terraform") {
    iri = "https://example.org/sunbeam#terraform"
    title = "Terraform"
    statement = "Terraform applies a declared resource configuration through providers."
    implements = [ref.interface("deployment_apply")]
    uses = [ref.component("juju")]
    consumes = [ref.interface("application_model")]
}

ext.ProviderInterface("deployment_apply") {
    iri = "https://example.org/sunbeam#deploymentApply"
    title = "Deployment changes"
    statement = "Sunbeam submits the intended resource changes and reads the result and outputs for that deployment."
    premise = ref.assumption("apply_scope")
}

ael.Assumption("apply_scope") {
    title = "Apply result scope"
    statement = "Terraform results and outputs refer to the selected deployment and the change being reconciled."
    if_broken = "Stale outputs could describe an earlier deployment. Reconcile resource state before continuing. A successful apply alone cannot establish readiness."
}

ext.ExternalSystem("maas") {
    iri = "https://example.org/sunbeam#maas"
    title = "MAAS"
    statement = "MAAS manages machine allocations for deployments using that provider."
    implements = [ref.interface("machine_allocation")]
}

ext.ProviderInterface("machine_allocation") {
    iri = "https://example.org/sunbeam#machineAllocation"
    title = "Machine allocation"
    statement = "For managed infrastructure, Sunbeam requests, inspects and releases machine allocations within the selected provider."
    premise = ref.assumption("allocation_identity")
}

ael.Assumption("allocation_identity") {
    title = "Current allocation ownership"
    statement = "MAAS can distinguish the current allocation of a machine from an earlier allocation of the same machine."
    if_broken = "A retry could release a reassigned machine. Leave release pending when ownership cannot be established."
}

ext.ExternalSystem("kubernetes") {
    iri = "https://example.org/sunbeam#kubernetes"
    title = "Kubernetes"
    statement = "Kubernetes schedules pods and reports node and workload placement within a cluster."
    implements = [ref.interface("node_scheduling")]
}

ext.ProviderInterface("node_scheduling") {
    iri = "https://example.org/sunbeam#nodeScheduling"
    title = "Node scheduling"
    statement = "Sunbeam requests a scheduling restriction and checks the target node and remaining pods separately."
    premise = ref.assumption("node_observation")
}

ael.Assumption("node_observation") {
    title = "Current Kubernetes node"
    statement = "The observed scheduling restriction and pod placements concern the intended cluster and node incarnation."
    if_broken = "A replacement node could appear isolated. Keep the visit open until the target and remaining work are reconciled."
}

ext.ExternalSystem("openstack") {
    iri = "https://example.org/sunbeam#openStack"
    title = "OpenStack APIs"
    statement = "OpenStack services expose cloud operations and resource observations to Sunbeam."
    implements = [ref.interface("compute_placement")]
}

ext.ProviderInterface("compute_placement") {
    iri = "https://example.org/sunbeam#computePlacement"
    title = "Compute host placement"
    statement = "Sunbeam requests a compute scheduling change and checks the service state and instance placement reported by Nova."
    premise = ref.assumption("compute_host_identity")
}

ael.Assumption("compute_host_identity") {
    title = "Regional compute host identity"
    statement = "The compute service and instance observations identify the intended host in the selected cloud and region."
    if_broken = "An empty result for a different host cannot justify evacuation or removal. Keep the disruption outstanding."
}
