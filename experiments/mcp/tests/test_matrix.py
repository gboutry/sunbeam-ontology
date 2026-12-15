"""Exercise the validated snap configuration and rendered backend defaults."""

import json

import pytest

from .test_render_boundary import rendered


@pytest.mark.parametrize("enabled", [True, False])
@pytest.mark.parametrize("size", [None, 0, 1, 47, 83, 1024])
def test_matrix(enabled, size, tmp_path, monkeypatch):
    values = {"image-volume-cache-enabled": enabled, "image-volume-cache-max-count": 11}
    if size is not None:
        values["image-volume-cache-max-size-gb"] = size
    path = tmp_path / "records.json"
    path.write_text(json.dumps([["a", enabled, size, values]] * 4))
    monkeypatch.setenv("RECORDS", str(path))
    _, _, _, cfg = next(rendered(True))
    actual = cfg["backend_defaults"]
    assert actual.getboolean("image_volume_cache_enabled") is enabled
    assert actual.getint("image_volume_cache_max_size_gb") == (
        0 if size is None else size
    )
    assert actual.getint("image_volume_cache_max_count") == 11
