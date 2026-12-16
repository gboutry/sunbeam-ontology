"""Operator outcomes and the decisions that define their scope."""
import ael.ref
import ext

ext.CoreCapability("cloud_deployment") {
    iri = "https://example.org/sunbeam#cloudDeployment"
    domains = [
        ref.constraint("capabilities")
        ref.constraint("configuration")
        ref.constraint("context")
        ref.constraint("networking")
        ref.constraint("placement")
    ]
    title = "Cloud deployment"
    statement = "An operator can establish a cloud and tell which requested services are ready for use."
    acceptance = "Deploy a cloud with one required service unavailable. The result identifies the affected service and leaves deployment incomplete until the service check succeeds."
    boundary = "Sunbeam checks the selected deployment. Each service defines its own readiness criteria."
}

ext.CoreCapability("cloud_expansion") {
    scenarios = [_case_join, _case_remove]
    iri = "https://example.org/sunbeam#cloudExpansion"
    domains = [
        ref.constraint("availability")
        ref.constraint("context")
        ref.constraint("membership")
        ref.constraint("placement")
    ]
    title = "Cloud expansion"
    statement = "An operator can add, reassign or withdraw members and see the resulting usable capacity."
    acceptance = "Join a machine whose assigned role is still starting. Show the member once, count its capacity only after the role is ready and stop counting it on withdrawal."
    boundary = "Sunbeam accounts for membership and role readiness. Workload schedulers decide how to use that capacity."
}

ext.CoreCapability("infrastructure_integration") {
    iri = "https://example.org/sunbeam#infrastructureIntegration"
    domains = [
        ref.constraint("context")
        ref.constraint("membership")
        ref.constraint("networking")
        ref.constraint("placement")
        ref.constraint("trust")
    ]
    title = "Infrastructure provider integration"
    statement = "An operator can deploy on supplied machines or provider allocations without surrendering control of unrelated resources."
    acceptance = "Compare the machines assigned to two deployments. Releasing an allocation for one leaves the other's allocation intact and leaves manually supplied machines under operator control."
    boundary = "Sunbeam selects and tracks resources within its authority. The provider assigns machine identities and controls allocation."
}

ext.CoreCapability("high_availability") {
    scenarios = [_case_maintenance, _case_remove]
    iri = "https://example.org/sunbeam#highAvailability"
    domains = [ref.constraint("availability"), ref.constraint("placement")]
    title = "High availability"
    statement = "An operator can preserve the required redundancy of managed services during planned changes."
    acceptance = "With capacity for one disruption, request maintenance on one member and removal of another. At most one may proceed while both would affect the same protected service."
    boundary = "Sunbeam coordinates planned disruption. Each service implements its own replication, quorum and failover."
}

ext.CoreCapability("maintenance") {
    scenarios = [_case_maintenance, _case_return]
    iri = "https://example.org/sunbeam#nodeMaintenance"
    domains = [
        ref.constraint("availability")
        ref.constraint("context")
        ref.constraint("membership")
        ref.constraint("placement")
        ref.constraint("storage")
    ]
    title = "Maintenance"
    statement = "An operator can take a member out of service, interrupt maintenance and safely resume or return the same member."
    acceptance = "Interrupt entry after placement is restricted. On cancellation, account for outstanding work and leave an independent restriction intact. Report that placement remains restricted."
    boundary = "Sunbeam owns the visit and the restrictions it requested. Providers report placement and workload movement."
}

ext.CoreCapability("backup_recovery") {
    iri = "https://example.org/sunbeam#backupRecovery"
    domains = [
        ref.constraint("availability")
        ref.constraint("configuration")
        ref.constraint("context")
        ref.constraint("storage")
    ]
    title = "Backup and recovery"
    statement = "An operator can protect selected managed applications and determine which state was recovered for each target."
    acceptance = "Request recovery of two targets when only one has a usable backup. Identify the skipped target and the recovery point used for the restored application. Report partial recovery."
    boundary = "Sunbeam coordinates supported application backups. Tenant volume data and an application-consistent recovery point across independent services require separate protection."
}

