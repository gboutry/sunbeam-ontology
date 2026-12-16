import ael.ref
import ext

_example_cloud = ext.Cloud("example_cloud") {
    label = "Example cloud"
}

_region_one = ext.Region("region_one") {
    label = "RegionOne"
    in_cloud = _example_cloud
}

_region_two = ext.Region("region_two") {
    label = "RegionTwo"
    in_cloud = _example_cloud
}

_zone_one = ext.AvailabilityZone("zone_one") {
    label = "Availability zone 1"
    in_region = _region_one
}

_automation_connection = ext.Connection("automation_connection") {
    label = "Automation connection"
    selects_cloud = _example_cloud
    selects_region = _region_one
}

_operator_connection = ext.Connection("operator_connection") {
    label = "Operator connection"
    selects_cloud = _example_cloud
    selects_region = _region_one
}

_primary_controller = ext.JujuController("primary_controller") {
    label = "Juju controller 1"
}

_secondary_controller = ext.JujuController("secondary_controller") {
    label = "Juju controller 2"
}

_primary_deployment = ext.Deployment("primary_deployment") {
    label = "Primary deployment"
    in_region = _region_one
    uses_controller = _primary_controller
}

_secondary_deployment = ext.Deployment("secondary_deployment") {
    label = "Secondary deployment"
    in_region = _region_two
    uses_controller = _secondary_controller
    uses_shared_services_from = _primary_deployment
}

_rack_a = ext.FailureDomain("rack_a") {
    label = "Rack A"
}

_rack_b = ext.FailureDomain("rack_b") {
    label = "Rack B"
}

_rack_c = ext.FailureDomain("rack_c") {
    label = "Rack C"
}

_host_a2 = ext.Machine("host_a2") {
    label = "Second host in A"
    exposed_to = [_rack_a]
}

_host_b = ext.Machine("host_b") {
    label = "Host in B"
    exposed_to = [_rack_b]
}

_host_c = ext.Machine("host_c") {
    label = "Host in C"
    exposed_to = [_rack_c]
}

_region_one_host = ext.Machine("region_one_host") {
    label = "node-1 in RegionOne"
    hostname = "node-1"
    exposed_to = [_rack_a]
}

_region_two_host = ext.Machine("region_two_host") {
    label = "node-1 in RegionTwo"
    hostname = "node-1"
}

_compute_role = ext.Role("compute_role") {
    label = "Compute"
    responsibility = "Run the hypervisor and associated compute services."
}

_control_role = ext.Role("control_role") {
    label = "Control"
    responsibility = "Host the Kubernetes-based OpenStack control plane."
}

_network_role = ext.Role("network_role") {
    label = "Network"
    responsibility = "Provide OVN gateways for traffic between instances and external networks."
}

_region_controller_role = ext.Role("region_controller_role") {
    label = "Region controller"
    responsibility = "Host shared cloud services for multiple regions. This dedicated role excludes other node roles."
}

_storage_role = ext.Role("storage_role") {
    label = "Storage"
    responsibility = "Provide Ceph storage through MicroCeph. The role alone does not identify a Cinder unit."
}

_member_a2 = ext.Membership("member_a2") {
    label = "Member A2"
    in_deployment = _primary_deployment
    admits = _host_a2
}

_member_b = ext.Membership("member_b") {
    label = "Member B"
    in_deployment = _primary_deployment
    admits = _host_b
}

_member_c = ext.Membership("member_c") {
    label = "Member C"
    in_deployment = _primary_deployment
    admits = _host_c
}

_region_one_member = ext.Membership("region_one_member") {
    label = "RegionOne membership"
    in_deployment = _primary_deployment
    admits = _region_one_host
    assigned_role = [_storage_role]
}

_region_two_member = ext.Membership("region_two_member") {
    label = "RegionTwo membership"
    in_deployment = _secondary_deployment
    admits = _region_two_host
    assigned_role = [_storage_role]
}

_region_one_model = ext.ApplicationModel("region_one_model") {
    label = "openstack-machines (controller 1)"
    model_name = "openstack-machines"
    managed_by = _primary_controller
    in_deployment = _primary_deployment
}

_region_two_model = ext.ApplicationModel("region_two_model") {
    label = "openstack-machines (controller 2)"
    model_name = "openstack-machines"
    managed_by = _secondary_controller
    in_deployment = _secondary_deployment
}

_region_one_reference = ext.MachineReference("region_one_reference") {
    label = "Controller 1 / openstack-machines / machine 0"
    in_model = _region_one_model
    machine_number = "0"
    refers_to = _region_one_member
}

_region_two_reference = ext.MachineReference("region_two_reference") {
    label = "Controller 2 / openstack-machines / machine 0"
    in_model = _region_two_model
    machine_number = "0"
    refers_to = _region_two_member
}

_example_app = ext.Application("example_app") {
    label = "Example replicated service"
    in_model = _region_one_model
}

_volume_app = ext.Application("volume_app") {
    label = "Cinder volume application"
    in_model = _region_one_model
}

_replica_a1 = ext.Unit("replica_a1") {
    label = "Replica A1"
    unit_of = _example_app
    placed_on = _region_one_member
}

_replica_a2 = ext.Unit("replica_a2") {
    label = "Replica A2"
    unit_of = _example_app
    placed_on = _member_a2
}

_replica_b = ext.Unit("replica_b") {
    label = "Replica B"
    unit_of = _example_app
    placed_on = _member_b
}

_replica_c = ext.Unit("replica_c") {
    label = "Replica C"
    unit_of = _example_app
    placed_on = _member_c
}

_volume_unit = ext.Unit("volume_unit") {
    label = "Cinder volume unit 0"
    unit_of = _volume_app
    placed_on = _region_one_member
    runs = [ref.component("volume_worker")]
}

_degraded_visit = ext.CapacityReview("degraded_visit") {
    label = "Maintain C while B is down"
    assesses = _case_maintenance
    protects = _example_app
    minimum_survivors = 1
    verified_unit = [_replica_a1, _replica_a2, _replica_c]
    lost_member = [_member_b]
    proposed_member = _member_c
}

_overlapping_removal = ext.CapacityReview("overlapping_removal") {
    label = "Remove B while C is committed"
    assesses = _case_remove
    protects = _example_app
    minimum_survivors = 1
    verified_unit = [_replica_a1, _replica_a2, _replica_b, _replica_c]
    committed_member = [_member_c]
    proposed_member = _member_b
}

_planned_visit = ext.CapacityReview("planned_visit") {
    label = "Maintain C with three racks healthy"
    assesses = _case_maintenance
    protects = _example_app
    minimum_survivors = 1
    verified_unit = [_replica_a1, _replica_a2, _replica_b, _replica_c]
    proposed_member = _member_c
}
