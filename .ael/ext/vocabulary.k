"""Shared distinctions. Product instances and technology choices live outside this package."""
import ael
import ael.ref

schema Capability[slug: str](ael.Requirement):
    """An integration Sunbeam delivers for a requested deployment."""
    id = slug
    subtype = "capability"
    iri?: str
    depends_on?: [ael.RequirementRef]
    acceptance: str
    check:
        len(acceptance.strip()) > 0, "Name an observable deployment check"

schema CoreCapability[slug: str](ael.Requirement):
    """An operator outcome with an observable check and an explicit ownership limit."""
    id = slug
    subtype = "core_capability"
    iri: str
    acceptance: str
    boundary: str
    domains: [ael.ConstraintRef]
    scenarios?: [Scenario]
    check:
        len(iri.strip()) > 0, "Identify the core capability"
        len(acceptance.strip()) > 0, "Describe an observable acceptance check"
        len(domains) > 0, "Identify the relevant decision domains"
        len(boundary.strip()) > 0, "Identify the limit of Sunbeam's responsibility"

schema Readiness[slug: str, owner: ael.ComponentRef](ael.Invariant):
    """Identify the subject and evidence required for a readiness claim."""
    id = slug
    subtype = "readiness"
    category = "consistency"
    scope = [owner]
    subject: str
    required_evidence: str
    check:
        len(subject.strip()) > 0, "Name what is ready"
        len(required_evidence.strip()) > 0, "Name the evidence for this claim"

schema ConfiguredWorkload[slug: str](ael.Component):
    """The local contract for a workload identified in the shared graph."""
    id = slug
    subtype = "configured_workload"
    iri: str

schema Configuration[slug: str](ael.Interface):
    """A configuration contract exposed through a payload."""
    id = slug
    subtype = "configuration"
    iri: str

schema Service[slug: str](ael.Component):
    """The service integration described in the product graph."""
    id = slug
    subtype = "service"
    iri: str

schema Operator[slug: str, workload: ael.ComponentRef, settings: ael.InterfaceRef](ael.Component):
    """Report a change only after checking its effect on the intended workload."""
    id = slug
    subtype = "operator"
    iri?: str
    dependencies: [ael.ComponentRef]
    interfaces: [ael.InterfaceRef]
    obligations: [ael.InvariantRef]
    uses = dependencies + [ael.Use(workload) { via = [settings] }]
    consumes = [settings] + interfaces
    preserves = [ref.invariant("confirm_effective_settings")] + obligations

schema Payload[slug: str](ael.Component):
    """Deployable software responsible for configuring its workload."""
    id = slug
    subtype = "payload"
    iri: str

schema Orchestrator[slug: str](ael.Component):
    """A component coordinating a change across the deployment."""
    id = slug
    subtype = "orchestrator"
    iri: str

schema Change[slug: str](ael.Flow):
    """A bounded change to one deployment, including recovery of the same request."""
    id = slug
    subtype = "change"
    mode = "reconcile"
    actions: [ael.OperationRef]
    obligations: [ael.InvariantRef]
    steps = [ref.component("orchestration").operation("admit")] + actions + [ref.component("orchestration").operation("reconcile")]
    preserves = [
        ref.invariant("same_target")
        ref.invariant("preserve_intent")
        ref.invariant("confirmed_progress")
        ref.invariant("deployment_convergence")
    ] + obligations
    check:
        len(actions) > 0, "Identify the change's domain operations"

schema Rule[before: str, after: str, action: ael.OperationRef]:
    source: str = before
    destination: str = after
    operation: ael.OperationRef = action
    requires: [str]
    check:
        len(requires) > 0 and all fact in requires {len(fact.strip()) > 0}, "Name the evidence for this transition"

schema Lifecycle[owner: ael.ComponentRef, slug: str](ael.State):
    id = "${owner.id}::${slug}"
    component: ael.ComponentRef = owner
    subtype = "lifecycle"
    form = "model"
    rules: [Rule]
    transitions = [ael.Transition {
        from = rule.source
        to = rule.destination
        via = [rule.operation]
        condition = " and ".join(rule.requires)
    } for rule in rules]

schema ExternalSystem[slug: str](ael.Component):
    """Provider of an interface whose behaviour Sunbeam relies on."""
    id = slug
    subtype = "external_system"
    external = True
    iri: str

schema ProviderInterface[slug: str](ael.Interface):
    """An external contract and the premise needed to use its result."""
    id = slug
    subtype = "provider_interface"
    mechanism = "api"
    iri: str
    premise: ael.AssumptionRef
