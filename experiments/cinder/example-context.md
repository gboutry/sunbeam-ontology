## charm
# Edit contract: src/charm.py

owner `component.volume_operator` (`src/**`) | source | boundaries enforced

## Locked code in this file
- `src::charm::CinderVolumeOperatorCharm::configure_snap` (lines 260–298) | component.volume_operator | signature locked
  - Signature: `def configure_snap(self, event) -> None`

## Invariants
- `invariant.cache_limit` (consistency): Sunbeam passes the requested cache size in gigabytes to Cinder unchanged, including zero.

## Verify after editing
No verifier covers this file or its component.

History: `ael history component.volume_operator`
## snap
# Edit contract: cinder_volume/templates/cinder.conf.j2

owner `component.volume_snap` (`cinder_volume/**`) | other | boundaries not enforced

## Invariants
- `invariant.cache_limit` (consistency): Sunbeam passes the requested cache size in gigabytes to Cinder unchanged, including zero.

## Verify after editing
No verifier covers this file or its component.

History: `ael history component.volume_snap`
## From charm/src/charm.py via Volume worker configuration
Cinder → Cinder volume worker
Changing the size limit leaves the independent cache enable flag unchanged. Cinder interprets zero as unlimited when caching is enabled.
- snap/cinder_volume/configuration.py#CinderConfiguration
- snap/cinder_volume/templates/cinder.conf.j2
## From snap/cinder_volume/templates/cinder.conf.j2 via Volume worker configuration
Cinder → Cinder volume worker
Changing the size limit leaves the independent cache enable flag unchanged. Cinder interprets zero as unlimited when caching is enabled.
- charm/src/charm.py#CinderVolumeOperatorCharm::configure_snap
