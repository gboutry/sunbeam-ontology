import ael
import ael.ref
import ext

ael.Component("host") {
    external = True
    title = "Execution host"
    statement = "A host supplies the operating system, devices and local resources available to a workload."
}

ext.ExternalSystem("snapd") {
    iri = "https://example.org/sunbeam#snapd"
    implements = [ref.interface("snap_settings")]
    title = "Snap management"
    statement = "Snapd manages installed revisions, configuration, interface connections and the lifecycle of snap services."
}

ael.Component("payloads") {
    title = "Workload payloads"
    statement = "A payload packages the software that runs a workload in its execution environment."
    description = "A workload describes the role of running software. A revision identifies packaged software. One payload can supply several workloads."
}

ext.ProviderInterface("snap_settings") {
    iri = "https://example.org/sunbeam#snapSettings"
    title = "Snap settings"
    statement = "A caller supplies settings for a named snap on one host. The snap reads the settings to configure its workload."
    premise = ref.assumption("setting_fidelity")
}

ael.Assumption("setting_fidelity") {
    title = "Snap setting fidelity"
    statement = "The accepted settings for the intended snap preserve explicit values, including zero and false, separately from absent keys."
    if_broken = "The payload could apply a default in place of the requested value. An acknowledgement alone cannot confirm the effective configuration."
}
