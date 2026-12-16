import ael.ref
import ext

ext.Term("term_application") {
    title = "Application"
    statement = "A deployed application in one model, distinct from the service it helps deliver."
    related = [ref.constraint("term_application_model")]
    examples = [_example_app, _volume_app]
}

ext.Term("term_application_model") {
    title = "Application model"
    statement = "The Juju model that scopes application names and Juju machine numbers."
    related = [ref.constraint("term_deployment"), ref.constraint("term_juju_controller")]
    examples = [_region_one_model, _region_two_model]
}

ext.Term("term_assessment") {
    title = "Convergence assessment"
    statement = "Compare the accepted revision with evidence applicable at a selected time."
    related = [ref.constraint("term_intent_revision")]
    examples = [_boot_checks, _cache_applied, _cache_drift, _interrupted_visit]
}

ext.Term("term_availability_zone") {
    title = "Availability zone"
    statement = "A user-visible logical partition within a region. A zone label alone cannot establish physical failure independence."
    related = [ref.constraint("term_region")]
    examples = [_zone_one]
}

ext.Term("term_capability") {
    title = "Capability"
    statement = "An outcome Sunbeam delivers by managing a cloud or integrating a service."
    related = [ref.constraint("term_service")]
}

ext.Term("term_capacity_review") {
    title = "Disruption capacity review"
    statement = "One proposed change to an application with interchangeable replicas. The example policy requires a minimum number after any single declared domain loss."
    related = [
        ref.constraint("term_application")
        ref.constraint("term_membership")
        ref.constraint("term_unit")
    ]
    examples = [_degraded_visit, _overlapping_removal, _planned_visit]
}

ext.Term("term_cloud") {
    title = "Cloud"
    statement = "Administrative boundary for managed resources. Several deployment connections can reach one cloud."
    examples = [_example_cloud]
}

ext.Term("term_connection") {
    title = "Deployment connection"
    statement = "A named operator connection. A resolved connection selects a cloud and may select a region."
    related = [ref.constraint("term_cloud"), ref.constraint("term_region")]
    examples = [_automation_connection, _operator_connection]
}

ext.Term("term_core_capability") {
    title = "Core capability"
    statement = "An operator outcome for which Sunbeam owns the cloud management decisions."
    related = [ref.constraint("term_capability"), ref.constraint("term_domain")]
}

ext.Term("term_decision") {
    title = "Decision"
    statement = "A question a Sunbeam component must settle within one domain."
    related = [ref.constraint("term_domain")]
}

ext.Term("term_deployment") {
    title = "Sunbeam deployment"
    statement = "An installation managed as a unit. A secondary region has its own deployment and consumes shared services from the primary."
    related = [ref.constraint("term_juju_controller"), ref.constraint("term_region")]
    examples = [_primary_deployment, _secondary_deployment]
}

ext.Term("term_domain") {
    title = "Domain"
    statement = "A family of decisions with a common responsibility across workflows."
}

ext.Term("term_expectation") {
    title = "Expectation"
    statement = "One independently checkable aspect of desired state."
    examples = [
        _cache_enabled
        _compute_check
        _excluded
        _hundred_limit
        _identity_check
        _image_boot_check
        _image_check
        _storage_check
        _volume_boot_check
        _work_settled
        _zero_limit
    ]
}

ext.Term("term_external_system") {
    title = "External system"
    statement = "A system outside the modelled component boundary that supplies required behaviour."
}

ext.Term("term_failure_domain") {
    title = "Failure domain"
    statement = "A shared exposure whose loss can affect all associated machines together. A machine may have several exposures."
    examples = [_rack_a, _rack_b, _rack_c]
}

ext.Term("term_intent_revision") {
    title = "Intent revision"
    statement = "An immutable set of expectations for one target. Acceptance is relative to the assessment."
    related = [ref.constraint("term_expectation")]
    examples = [_cache_proposal, _cache_revision, _region_one_boot, _visit_revision]
}

ext.Term("term_interface") {
    title = "Interface"
    statement = "A contract defining what passes between a provider and its consumers."
}

