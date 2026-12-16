import ael.ref
import ext

_cache_enabled = ext.Expectation("cache_enabled") {
    label = "Cache enabled"
    desired_value = True
}

_compute_check = ext.Expectation("compute_check") {
    label = "Compute"
    desired_value = True
    checks_outcome = ref.requirement("compute")
}

_excluded = ext.Expectation("excluded") {
    label = "New placement excluded"
    desired_value = True
}

_hundred_limit = ext.Expectation("hundred_limit") {
    label = "Proposed limit in GB"
    desired_value = 100
}

_identity_check = ext.Expectation("identity_check") {
    label = "Identity"
    desired_value = True
    checks_outcome = ref.requirement("identity")
}

_image_boot_check = ext.Expectation("image_boot_check") {
    label = "Image boot"
    desired_value = True
    checks_outcome = ref.requirement("boot_image")
}

_image_check = ext.Expectation("image_check") {
    label = "Image access"
    desired_value = True
    checks_outcome = ref.requirement("images")
}

_storage_check = ext.Expectation("storage_check") {
    label = "Block storage access"
    desired_value = True
    checks_outcome = ref.requirement("block_storage")
}

_volume_boot_check = ext.Expectation("volume_boot_check") {
    label = "Volume boot"
    desired_value = True
    checks_outcome = ref.requirement("boot_volume")
}

_work_settled = ext.Expectation("work_settled") {
    label = "Existing work accounted for"
    desired_value = True
}

_zero_limit = ext.Expectation("zero_limit") {
    label = "Cache limit in GB"
    desired_value = 0
}

_cache_proposal = ext.IntentRevision("cache_proposal") {
    label = "Proposed cache settings"
    resource = _volume_unit
    expects = [_cache_enabled, _hundred_limit]
}

_cache_revision = ext.IntentRevision("cache_revision") {
    label = "Accepted cache settings"
    resource = _volume_unit
    expects = [_cache_enabled, _zero_limit]
}

_region_one_boot = ext.IntentRevision("region_one_boot") {
    label = "Requested boot options in RegionOne"
    resource = _region_one
    expects = [_compute_check, _identity_check, _image_boot_check, _image_check, _storage_check, _volume_boot_check]
}

_visit_revision = ext.IntentRevision("visit_revision") {
    label = "Maintenance entry requested"
    resource = _region_one_member
    expects = [_excluded, _work_settled]
}

_boot_checks = ext.Assessment("boot_checks") {
    label = "Boot options during a storage incident"
    assesses = _case_validate_boot
    accepted_revision = _region_one_boot
    since = "2026-01-01T12:00:00+00:00"
    as_of = "2026-01-01T12:05:00+00:00"
}

_cache_applied = ext.Assessment("cache_applied") {
    label = "Cache after reconciliation"
    assesses = _case_cache_change
    accepted_revision = _cache_revision
    since = "2026-01-01T10:03:00+00:00"
    as_of = "2026-01-01T10:05:00+00:00"
}

_cache_drift = ext.Assessment("cache_drift") {
    label = "Cache before reconciliation"
    assesses = _case_cache_change
    accepted_revision = _cache_revision
    proposed_revision = [_cache_proposal]
    since = "2026-01-01T10:00:00+00:00"
    as_of = "2026-01-01T10:02:00+00:00"
}

_interrupted_visit = ext.Assessment("interrupted_visit") {
    label = "Interrupted maintenance"
    assesses = _case_maintenance
    accepted_revision = _visit_revision
    since = "2026-01-01T11:00:00+00:00"
    as_of = "2026-01-01T11:02:00+00:00"
}

_compute_result = ext.StateSample("compute_result") {
    label = "Compute result in RegionOne"
    resource = _region_one
    for_revision = _region_one_boot
    checks = _compute_check
    observed_value = True
    observed_at = "2026-01-01T12:03:00+00:00"
    source = "Example regional validation"
}

_exclusion_report = ext.StateSample("exclusion_report") {
    label = "Placement exclusion confirmed"
    resource = _region_one_member
    for_revision = _visit_revision
    checks = _excluded
    observed_value = True
    observed_at = "2026-01-01T11:01:00+00:00"
    source = "Example placement report"
}

_identity_result = ext.StateSample("identity_result") {
    label = "Identity result in RegionOne"
    resource = _region_one
    for_revision = _region_one_boot
    checks = _identity_check
    observed_value = True
    observed_at = "2026-01-01T12:03:00+00:00"
    source = "Example regional validation"
}

_image_boot_result = ext.StateSample("image_boot_result") {
    label = "Image boot result in RegionOne"
    resource = _region_one
    for_revision = _region_one_boot
    checks = _image_boot_check
    observed_value = True
    observed_at = "2026-01-01T12:03:00+00:00"
    source = "Example regional validation"
}

_image_result = ext.StateSample("image_result") {
    label = "Image access result in RegionOne"
    resource = _region_one
    for_revision = _region_one_boot
    checks = _image_check
    observed_value = True
    observed_at = "2026-01-01T12:03:00+00:00"
    source = "Example regional validation"
}

_new_flag = ext.StateSample("new_flag") {
    label = "Updated enable flag"
    resource = _volume_unit
    for_revision = _cache_revision
    checks = _cache_enabled
    observed_value = True
    observed_at = "2026-01-01T10:04:00+00:00"
    source = "Example worker configuration"
}

_new_limit = ext.StateSample("new_limit") {
    label = "Updated effective limit"
    resource = _volume_unit
    for_revision = _cache_revision
    checks = _zero_limit
    observed_value = 0
    observed_at = "2026-01-01T10:04:00+00:00"
    source = "Example worker configuration"
}

_old_flag = ext.StateSample("old_flag") {
    label = "Initial enable flag"
    resource = _volume_unit
    for_revision = _cache_revision
    checks = _cache_enabled
    observed_value = True
    observed_at = "2026-01-01T10:01:00+00:00"
    source = "Example worker configuration"
}

_old_limit = ext.StateSample("old_limit") {
    label = "Initial effective limit"
    resource = _volume_unit
    for_revision = _cache_revision
    checks = _zero_limit
    observed_value = 100
    observed_at = "2026-01-01T10:01:00+00:00"
    source = "Example worker configuration"
}

_storage_result = ext.StateSample("storage_result") {
    label = "Block storage result in RegionOne"
    resource = _region_one
    for_revision = _region_one_boot
    checks = _storage_check
    observed_value = False
    observed_at = "2026-01-01T12:03:00+00:00"
    source = "Example regional validation"
}

_backend_probe = ext.WorkloadObservation("backend_probe") {
    label = "Failed backend check"
    observes = ref.component("volume_worker")
    criterion = ref.invariant("volume_ready")
    target = "example-cloud/host-1/backend-A"
    observed_at = "2026-01-01T10:00:00Z"
    source = "Synthetic backend probe"
    finding = "Backend connection timed out."
}
