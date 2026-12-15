"""Capture only non-sensitive configuration sent by the charm."""
import json
import os
from dataclasses import replace
from pathlib import Path
from unittest.mock import MagicMock

import charm
from ops import testing
from ops_sunbeam.test_utils_scenario import cleanup_database_requires_events


def test_collect(complete_state):
    records = []
    for app, unit, enabled, size in [
        ("volumes", 0, True, 83),
        ("volumes", 1, True, 0),
        ("secondary", 0, False, 0),
        ("secondary", 3, False, 47),
    ]:
        ctx = testing.Context(charm.CinderVolumeOperatorCharm,
                              charm_root=Path.cwd(), app_name=app, unit_id=unit)
        state = replace(complete_state, config={
            "image-volume-cache-enabled": enabled,
            "image-volume-cache-max-size-gb": size,
            "image-volume-cache-max-count": 11,
            "default-volume-type": f"Tier-{app}-SSD",
        })
        with ctx(ctx.on.config_changed(), state) as mgr:
            op = mgr.charm
            op.set_snap_data = MagicMock()
            op.check_serving_backends = MagicMock()
            op.configure_snap(MagicMock())
            sent = op.set_snap_data.call_args.args[0]
            options = {k.removeprefix("cinder."): v for k, v in sent.items()
                       if k in {"cinder.cluster", "cinder.default-volume-type"}
                       or k.startswith("cinder.image-volume-cache-")}
            records.append([app, enabled, size, options])
        cleanup_database_requires_events()
    Path(os.environ["RECORDS"]).write_text(json.dumps(records))