ext.Term("term_juju_controller") {
    title = "Juju controller"
    statement = "A management endpoint for Juju models. A Sunbeam region controller supplies shared cloud services and has a different responsibility."
    examples = [_primary_controller, _secondary_controller]
}

ext.Term("term_machine") {
    title = "Machine"
    statement = "One incarnation of a host. A replacement has a new identity even if it reuses a name or address."
    related = [ref.constraint("term_failure_domain")]
    examples = [_host_a2, _host_b, _host_c, _region_one_host, _region_two_host]
}

ext.Term("term_machine_reference") {
    title = "Juju machine reference"
    statement = "A current association between a model-local machine number and a Sunbeam membership."
    related = [ref.constraint("term_application_model"), ref.constraint("term_membership")]
    examples = [_region_one_reference, _region_two_reference]
}

ext.Term("term_membership") {
    title = "Membership"
    statement = "One admission of a machine to a Sunbeam deployment. A fresh admission has its own identity."
    related = [
        ref.constraint("term_deployment")
        ref.constraint("term_machine")
        ref.constraint("term_role")
    ]
    examples = [_member_a2, _member_b, _member_c, _region_one_member, _region_two_member]
}

ext.Term("term_operator") {
    title = "Operator"
    statement = "Software that reconciles requested settings and dependencies for a workload."
    related = [ref.constraint("term_interface")]
}

ext.Term("term_orchestrator") {
    title = "Orchestrator"
    statement = "Software coordinating deployment changes across components."
}

ext.Term("term_payload") {
    title = "Payload"
    statement = "Deployable software that supplies one or more workloads, such as a snap or container image."
    related = [ref.constraint("term_workload")]
}

ext.Term("term_region") {
    title = "Region"
    statement = "A scope for service endpoints and resources within one cloud. Multiple regions may occupy the same physical site."
    related = [ref.constraint("term_cloud")]
    examples = [_region_one, _region_two]
}

ext.Term("term_resource") {
    title = "Resource"
    statement = "A facility required for execution, such as host resources or storage capacity."
}

ext.Term("term_role") {
    title = "Role"
    statement = "A responsibility assigned to a member. Assignment alone establishes neither placement nor readiness."
    examples = [
        _compute_role
        _control_role
        _network_role
        _region_controller_role
        _storage_role
    ]
}

ext.Term("term_scenario") {
    title = "Scenario"
    statement = "A worked example combining decisions without specifying execution order."
    related = [ref.constraint("term_core_capability"), ref.constraint("term_decision")]
}

ext.Term("term_service") {
    title = "Service"
    statement = "A function supplied by software that Sunbeam integrates. Its provider defines its API behaviour."
    related = [ref.constraint("term_workload")]
}

ext.Term("term_service_integration") {
    title = "Service integration"
    statement = "An outcome provided through an integrated service."
    related = [ref.constraint("term_capability")]
}

ext.Term("term_state_sample") {
    title = "State sample"
    statement = "A finding about an expectation on an observed target at a particular time."
    related = [ref.constraint("term_expectation"), ref.constraint("term_intent_revision")]
    examples = [
        _compute_result
        _exclusion_report
        _identity_result
        _image_boot_result
        _image_result
        _new_flag
        _new_limit
        _old_flag
        _old_limit
        _storage_result
    ]
}

ext.Term("term_unit") {
    title = "Unit"
    statement = "One instance of an application. A unit can exist before placement is known."
    related = [
        ref.constraint("term_application")
        ref.constraint("term_membership")
        ref.constraint("term_workload")
    ]
    examples = [_replica_a1, _replica_a2, _replica_b, _replica_c, _volume_unit]
}

ext.Term("term_workload") {
    title = "Workload"
    statement = "A role performed by running software. One role can have many deployed instances."
    related = [ref.constraint("term_interface")]
}

ext.Term("term_workload_observation") {
    title = "Workload observation"
    examples = [_backend_probe]
    related = [ref.constraint("term_workload")]
    statement = "A result recorded for one workload instance at a point in time. A failed check is also an observation."
}
