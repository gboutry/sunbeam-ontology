import ael
import ael.impl
import ael.ref

ael.Component("volume_operator") {
    title = "Volume operator"
    statement = "Translate operator settings into configuration for the volume worker."
    preserves = [ref.invariant("cache_limit")]
}
impl.Bind(ref.component("volume_operator")) {
    owns = [impl.glob("src/**")]
    code = [impl.symbol("CinderVolumeOperatorCharm::configure_snap", file = "src/charm.py")]
}
