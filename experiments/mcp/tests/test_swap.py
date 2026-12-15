"""Reproduce the observed failed removal in a disposable charm snapshot."""

from dataclasses import replace

import charm
from ops import testing
from ops_sunbeam.test_utils_scenario import cleanup_database_requires_events

from .test_cinder_volume_scenario import _charm_stored_state, cinder_volume_relation


def test_failed_removal(ctx, complete_state):
    old = cinder_volume_relation("driver-old", "ceph.old")
    new = cinder_volume_relation("driver-new", "ceph.new")
    initial = replace(
        complete_state,
        relations=[*complete_state.relations, old, new],
        stored_states=[_charm_stored_state(backends=["ceph.old", "ceph.new"])],
    )
    snap = charm.snap.SnapCache.return_value["cinder-volume"]
    configured = {"ceph.old", "ceph.new"}

    def unset(name):
        if name == "ceph.old":
            raise charm.snap.SnapError("simulated failure")
        configured.discard(name)

    snap.unset.side_effect = unset
    out = ctx.run(ctx.on.relation_broken(old), initial)
    snap.unset.assert_any_call("ceph.old")
    stored = out.get_stored_state("_state", owner_path="CinderVolumeOperatorCharm")
    print("After failed removal", out.unit_status, stored.content["backends"])
    cleanup_database_requires_events()

    snap.unset.reset_mock()
    snap.unset.side_effect = configured.discard
    again = ctx.run(
        ctx.on.relation_changed(new, remote_unit=0),
        replace(out, relations=[*complete_state.relations, new]),
    )
    print("Next event", again.unit_status, snap.unset.call_args_list, configured)
    assert "ceph.old" not in configured or again.unit_status != testing.ActiveStatus()
