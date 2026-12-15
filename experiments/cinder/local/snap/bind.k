import ael
import ael.impl
import ael.ref

ael.Component("volume_snap") {
    title = "Cinder volume snap"
    statement = "Apply the requested configuration to the volume worker."
    preserves = [ref.invariant("cache_limit")]
}
impl.Bind(ref.component("volume_snap")) {
    owns = [impl.glob("cinder_volume/**")]
    code = [
        impl.symbol("CinderConfiguration", file = "cinder_volume/configuration.py")
        impl.file("cinder_volume/templates/cinder.conf.j2")
    ]
}
