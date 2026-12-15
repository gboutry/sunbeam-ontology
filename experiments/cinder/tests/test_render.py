import configparser
import json
import os
from pathlib import Path

import jinja2
from cinder_volume.configuration import CinderConfiguration


def rendered(supported):
    template = jinja2.Environment(loader=jinja2.FileSystemLoader(
        "cinder_volume/templates")).get_template("cinder.conf.j2")
    records = json.loads(Path(os.environ["RECORDS"]).read_text())
    assert len(records) == 4
    for app, enabled, size, options in records:
        config = CinderConfiguration.model_validate({"project-id": "p", "user-id": "u", **options})
        text = template.render(
            cinder=config.model_dump(), snap_paths={"common": "/tmp"},
            rabbitmq={"url": "amqp://localhost"}, database={"url": "sqlite:///local"},
            settings={"debug": False, "enable_telemetry_notifications": False},
            cinder_backends={"enabled_backends": "example", "cluster_ok": supported},
        )
        parsed = configparser.ConfigParser()
        parsed.read_string(text)
        yield app, enabled, size, parsed


def test_cache():
    for _, enabled, size, config in rendered(True):
        section = config["backend_defaults"]
        assert section.getint("image_volume_cache_max_size_gb") == size
        assert section.getboolean("image_volume_cache_enabled") is enabled
        assert section.getint("image_volume_cache_max_count") == 11


def test_cluster():
    for supported in (True, False):
        for app, _, _, config in rendered(supported):
            assert config.defaults().get("cluster") == (app if supported else None)
