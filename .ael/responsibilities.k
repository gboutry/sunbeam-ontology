import ael.ref
import ext

ext.Responsibility("admit_disruption") {
    title = "Admit disruption"
    statement = "Can the cloud tolerate this additional disruption?"
    motivated_by = [ref.constraint("availability"), ref.invariant("disruption_capacity")]
    governs = [ref.component("orchestration")]
    rationale = "An exclusion can outlive a request and reduce the capacity available to concurrent operations."
}

ext.Responsibility("apply_limit") {
    title = "Apply limit"
    statement = "Which limit should the snap write?"
    motivated_by = [ref.constraint("configuration"), ref.invariant("cache_limit")]
    governs = [ref.component("volume_snap")]
    rationale = "Only the payload can verify what the running worker reads."
}

ext.Responsibility("claim_member") {
    title = "Claim member"
    statement = "Which machine holds the admission claim?"
    motivated_by = [ref.constraint("membership"), ref.invariant("same_target")]
    governs = [ref.component("orchestration")]
    rationale = "A second admission could assign one machine to two members."
}

ext.Responsibility("confirm_option") {
    title = "Confirm option"
    statement = "Which boot options have sufficient evidence?"
    motivated_by = [ref.constraint("capabilities"), ref.invariant("capability_available")]
    governs = [ref.component("orchestration")]
    rationale = "A working dependency does not establish that the selected use succeeds."
}

ext.Responsibility("count_capacity") {
    title = "Count capacity"
    statement = "Can the member fulfil its assigned responsibilities?"
    motivated_by = [ref.constraint("availability"), ref.invariant("usable_capacity")]
    governs = [ref.component("orchestration")]
    rationale = "An assigned role alone cannot establish that the member is ready."
}

ext.Responsibility("exclude_target") {
    title = "Exclude target"
    statement = "Has the requested exclusion taken effect?"
    motivated_by = [ref.constraint("placement"), ref.invariant("placement_exclusion")]
    governs = [ref.component("orchestration")]
    rationale = "A requested exclusion may still be pending in a scheduler."
}

ext.Responsibility("resolve_member") {
    title = "Resolve member"
    statement = "Which current member does the name identify?"
    motivated_by = [ref.constraint("membership"), ref.invariant("same_target")]
    governs = [ref.component("orchestration")]
    rationale = "A machine number can be reused in another model or after replacement."
}

ext.Responsibility("select_cloud") {
    title = "Select cloud"
    statement = "Which cloud does this request target?"
    motivated_by = [ref.constraint("context"), ref.invariant("same_target")]
    governs = [ref.component("orchestration")]
    rationale = "Several connections can select the same cloud and deployment."
}

ext.Responsibility("translate_limit") {
    title = "Translate limit"
    statement = "Which limit should the charm send?"
    motivated_by = [ref.constraint("configuration"), ref.invariant("cache_limit")]
    governs = [ref.component("volume_operator")]
    rationale = "A default applied during translation can erase an explicit zero."
}
