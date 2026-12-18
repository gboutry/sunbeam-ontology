"""Development goals. Each decision guides design without certifying release support."""
import ael.ref
import ext

_orchestrator = ref.component("orchestration")
_product = ref.component("sunbeam")

# Cloud and infrastructure

ext.ProductGoal("cloud_deployment") {
    title = "Goal — Manage the cloud throughout its lifetime"
    group = "outcome"
    motivated_by = [ref.requirement("cloud_deployment"), ref.constraint("configuration")]
    governs = [_product, _orchestrator, ref.component("operators")]
    statement = "Sunbeam owns desired state and submits managed configuration directly to Juju. Juju reconciles the model and charms reconcile their workloads. Out-of-band changes have no persistence guarantee."
    rationale = "An upgrade can bring additional attributes under management without a separate adoption step."
    acceptance = "Change one managed and one unmanaged setting externally. The next applicable apply restores the managed value and leaves the other alone. After an upgrade takes ownership, apply the accepted intent to both."
}

ext.ProductGoal("cloud_expansion") {
    title = "Goal — Reconcile capacity and dependent placement"
    group = "outcome"
    motivated_by = [ref.requirement("cloud_expansion"), ref.constraint("placement")]
    governs = [_orchestrator, _orchestrator.state("members")]
    statement = "Accept named machines and capacity objectives together. Reconcile dependent sizing and placement automatically within disruption policy."
    rationale = "Membership alone cannot establish usable capacity."
    acceptance = "Add an eligible control node. Adjust placement without a separate resize command once policy allows it. Count the new capacity only after readiness is confirmed."
}

ext.ProductGoal("infrastructure_integration") {
    title = "Goal — Replace eligible allocations safely"
    group = "outcome"
    motivated_by = [ref.requirement("infrastructure_integration"), ref.constraint("storage"), ref.constraint("membership")]
    governs = [_orchestrator, _orchestrator.state("members")]
    statement = "Mix explicit assignments with automatic selection from authorised pools. Replace automatically selected machines under policy while protecting stateful resource identity and data."
    rationale = "A substitute machine may meet capacity needs without carrying the original data."
    acceptance = "Replace a lost pool member. Pause reassignment if storage ownership or data continuity is uncertain. Preserve explicit assignments until their owner authorises a change."
}

ext.ProductGoal("decommissioning") {
    title = "Goal — Retire part or all of a cloud"
    group = "outcome"
    motivated_by = [ref.requirement("decommissioning"), ref.constraint("storage")]
    governs = [_orchestrator, ref.component("services")]
    statement = "Support partial and complete retirement under explicit release, retention and transfer policies. Account for each affected resource."
    rationale = "A service shared across regions can outlive the deployment that created it."
    acceptance = "Retire one region while another uses its identity service. Keep that service and distinguish intentional retention from an unconfirmed release. On final removal verify each transfer."
}

# Availability and recovery

ext.ProductGoal("high_availability") {
    title = "Goal — Apply cloud and service resilience objectives"
    group = "outcome"
    motivated_by = [ref.requirement("high_availability"), ref.constraint("availability")]
    governs = [_orchestrator, _orchestrator.state("disruptions")]
    statement = "Default to a cloud-wide objective with service or capability overrides. Evaluate verified capacity against the effective failure and topology constraints."
    rationale = "Live replicas can share a failure domain."
    acceptance = "Place three healthy replicas in one rack. Report the service as operational but underprotected against rack loss even if its replica count is met."
}

ext.ProductGoal("maintenance") {
    title = "Goal — Coordinate maintenance within disruption policy"
    group = "outcome"
    motivated_by = [ref.requirement("maintenance"), ref.constraint("availability")]
    governs = [_orchestrator, ref.flow("enter_maintenance"), ref.flow("leave_maintenance")]
    statement = "Support operator-led, scheduled and fully orchestrated maintenance of eligible resources. Sequence work automatically within policy. Delegate physical work to a capable provider or wait for operator confirmation."
    rationale = "A rolling intervention and a rack shutdown require different readiness evidence. A window ending cannot establish that the work finished."
    acceptance = "Pause and resume a rolling visit. For a rack shutdown require simultaneous readiness. Without provider confirmation or operator acknowledgement, keep resources excluded. Count capacity again only after readiness checks."
}

ext.ProductGoal("backup_recovery") {
    title = "Goal — Recover management and control planes"
    group = "outcome"
    motivated_by = [ref.requirement("backup_recovery"), ref.constraint("storage")]
    governs = [_orchestrator, ref.component("services")]
    statement = "Protect the management and OpenStack control planes. Support component restore, reconstruction and replacement infrastructure. Allow cross-site and cross-provider recovery when compatible. Keep optional tenant protection under independent policies."
    rationale = "A cloud must be recoverable after loss of its manager. Tenant workloads have separate recovery objectives."
    acceptance = "Reconstruct the control plane with the original manager lost. Report recovery points and omitted targets. Reject an incompatible destination and leave tenant recovery unclaimed without separate evidence."
}

