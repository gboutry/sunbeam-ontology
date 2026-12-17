import ael
import ael.ref

schema Domain[slug: str](ael.Constraint):
    """The boundary of a family of Sunbeam decisions."""
    id = slug
    subtype = "domain"
    category = "policy"
    scope = [ref.component("sunbeam")]
    outside_scope: str
    check:
        len(statement.strip()) > 0 and len(outside_scope.strip()) > 0

schema Responsibility[slug: str](ael.Decision):
    """One owner settles the question within a single domain."""
    id = slug
    subtype = "responsibility"
    check:
        len(governs) == 1 and governs[0].kind == "component", "Identify one responsible component"
        sorted([r.kind for r in motivated_by]) == ["constraint", "invariant"], "Identify one domain and one guarantee"

schema Scenario[slug: str]:
    """An example groups decisions and alternative workflows for an outcome."""
    id: str = slug
    title: str
    involves: [ael.DecisionRef]
    workflows?: [ael.FlowRef]
    check:
        len(involves) > 0

schema Option[slug: str](ael.Requirement):
    id = slug
    subtype = "option"
    option_for: ael.RequirementRef
    depends_on: [ael.RequirementRef]
    check:
        len(depends_on) > 0

schema Term[slug: str](ael.Constraint):
    """A distinction that constrains interpretation of the product contract."""
    id = slug
    subtype = "term"
    category = "policy"
    scope = [ref.component("sunbeam")]
    related?: [ael.ConstraintRef]
    examples?: [Record]

schema ProductGoal[slug: str](ael.Decision):
    """An agreed design direction. Acceptance describes a target, without asserting delivery."""
    id = slug
    subtype = "product_goal"
    group: "outcome" | "management_contract" | "scope"
    acceptance: str
    check:
        len(acceptance.strip()) > 0, "Give an observable test of the target"
