import ael
import ael.ref
import ext

ael.Component("hypervisor") {
    parent = ref.component("payloads")
    title = "Hypervisor workload"
    statement = "The openstack-hypervisor snap configures compute services and connects them to host networking."
    uses = [ref.component("snapd"), ref.component("host"), ref.component("host_network")]
    implements = [ref.interface("hypervisor_configuration")]
    preserves = [ref.invariant("hypervisor_ready")]
}

ael.Interface("hypervisor_configuration") {
    title = "Hypervisor configuration"
    mechanism = "format"
    statement = "The hypervisor accepts compute and networking settings through its snap configuration."
}

ael.Component("host_network") {
    external = True
    title = "Host networking"
    statement = "A host networking provider supplies the local interfaces needed to connect instances."
}

ext.Readiness("hypervisor_ready", ref.component("hypervisor")) {
    title = "Hypervisor workload readiness"
    statement = "The hypervisor reports local readiness only when its required host resources are usable."
    subject = "A compute workload on one host"
    required_evidence = "Required compute services are operational and their host networking interfaces are available."
}