ext.ProductGoal("management_plane_lifecycle") {
    title = "Goal — Move management without losing authority"
    group = "outcome"
    motivated_by = [ref.constraint("context"), ref.constraint("trust")]
    governs = [_orchestrator, _orchestrator.state("request"), _orchestrator.state("intent")]
    statement = "Support embedded and dedicated management planes and transitions in either direction during the deployment lifetime."
    rationale = "Outstanding operations require a single authority across a handover."
    acceptance = "Move management during an outstanding change. Preserve operation identity, accepted intent and history. Only one manager may resume effects."
}

# Software and configuration

ext.ProductGoal("refresh_upgrade") {
    title = "Goal — Traverse supported transitions automatically"
    group = "outcome"
    motivated_by = [ref.requirement("refresh_upgrade"), ref.constraint("availability")]
    governs = [_orchestrator, _orchestrator.operation("reconcile")]
    statement = "Coordinate release upgrades through supported intermediate releases within disruption policy. Preserve separate refresh cycles for infrastructure components."
    rationale = "An operator may need a Kubernetes or Vault update independently of OpenStack services."
    acceptance = "Plan a Vault-only refresh. Keep unrelated revisions unchanged or disclose a necessary scope change before execution. Stop a multi-release upgrade at an unsupported hop."
}

ext.ProductGoal("release_management") {
    title = "Goal — Control release composition and overrides"
    group = "outcome"
    motivated_by = [ref.requirement("release_management"), ref.constraint("configuration")]
    governs = [_orchestrator, _orchestrator.state("intent")]
    statement = "Expose the resolved revisions of curated compositions and overrides. Require explicit opt-in for unverified combinations and always block known incompatibilities."
    rationale = "Operators need to compare proposed compositions and understand compatibility risk."
    acceptance = "Compare two compositions. Permit an unknown combination only after opt-in. Repeat with a declared conflict and retain the prior selection even after opt-in."
}

ext.ProductGoal("configuration_management") {
    title = "Goal — Reproduce complete desired configuration"
    group = "outcome"
    motivated_by = [ref.requirement("configuration_management"), ref.constraint("configuration")]
    governs = [_orchestrator, _orchestrator.state("intent"), ref.component("operators")]
    statement = "Export complete desired configuration and reproduce it across supported interfaces from a single authoritative intent."
    rationale = "Omission and explicit values can have different effects."
    acceptance = "Export a CLI change with an explicit zero and reapply through the API. Preserve unrelated settings and identify missing external prerequisites before claiming equivalence."
}

ext.ProductGoal("feature_lifecycle") {
    title = "Goal — Manage implicit dependencies"
    group = "outcome"
    motivated_by = [ref.constraint("capabilities"), ref.constraint("configuration")]
    governs = [_orchestrator, _orchestrator.state("intent")]
    statement = "Resolve dependencies within authority. Retire only unused implicit dependencies when retention and disruption policies permit."
    rationale = "A dependency can serve several features or be explicitly requested in its own right."
    acceptance = "Remove one of two consumers and retain the dependency. After both are gone retain any explicit request. Retire an implicit dependency only when both policies allow it."
}

# Operational assurance

ext.ProductGoal("observability") {
    title = "Goal — Act on attributable health evidence"
    group = "outcome"
    motivated_by = [ref.requirement("observability"), ref.constraint("context")]
    governs = [_orchestrator, _orchestrator.state("observations")]
    statement = "Provide lifecycle evidence directly, integrate optional external telemetry and correct faults automatically within explicitly configured policy."
    rationale = "Missing or stale signals cannot establish health or authorise corrective work."
    acceptance = "Disconnect a telemetry source. Report unknown health for the affected deployment and withhold corrective action based on stale evidence. With fresh evidence enforce policy limits."
}

ext.ProductGoal("validation") {
    title = "Goal — Gate success on required checks"
    group = "outcome"
    motivated_by = [ref.requirement("validation"), ref.constraint("capabilities")]
    governs = [_orchestrator, _orchestrator.operation("reconcile")]
    statement = "Combine mandatory minimum checks with configurable gates and user-defined checks for function, performance, scale, resilience, recovery and lifecycle behaviour."
    rationale = "An applied change can fail its acceptance criteria."
    acceptance = "Fail a required performance check after a refresh. Report the applied revision and withhold success. Distinguish skipped checks from passes and retain mandatory checks."
}

