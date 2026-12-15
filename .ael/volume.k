import ael
import ael.ref
import ext

ext.Payload("volume_snap") {
    iri = "https://example.org/sunbeam#cinderVolumeSnap"
    parent = ref.component("payloads")
    title = "Cinder volume snap"
    statement = "The snap applies the requested configuration to the volume worker."
    uses = [ref.component("snapd")]
    consumes = [ref.interface("snap_settings")]
    preserves = [ref.invariant("cache_limit")]
}

ext.ConfiguredWorkload("volume_worker") {
    iri = "https://example.org/sunbeam#volumeWorker"
    parent = ref.component("volume_snap")
    title = "Cinder volume worker"
    statement = "The worker runs against the configured storage backend."
    uses = [ref.component("host"), ref.component("storage_backend")]
    implements = [ref.interface("volume_configuration")]
    preserves = [ref.invariant("volume_ready")]
}

ael.Component("storage_backend") {
    external = True
    title = "Storage backend"
    statement = "A storage backend provides the persistent capacity and operations used by a volume worker."
}

ext.Configuration("volume_configuration") {
    iri = "https://example.org/sunbeam#volumeConfiguration"
    title = "Volume worker configuration"
    mechanism = "format"
    statement = "The volume worker accepts service and backend settings through its snap configuration."
    preserves = [ref.invariant("cache_limit")]
}

ael.Invariant("cache_limit") {
    title = "Cache size semantics"
    category = "consistency"
    statement = "Sunbeam passes the requested cache size in gigabytes to Cinder unchanged, including zero."
    scope = [ref.interface("volume_configuration")]
    assumes = [ref.assumption("setting_fidelity")]
    description = "Changing the size limit leaves the independent cache enable flag unchanged. Cinder interprets zero as unlimited when caching is enabled."
}

ael.Assumption("backend_response") {
    title = "Backend response identity"
    statement = "The backend check reports the result for the selected backend and the current request."
    if_broken = "A stale response or a response from another backend can make an unusable worker appear ready."
}

ext.Readiness("volume_ready", ref.component("volume_worker")) {
    title = "Volume worker readiness"
    statement = "Sunbeam reports the volume worker ready only with evidence for that worker and its requested backend."
    assumes = [ref.assumption("backend_response")]
    subject = "A volume worker on one host with its selected backend"
    required_evidence = "The worker is running with the requested configuration and can communicate with its storage backend."
}