ext.CoreCapability("refresh_upgrade") {
    iri = "https://example.org/sunbeam#refreshUpgrade"
    domains = [
        ref.constraint("availability")
        ref.constraint("capabilities")
        ref.constraint("configuration")
    ]
    title = "Refresh and upgrade"
    statement = "An operator can move a deployment to a selected software revision and resume an interrupted transition."
    acceptance = "Interrupt a change after one component reaches its target. On resumption, distinguish confirmed progress from outstanding work and check the resulting revisions before reporting completion."
    boundary = "Sunbeam coordinates the transition. Component maintainers define supported upgrade paths and data migrations."
}

ext.CoreCapability("release_management") {
    iri = "https://example.org/sunbeam#releaseManagement"
    domains = [ref.constraint("capabilities"), ref.constraint("configuration")]
    title = "Release management"
    statement = "An operator can select a compatible release and identify the intended versions and channels before changing the deployment."
    acceptance = "Submit a combination that conflicts with a declared compatibility constraint. Identify the conflict and keep the previously accepted release selection."
    boundary = "Sunbeam applies published compatibility information. Upstream projects establish compatibility between their releases."
}

ext.CoreCapability("configuration_management") {
    scenarios = [_case_cache_change]
    iri = "https://example.org/sunbeam#configurationManagement"
    domains = [ref.constraint("configuration"), ref.constraint("context")]
    title = "Configuration management"
    statement = "An operator can change a setting, preserve unrelated settings and tell whether the accepted change took effect."
    acceptance = "With image caching enabled, change the limit from 100 GB to zero. Check the effective setting is zero and caching remains enabled. If application is unconfirmed, distinguish it from success."
    boundary = "Sunbeam preserves the accepted value across configuration interfaces. The receiving service interprets that value."
}

ext.CoreCapability("observability") {
    iri = "https://example.org/sunbeam#observability"
    domains = [
        ref.constraint("availability")
        ref.constraint("capabilities")
        ref.constraint("context")
    ]
    title = "Observability"
    statement = "An operator can trace a health signal to the affected deployment and workload and tell when it was observed."
    acceptance = "Use two deployments with the same workload name. A signal from one identifies its source, deployment and observation time. A gap in reporting from the other cannot establish health."
    boundary = "Sunbeam connects the configured sources and monitoring destination. The source defines the signal and the monitoring system controls retention."
}

ext.CoreCapability("administrative_access") {
    iri = "https://example.org/sunbeam#administrativeAccess"
    domains = [ref.constraint("context"), ref.constraint("trust")]
    title = "Administrative identity and access"
    statement = "An operator can establish administrative access to the intended deployment within the authority granted to them."
    acceptance = "Select a deployment outside the operator's grant. The access request is refused without returning credentials for another deployment or changing existing grants."
    boundary = "Sunbeam scopes access to the selected deployment. Identity providers authenticate principals and enforce their own policies."
}

ext.CoreCapability("validation") {
    scenarios = [_case_validate_boot]
    iri = "https://example.org/sunbeam#validation"
    domains = [
        ref.constraint("capabilities")
        ref.constraint("configuration")
        ref.constraint("context")
    ]
    title = "Validation"
    statement = "An operator can compare a deployment with selected expectations and identify gaps in the checks performed."
    acceptance = "Run a selection with a passing check, a failed check and a skipped check. Report each outcome against the intended deployment and identify what remains untested."
    boundary = "Sunbeam reports the scope and results of the selected checks. The results cover only the behaviours those checks exercise."
}

ext.CoreCapability("decommissioning") {
    iri = "https://example.org/sunbeam#decommissioning"
    domains = [
        ref.constraint("context")
        ref.constraint("membership")
        ref.constraint("networking")
        ref.constraint("storage")
        ref.constraint("trust")
    ]
    title = "Decommissioning"
    statement = "An operator can retire a deployment and account for released resources, retained data and outstanding obligations."
    acceptance = "Retire a deployment with an owned allocation and a shared resource. Preserve the shared resource and report an unconfirmed release as outstanding until the provider confirms its disposition."
    boundary = "Sunbeam releases only resources it owns. Infrastructure and storage providers implement physical reclamation and data erasure."
}