ext.ProductGoal("performance_capacity") {
    title = "Goal — Plan and assess workload admission"
    group = "outcome"
    motivated_by = [ref.constraint("placement"), ref.constraint("networking"), ref.constraint("availability")]
    governs = [_orchestrator, _orchestrator.state("observations")]
    statement = "Use workload profiles and measured infrastructure and service performance to forecast capacity and assess admission. Delegate individual scheduling to the workload scheduler."
    rationale = "Aggregate free resources can hide placement and network limits."
    acceptance = "With spare CPU but inadequate network capacity in eligible placements, identify the constraint and evidence uncertainty before recommending admission."
}

ext.ProductGoal("diagnostics") {
    title = "Goal — Explain failures and track corrections"
    group = "outcome"
    motivated_by = [ref.constraint("capabilities"), ref.constraint("context")]
    governs = [_orchestrator, _orchestrator.state("observations")]
    statement = "Provide deterministic diagnosis with optional reasoning integrations. Keep findings and corrective action history in Sunbeam and leave incident tracking to external systems."
    rationale = "A suspected cause and a confirmed recovery require independent evidence."
    acceptance = "After a failed boot, record evidence that confirms or refutes the suspected cause. Retain the action taken and recheck boot before recording recovery."
}

ext.ProductGoal("resource_efficiency") {
    title = "Goal — Optimise resource use within service objectives"
    group = "outcome"
    motivated_by = [ref.constraint("placement"), ref.constraint("availability")]
    governs = [_orchestrator, _orchestrator.state("observations")]
    statement = "Assess consumption and optimisation opportunities in core Sunbeam. Allow optional Canonical-maintained integrations to inform cost decisions."
    rationale = "Prices may be unavailable and cost savings cannot override performance or resilience commitments."
    acceptance = "Assess utilisation without a pricing source. With pricing available reject a cheaper consolidation that violates an effective service objective."
}

# Access and security

ext.ProductGoal("administrative_access") {
    title = "Goal — Scope lifecycle permissions by deployment and operation"
    group = "outcome"
    motivated_by = [ref.requirement("administrative_access"), ref.constraint("trust")]
    governs = [_product, _orchestrator.operation("admit")]
    statement = "Use external authentication and granular role-based authorisation for people and automation. Scope lifecycle permissions to the selected deployments and operations."
    rationale = "OpenStack administration alone grants no authority to alter the cloud lifecycle."
    acceptance = "Grant inspection on two deployments and maintenance on one. For both an operator and automation, refuse maintenance on the second even with cloud administrator credentials."
}

ext.ProductGoal("security_compliance") {
    title = "Goal — Enforce security profiles and bounded exceptions"
    group = "outcome"
    motivated_by = [ref.constraint("trust"), ref.constraint("configuration")]
    governs = [_orchestrator, _orchestrator.operation("admit"), _orchestrator.state("intent")]
    statement = "Combine Canonical-maintained profiles aligned with industry standards and organisation-defined policies. Distinguish mandatory and advisory controls, authorised remediation and governed exceptions."
    rationale = "An ordinary setting override cannot silently bypass a mandatory control."
    acceptance = "Reject an override that weakens a mandatory control. Reassess compliance when a time-limited exception expires and restrict remediation to granted authority."
}

# Shared management contracts

ext.ProductGoal("programmatic_management") {
    title = "Goal — Expose a common management API"
    group = "management_contract"
    motivated_by = [ref.constraint("context"), ref.constraint("trust")]
    governs = [_product, _orchestrator.state("request")]
    statement = "Define the API first. Give supported interfaces equivalent lifecycle operations through one engine, including asynchronous requests and event subscriptions from the outset."
    rationale = "Automation must be able to resume observation after disconnecting without repeating work."
    acceptance = "Correlate a CLI request and its API retry with one operation identity. Reconnect a subscriber and reconcile progress with the recorded result."
}

ext.ProductGoal("planning_approval") {
    title = "Goal — Review plans independently of execution"
    group = "management_contract"
    motivated_by = [ref.constraint("configuration"), ref.constraint("placement"), ref.constraint("trust")]
    governs = [_orchestrator, _orchestrator.operation("admit"), _orchestrator.state("intent")]
    statement = "Offer informational previews and executable plans. Allow export, review and approval independently of application. Revalidate every executable plan immediately before applying it."
    rationale = "Authority, compatibility and available resources can change after approval."
    acceptance = "Lose a required placement after approval. Refuse the obsolete plan before effects and require fresh approval if the new placement falls outside the approved alternatives."
}

