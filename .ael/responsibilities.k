import ael.ref
import ext

ext.Responsibility("admit_disruption") {
    title = "Admit disruption"
    statement = "Can the cloud tolerate this additional disruption?"
    domain = ref.constraint("availability")
    owner = ref.component("orchestration")
    guarantee = ref.invariant("disruption_capacity")
    rationale = "An exclusion can outlive a request and reduce the capacity available to concurrent operations."
}

ext.Responsibility("apply_limit") {
    title = "Apply limit"
    statement = "Which limit should the snap write?"
    domain = ref.constraint("configuration")
    owner = ref.component("volume_snap")
    guarantee = ref.invariant("cache_limit")
    rationale = "Only the payload can verify what the running worker reads."
}

ext.Responsibility("claim_member") {
    title = "Claim member"
    statement = "Which machine holds the admission claim?"
    domain = ref.constraint("membership")
    owner = ref.component("orchestration")
    guarantee = ref.invariant("same_target")
    rationale = "A second admission could assign one machine to two members."
}

ext.Responsibility("confirm_option") {
    title = "Confirm option"
    statement = "Which boot options have sufficient evidence?"
    domain = ref.constraint("capabilities")
    owner = ref.component("orchestration")
    guarantee = ref.invariant("capability_available")
    rationale = "A working dependency does not establish that the selected use succeeds."
}

ext.Responsibility("count_capacity") {
    title = "Count capacity"
    statement = "Can the member fulfil its assigned responsibilities?"
    domain = ref.constraint("availability")
    owner = ref.component("orchestration")
    guarantee = ref.invariant("usable_capacity")
    rationale = "An assigned role alone cannot establish that the member is ready."
}

ext.Responsibility("exclude_target") {
    title = "Exclude target"
    statement = "Has the requested exclusion taken effect?"
    domain = ref.constraint("placement")
    owner = ref.component("orchestration")
    guarantee = ref.invariant("placement_exclusion")
    rationale = "A requested exclusion may still be pending in a scheduler."
}

ext.Responsibility("resolve_member") {
    title = "Resolve member"
    statement = "Which current member does the name identify?"
    domain = ref.constraint("membership")
    owner = ref.component("orchestration")
    guarantee = ref.invariant("same_target")
    rationale = "A machine number can be reused in another model or after replacement."
}

ext.Responsibility("select_cloud") {
    title = "Select cloud"
    statement = "Which cloud does this request target?"
    domain = ref.constraint("context")
    owner = ref.component("orchestration")
    guarantee = ref.invariant("same_target")
    rationale = "Several connections can select the same cloud and deployment."
}

ext.Responsibility("translate_limit") {
    title = "Translate limit"
    statement = "Which limit should the charm send?"
    domain = ref.constraint("configuration")
    owner = ref.component("volume_operator")
    guarantee = ref.invariant("cache_limit")
    rationale = "A default applied during translation can erase an explicit zero."
}
