import ael.ref
import ext

_case_cache_change = ext.Scenario("cache_change") {
    title = "Change the image cache limit"
    involves = [ref.decision("apply_limit"), ref.decision("translate_limit")]
    workflows = [ref.flow("configure_cache")]
}

_case_join = ext.Scenario("join") {
    title = "Join a node"
    involves = [
        ref.decision("claim_member")
        ref.decision("count_capacity")
        ref.decision("select_cloud")
    ]
    workflows = [ref.flow("join")]
}

_case_maintenance = ext.Scenario("maintenance") {
    title = "Take a node out for maintenance"
    involves = [
        ref.decision("admit_disruption")
        ref.decision("exclude_target")
        ref.decision("resolve_member")
        ref.decision("select_cloud")
    ]
    workflows = [ref.flow("enter_maintenance")]
}

_case_remove = ext.Scenario("remove") {
    title = "Remove a node"
    involves = [
        ref.decision("admit_disruption")
        ref.decision("exclude_target")
        ref.decision("resolve_member")
        ref.decision("select_cloud")
    ]
    workflows = [ref.flow("remove")]
}

_case_return = ext.Scenario("return") {
    title = "Return a node to service"
    involves = [
        ref.decision("count_capacity")
        ref.decision("resolve_member")
        ref.decision("select_cloud")
    ]
    workflows = [ref.flow("cancel_maintenance"), ref.flow("leave_maintenance")]
}

_case_validate_boot = ext.Scenario("validate_boot") {
    title = "Validate instance boot options"
    involves = [ref.decision("confirm_option")]
}