ext.ProductGoal("predictable_change_execution") {
    title = "Goal — Make lifecycle changes predictable"
    group = "management_contract"
    motivated_by = [ref.requirement("refresh_upgrade"), ref.constraint("availability"), ref.invariant("disruption_capacity")]
    governs = [_orchestrator, _orchestrator.operation("admit"), _orchestrator.operation("apply"), _orchestrator.operation("reconcile")]
    statement = "Show the same execution plan through the API, CLI, Terraform provider and UI before any lifecycle change. The Terraform provider consumes the Sunbeam API. Minimise disruption by default. Allow operators to prioritise duration, workload migrations or resource consumption within safety, availability and compatibility constraints."
    description = "Show ordered steps, dependencies, affected services and workloads, revision changes and expected disruption. Identify prerequisites, validation gates, uncertainties, irreversible steps and recovery options. State which adaptations approval covers. Revalidate before adapting. For a material deviation, pause before the affected step, show the revised plan and its impact, and require renewed approval."
    rationale = "Several sequences can reach the same desired state with different service interruptions. Operators need to know which effects they authorise even when execution adapts."
    acceptance = "Given two supported upgrade plans with equivalent outcomes, prefer one service interruption over two by default. Reorder independent steps within approved alternatives without another prompt. If a second interruption becomes necessary outside the approved plan, show the difference and wait for renewed approval before proceeding."
}

ext.ProductGoal("operation_coordination") {
    title = "Goal — Coordinate competing changes safely"
    group = "management_contract"
    motivated_by = [ref.constraint("availability"), ref.constraint("context")]
    governs = [_orchestrator, _orchestrator.state("request"), _orchestrator.state("disruptions")]
    statement = "Reassess dependencies, conflicts and commitments as operations progress. Allow independent work, priorities and suspension at safe points."
    rationale = "Suspending work can leave its effects in place."
    acceptance = "Compete for the last disruption slot. Admit at most one claim. A higher-priority repair cannot reuse capacity still affected by suspended work."
}

ext.ProductGoal("audit_history") {
    title = "Goal — Retain and reuse attributable change history"
    group = "management_contract"
    motivated_by = [ref.constraint("trust"), ref.constraint("configuration")]
    governs = [_orchestrator, _orchestrator.state("request"), _orchestrator.state("intent")]
    statement = "Protect change history against tampering and support retention and export. Reuse earlier desired revisions as new requests under current policy and compatibility rules."
    rationale = "A historical approval cannot authorise a new change."
    acceptance = "Select an old revision containing a newly incompatible combination. Record a distinct attributable request, block application and preserve the original history."
}

# Scope

ext.ProductGoal("cloud_boundary") {
    title = "Goal — Manage one logical cloud"
    group = "scope"
    motivated_by = [ref.constraint("context")]
    governs = [_product]
    statement = "Manage a logical cloud spanning regions and deployments. An external fleet manager can coordinate multiple clouds through Sunbeam APIs."
    rationale = "Shared regional services create dependencies within the cloud."
    acceptance = "Identify consumers of a shared service before changing one region. Leave cross-cloud scheduling to the fleet manager."
}

ext.ProductGoal("deployment_origin") {
    title = "Goal — Limit authority to managed deployments"
    group = "scope"
    motivated_by = [ref.constraint("context"), ref.constraint("trust")]
    governs = [_product]
    statement = "Manage deployments created by Sunbeam. Allow consumption of external services without assuming ownership. Adoption of existing Charmed OpenStack clouds remains outside this scope."
    rationale = "Access to a service conveys no right to take it over or retire it."
    acceptance = "Retire a deployment using an external service. Release its own resources and leave the external service under its original authority."
}

ext.ProductGoal("capability_provenance") {
    title = "Goal — Keep capability code under Canonical maintenance"
    group = "scope"
    motivated_by = [ref.constraint("capabilities"), ref.constraint("trust")]
    governs = [_product]
    statement = "Allow only built-in, Canonical-maintained capabilities. External systems interact through supported interfaces. User-defined checks and policies confer no extension privileges."
    rationale = "A supported integration needs a defined maintenance and trust boundary."
    acceptance = "Accept external validation evidence through a built-in integration. Reject a configuration that attempts to install executable capability code."
}

ext.ProductGoal("restricted_connectivity") {
    title = "Goal — Provide lifecycle parity with local dependencies"
    group = "scope"
    motivated_by = [ref.constraint("configuration"), ref.constraint("networking")]
    governs = [_product, _orchestrator]
    statement = "Resolve and verify required artifacts and support preparation and transfer for disconnected or restricted environments. Delegate storage and distribution to the selected infrastructure."
    rationale = "Connectivity alone should not limit supported operations when all required dependencies are locally available."
    acceptance = "Complete the same supported transition offline with local materials. Remove one prerequisite and report it before effects without an undeclared network fallback."
}
