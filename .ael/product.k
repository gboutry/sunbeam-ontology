import ael
import ael.ref
import ext

ael.Component("sunbeam") {
    title = "Sunbeam cloud management"
    statement = "Sunbeam brings OpenStack services together so operators can deploy and maintain a performant cloud."
    description = "The cloud is the scope of operator intent and service availability. This model covers the path from requested capabilities to running workloads."
    uses = [ref.component("orchestration"), ref.component("services")]
    satisfies = [
        ref.requirement("cloud_deployment")
        ref.requirement("cloud_expansion")
        ref.requirement("infrastructure_integration")
        ref.requirement("high_availability")
        ref.requirement("maintenance")
        ref.requirement("backup_recovery")
        ref.requirement("refresh_upgrade")
        ref.requirement("release_management")
        ref.requirement("configuration_management")
        ref.requirement("observability")
        ref.requirement("administrative_access")
        ref.requirement("validation")
        ref.requirement("decommissioning")
    ]
    preserves = [ref.invariant("capability_available")]
}

ext.Readiness("capability_available", ref.component("sunbeam")) {
    title = "Cloud capability availability"
    statement = "Sunbeam distinguishes a requested capability from one users can exercise in the target cloud."
    subject = "One requested use of a capability in its deployment scope"
    required_evidence = "Require current evidence for the outcome itself and every dependency of the selected use. Retain each failed check and identify missing or conflicting evidence."
    description = "A worker failure calls for checking affected service paths. A failed block storage check prevents confirming boot from volume in that scope. Assess image boot separately. After recovery, recheck the affected path before reporting it available."
}

ext.Capability("block_storage") {
    iri = "https://example.org/sunbeam#blockStorage"
    depends_on = [ref.requirement("identity")]
    title = "Block storage integration"
    statement = "When block storage is requested, Sunbeam connects Cinder to the selected storage backend."
    acceptance = "Compare the requested backend with the backend reported by the deployed Cinder volume service and check that the service is up."
}

ext.Capability("compute") {
    iri = "https://example.org/sunbeam#compute"
    depends_on = [ref.requirement("identity")]
    title = "Compute integration"
    statement = "Sunbeam integrates hosts assigned the compute role with Nova."
    acceptance = "Check that Nova reports a compute service for each requested compute host and that those services are up."
}

ael.Component("services") {
    title = "OpenStack services"
    statement = "OpenStack services expose cloud functions through stable interfaces backed by cooperating workloads."
    description = "A service can span several machines and workload types. The examples identify selected workers, not an exhaustive deployment."
}

ext.Service("block_storage_service") {
    iri = "https://example.org/sunbeam#cinder"
    parent = ref.component("services")
    title = "Block storage service"
    statement = "Sunbeam deploys Cinder as the provider of block storage."
    satisfies = [ref.requirement("block_storage")]
    uses = [ael.Use(ref.component("volume_worker")) { purpose = "Connect the deployed service to its backend worker." }]
}

ext.Service("compute_service") {
    iri = "https://example.org/sunbeam#nova"
    parent = ref.component("services")
    title = "Compute service"
    statement = "Sunbeam deploys Nova as the provider of compute."
    satisfies = [ref.requirement("compute"), ref.requirement("boot_volume"), ref.requirement("boot_image")]
    uses = [ael.Use(ref.component("hypervisor")) { purpose = "Connect Nova to the configured compute hosts." }]
}
