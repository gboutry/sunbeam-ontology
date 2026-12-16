import ael
import regex

type Value = bool | int | float | str

timestamp = lambda value: str -> bool {
    regex.match(value, r"^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?(Z|[+-]\d{2}:\d{2})$")
}

schema Record:
    id: str
    label: str
    check:
        len(id.strip()) > 0 and len(label.strip()) > 0

schema Cloud[slug: str](Record):
    id = slug

schema Region[slug: str](Record):
    id = slug
    in_cloud: Cloud

schema AvailabilityZone[slug: str](Record):
    id = slug
    in_region: Region

schema Connection[slug: str](Record):
    id = slug
    selects_cloud: Cloud
    selects_region?: Region
    check:
        not selects_region or selects_region.in_cloud.id == selects_cloud.id

schema JujuController[slug: str](Record):
    id = slug

schema Deployment[slug: str](Record):
    id = slug
    in_region: Region
    uses_controller: JujuController
    uses_shared_services_from?: Deployment
    check:
        not uses_shared_services_from or uses_shared_services_from.in_region.in_cloud.id == in_region.in_cloud.id

schema FailureDomain[slug: str](Record):
    id = slug

schema Machine[slug: str](Record):
    id = slug
    hostname?: str
    exposed_to?: [FailureDomain]

schema Role[slug: str](Record):
    id = slug
    responsibility: str

schema Membership[slug: str](Record):
    id = slug
    in_deployment: Deployment
    admits: Machine
    assigned_role?: [Role]
    check:
        not assigned_role or len(assigned_role) == 1 or all role in assigned_role {role.id != "region_controller_role"}

schema ApplicationModel[slug: str](Record):
    id = slug
    model_name: str
    managed_by: JujuController
    in_deployment: Deployment
    check:
        len(model_name.strip()) > 0
        managed_by.id == in_deployment.uses_controller.id

schema MachineReference[slug: str](Record):
    id = slug
    in_model: ApplicationModel
    machine_number: str
    refers_to: Membership
    check:
        len(machine_number.strip()) > 0
        in_model.in_deployment.id == refers_to.in_deployment.id

schema Application[slug: str](Record):
    id = slug
    in_model: ApplicationModel

schema Unit[slug: str](Record):
    id = slug
    unit_of: Application
    placed_on?: Membership
    runs?: [ael.ComponentRef]
    check:
        not placed_on or placed_on.in_deployment.id == unit_of.in_model.in_deployment.id

schema CapacityReview[slug: str](Record):
    id = slug
    assesses: Scenario
    protects: Application
    minimum_survivors: int
    verified_unit: [Unit] = []
    lost_member: [Membership] = []
    committed_member: [Membership] = []
    proposed_member: Membership
    check:
        minimum_survivors >= 1
        proposed_member.in_deployment.id == protects.in_model.in_deployment.id
        all member in lost_member {member.in_deployment.id == protects.in_model.in_deployment.id}
        all member in committed_member {member.in_deployment.id == protects.in_model.in_deployment.id}
        all unit in verified_unit {unit.unit_of.id == protects.id}

schema Expectation[slug: str](Record):
    id = slug
    desired_value: Value
    checks_outcome?: ael.RequirementRef
    check:
        not checks_outcome or desired_value == True

schema IntentRevision[slug: str](Record):
    id = slug
    resource: Record
    expects: [Expectation]
    check:
        len(expects) > 0

schema Assessment[slug: str](Record):
    id = slug
    assesses: Scenario
    accepted_revision: IntentRevision
    proposed_revision?: [IntentRevision]
    since: str
    as_of: str
    check:
        timestamp(as_of)
        timestamp(since)

schema StateSample[slug: str](Record):
    id = slug
    resource: Record
    for_revision: IntentRevision
    checks: Expectation
    observed_value: Value
    observed_at: str
    source: str
    check:
        timestamp(observed_at)
        len(source.strip()) > 0

schema WorkloadObservation[slug: str](Record):
    id = slug
    observes: ael.ComponentRef
    criterion: ael.InvariantRef
    target: str
    observed_at: str
    source: str
    finding: str
    check:
        timestamp(observed_at)
        len(source.strip()) > 0 and len(target.strip()) > 0 and len(finding.strip()) > 0
