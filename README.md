# Sunbeam ontology

This draft describes Sunbeam’s operator contracts, product goals and the evidence needed to assess delivery. Cinder and Nova define the behaviour of their APIs. Sunbeam owns deployment, configuration and integration with the selected resources.

## Explore the ontology

The [.ael](.ael) directory holds the product vocabulary, contracts and synthetic examples.
Run `ael serve` and open **Document → Full**. Group by file and start with
[`intent.k`](.ael/intent.k) for operator outcomes or [`terms.k`](.ael/terms.k) for definitions.
The Workbench groups terms and domain boundaries under **Intent → Constraints**.
The examples describe possible deployments and observations. They are never evidence about a live cloud.

Follow a maintenance request with AEL 0.3.0.

```sh
ael inspect requirement.maintenance
ael inspect decision.admit_disruption
ael inspect invariant.disruption_capacity
ael inspect flow.enter_maintenance
ael inspect constraint.term_capacity_review
```

A domain describes who controls a decision. A scenario groups the decisions
relevant to one example. A flow orders the actions. For instance, cancellation and
normal return use different flows but share the same return scenario.
The [record types](.ael/ext/records.k) distinguish a membership from a machine
and an accepted revision from an observation. See the [examples](.ael/topology_examples.k)
for two models that both number a machine `0`.

## Product goals and release commitments

The [development goals](.ael/goals.k) record 19 operator outcomes, five shared
management contracts and four scope decisions. Each `product_goal` is an AEL
decision with a rationale and an observable acceptance case. Its `motivated_by`
links identify existing requirements and decision boundaries. Its `governs`
links identify the components, operations, states or flows the choice shapes.

```sh
ael inspect requirement.maintenance
ael inspect decision.maintenance
ael inspect decision.predictable_change_execution
```

The requirement covers interruption and safe return. The goal adds automatic
sequencing and provider delegation. A working manual procedure can satisfy
the first while leaving the second open. A goal alone supplies no evidence
of implementation.

Keep long-term goals on main. For a release, use its matching ontology revision
and carry only applicable commitments into requirements and constraints.
Record known implementation shortfalls explicitly and distinguish them from
missing verification. Assess each commitment against evidence from the matching
component revisions. The global model owns public responsibilities. Snap
OpenStack owns execution details and each charm owns its local reconciliation
and status reporting.

## Core capabilities

The [core catalogue](.ael/intent.k) describes 13 cloud management outcomes. Each one draws on existing decision domains. Inspect a requirement to see its domains and worked examples. Core status describes product scope. It says nothing about whether a particular deployment enables or supports a capability.

- Observability makes health signals available. Validation checks selected expectations and identifies missing results. Neither alone proves high availability.
- Administrative access concerns authority over a deployment. Keystone integration describes a service available to the cloud.
- Release management selects a compatible target. Refresh and upgrade coordinate the transition to it.
- Node removal changes membership in a surviving cloud. Decommissioning retires the deployment itself. Resource ownership determines what may be released.
- Backup and recovery cover selected managed applications. A successful application backup gives no assurance about tenant volume contents.

Read the [operator requirements](.ael/intent.k) for the acceptance example and the limit of Sunbeam’s responsibility for each core capability. In the AEL workbench, choose **Document → Full** to see both fields. For example, the maintenance requirement covers cancellation while an independent placement restriction is still active. The [node workflows](.ael/nodes.k) link entry, cancellation and return to that requirement.

The [documentation map](sources.md) explains the vocabulary, evidence and open questions. The service integrations remain examples for studying dependencies. The payload sees only its local vocabulary.

## Which machine does a change target?

A connection selects a cloud and optionally a region. A Sunbeam deployment
manages a set of members. In the [multi-region example](.ael/topology_examples.k),
the secondary deployment consumes Keystone and Horizon from the primary.
Each has its own Juju controller. Both happen to have a model named
`openstack-machines` and a machine numbered `0`.

| Region | Deployment | Juju controller | Model name | Machine number | Hostname |
| --- | --- | --- | --- | --- | --- |
| RegionOne | Primary | Controller 1 | openstack-machines | 0 | node-1 |
| RegionTwo | Secondary | Controller 2 | openstack-machines | 0 | node-1 |

To resume work in RegionOne, resolve the original deployment and model
identity, then check which admitted machine the reference identifies.
A model name and number alone match both rows. An external controller
can also manage models for several deployments. The controller name
alone cannot establish the target either.

```mermaid
flowchart LR
    D[Deployment] -->|in| R[Region]
    R -->|belongs to| C[Cloud]
    D -->|uses| J[Juju controller]
    J -->|manages| M[Model]
    N[Machine reference] -->|scoped by| M
    N -->|identifies| A[Membership]
    A -->|in| D
    A -->|admits| H[Machine incarnation]
    A -->|assigned| Role
    U[Unit] -->|placed on| A
```

Both members have the storage role. Only RegionOne has a recorded Cinder
unit. The role describes a Ceph responsibility. Evidence of unit placement
must come from the deployment.

The [retry example](.ael/changes.k) compares the original cloud,
region, deployment, membership and machine incarnation with the distinct candidates
for one lookup. Two aliases can identify one target. A missing result,
an ambiguous lookup, a new admission or a replacement machine leaves
identity unconfirmed. Stop before applying another effect.

The graph uses synthetic identifiers. A real provider adapter must establish
how it distinguishes incarnations over time. A hostname, a model-local number
or a provider record observed at only one point in time cannot establish
that continuity by itself.

## External contracts

The [orchestration contracts](.ael/providers.k) and [snap settings contract](.ael/payload.k)
name what Sunbeam relies on when using each interface. Each assumption
describes what could go wrong and which decision needs more evidence.
Only the interfaces involved in a particular change apply. For example,
MAAS allocation ownership matters when releasing a managed machine.
It does not apply to a manually supplied host.

For a maintenance visit, Kubernetes can report a scheduling restriction
while pods remain on the node. Nova can report a disabled compute service
while instances remain on the host. Sunbeam must account for the remaining
work separately. The [placement rule](.ael/nodes.k) owns that decision.
The providers retain control of scheduling.

## Does the target still match the request?

The [desired state](.ael/reconciliation.k) comes from the latest accepted revision for the target and scope. A proposal based on an older revision needs reassessment. Accepting a change establishes what Sunbeam should achieve. Observing the target establishes what actually took effect.

The [worked comparisons](.ael/evidence_examples.k) answer a different question from the request history. If a worker drifts after a confirmed change, the original request remains confirmed. If a reply was lost, a mismatch alone cannot establish that the earlier action has stopped. Check outstanding work before deciding whether to retry.

## Decision ownership

A domain groups related decisions across workflows. A decision belongs to one domain and has one accountable Sunbeam component. Several components can preserve the same guarantee at different boundaries. Providers supply observations and implement their own policies.

The [domain catalogue](.ael/domains.k) defines context, membership, placement, availability, configuration, capabilities, storage, networking and trust. Each definition names the limit of Sunbeam's responsibility. The [worked scenarios](.ael/scenarios.k) and [boot validation](.ael/evidence_examples.k) exercise six domains. The other three have definitions only. These are proposed contracts for review.

Inspect the [decision contracts](.ael/responsibilities.k) to see the owner and AEL invariant for each question. Domain assignments live in the product graph so the payload contract can stand alone.

### Node maintenance

A maintenance request targets a member in cloud A. The operator switches to cloud B and retries. Context keeps the request tied to A. Membership must establish that the same member still exists there. If a replacement has taken its name, stop before acting on the replacement.

Placement checks the provider's exclusion for that member. Existing workloads can still be present. Availability asks a different question. If the cloud tolerates one loss and another node is already committed to disruption, a second request cannot proceed, even if each request would pass alone.

The [node contracts](.ael/nodes.k) describe the proposed obligations of snap-openstack. They leave provider scheduling and quorum policy with their respective systems. Concurrent admission and recovery require separate implementation tests.

### Which losses can the service still tolerate?

A failure domain groups machines that can fail together. A rack and a power feed can overlap. For each affected service, consider existing losses, outstanding commitments and the proposed change together. Then check whether the remaining verified capacity can withstand the losses required by the service owner.

The [worked example](.ael/topology_examples.k) puts two replicas in rack A and one each in B and C. With B down, maintaining C leaves two replicas in A. Both disappear if A fails. Sunbeam must defer that change even if the service currently responds.

The example assumes interchangeable replicas. The service owner defines what capacity is usable and what failures the service must tolerate. Infrastructure providers supply evidence about shared exposure. The [admission contract](.ael/nodes.k) leaves quorum and failover behaviour to the service.

### Changes across workflows

[Change requests](.ael/changes.k) bind authority, intent and identity across retries. The [shared flow schema](.ael/ext/vocabulary.k) wraps each change in admission and reconciliation. The product graph connects each scenario to its decisions. AEL checks the local contracts, and the [integration check](tests/test_ontology.py) checks that the flow and responsible component preserve each linked guarantee.

| Change | Evidence that matters |
|---|---|
| Join | A lost registration reply leaves the original claim pending. Confirm membership and usable roles before counting capacity. |
| Enter maintenance | Count known failures and outstanding disruptions. Confirm exclusion and account for work already there. |
| Cancel entry or leave maintenance | Resolve outstanding moves, release only this visit's restriction and check that placement is open before reporting recovery. |
| Remove | Share disruption and exclusion decisions with maintenance. Account for remaining obligations before retiring membership. |

A request and a visit have different lifetimes. Confirming entry ends the entry request. The visit still holds its disruption allowance until capacity is restored. A lost reply leaves the request pending and the visit at its last confirmed phase.

```mermaid
stateDiagram-v2
    requested --> admitted : authorized and compatible
    requested --> refused : rejected before effects
    admitted --> pending : unsettled
    pending --> admitted : safe continuation after rechecking intent and target
    pending --> confirmed : outcome established
    admitted --> confirmed : outcome established
    admitted --> refused : no effect and nothing outstanding
    pending --> refused : no effect and nothing outstanding
```

For example, removal and maintenance can overlap on membership, exclusions and disruption capacity even if the target names differ. The comparison follows calls and reports shared state with at least one writer, excluding progress private to each request. It cannot determine actual resource identities or detect undeclared effects.

```sh
python3 -B tests/contracts.py remove enter_maintenance
uv run --no-project --with hypothesis==6.174.1 python -B -m unittest discover -s tests -v
```

The [model tests](tests/test_changes.py) use the compiled transition requirements. Each required fact must be supplied explicitly. The competing changes example assumes indivisible admission and one available disruption. It explores retries, missing replies and both admission orders. A confirmed disruption still consumes capacity throughout this example. The example neither implements coordination nor exercises a live provider. The state models describe logical ownership without choosing a persistence mechanism.

## Block storage

An operator requests a storage backend. Sunbeam integrates Cinder with that backend. A volume attachment can exercise the deployment, but attachment policy, volume lifetime and data durability belong to the upstream service and backend. An unsuccessful operation alone cannot identify a Sunbeam defect.

```mermaid
flowchart TD
    C[Block storage capability] -->|provided by| S[Block storage service]
    S -->|realised in part by| W[Volume worker]
    P[Cinder volume snap] -->|packages| W
    O[Cloud orchestration] -->|declares desired deployment| A[Application model]
    A -->|conveys settings| R[Volume operator]
    R -->|configures through| I[Volume configuration]
    P -->|exposes| I
    W -->|accepts| I
    W -->|uses| H[Host resources]
    W -->|uses| B[Storage backend]
```

Arrows describe responsibilities. They do not prescribe imports or a single deployment topology.

## Shared vocabulary

| Term | Meaning | Example |
|---|---|---|
| Cloud | Scope in which users request capabilities and operators manage services | One cloud spanning two regions |
| Deployment | Installation managed by Sunbeam | The secondary deployment in RegionTwo |
| Core capability | Cloud management outcome owned by Sunbeam | Return a member to service after maintenance |
| Service integration | Outcome delivered through an integrated service | Block storage with the selected backend |
| Service | Function offered through a defined interface, potentially across multiple workloads | Block storage |
| Workload | Role of running software | Cinder volume worker |
| Payload | Deployable software that supplies one or more workloads | A snap or container image |
| Operator | Software reconciling workload configuration and dependencies | Cinder volume charm |
| External system | Provider outside the component boundary | snapd for a payload |
| Host | Environment supplying local execution resources | A compute machine |
| Dependency | Resource or behaviour a consumer requires from a provider | Storage capacity supplied by a backend |
| Interface | Contract defining what passes between provider and consumer | Volume worker configuration |
| Intent | Requested outcome for a target | Enable an image cache without a size limit |
| Configuration | Settings expressing intent at one interface | A cache limit in gigabytes |
| Guarantee | Behaviour a Sunbeam component is responsible for preserving | Report readiness only for the requested backend |
| Assumption | External premise on which a guarantee relies | A backend response corresponds to the current request |
| Observation | Result recorded for a specific target and time, with its source | A backend connection timed out |
| Readiness | A claim that a named subject can fulfil its responsibility under stated conditions | A worker can serve its configured backend |

## What can we claim about a volume worker?

The [worker contract](.ael/volume.k) uses AEL's `preserves` edge to identify the component responsible for a guarantee. A readiness guarantee names its subject and the evidence required to report it ready. The `assumes` edge identifies a premise supplied outside that responsibility. Each assumption describes what breaks if it fails.

For example, the worker may be running with the correct configuration while a check of backend A times out. That observation leaves the required connectivity evidence missing. A successful response for backend B cannot fill the gap. If the check returns a cached response for B as if it came from A, the response identity assumption is challenged. The reporting obligation still applies.

The [observation schema](.ael/ext/records.k) describes records separately from the rule. A valid record can describe failure. Without sufficient current evidence the readiness claim remains unestablished. AEL acceptance examples and `required_evidence` describe what to check and never count as measurements.

## Where meaning changes

| Owner | Question it answers | Vocabulary it owns locally |
|---|---|---|
| [Sunbeam product](.ael/product.k) | Does the deployed integration match the request? | Capabilities, services, acceptance |
| [snap-openstack](.ael/control.k) | Did the requested deployment converge? | Membership, roles, placement, manifests, Juju model changes |
| [sunbeam-charms](.ael/control.k) | Has this unit reconciled its responsibilities? | Juju applications, units, relations, events and status |
| [cinder-volume](.ael/volume.k) | Can the worker use its configured backend? | Volume settings and storage backend behaviour |
| [snap-openstack-hypervisor](.ael/hypervisor.k) | Can the compute workload use its host resources? | Compute settings and host networking |

A unit can report Active while Cinder reports a different backend from the one requested. The unit status alone cannot establish that the integration matches the request. A matching backend and a running service are evidence of deployment. They leave end-to-end availability unproven.

## What does a failed dependency tell us?

A backend failure puts the workers using that backend in question. Other workers may still serve requests. Follow the [dependency paths](.ael/integrations.k) to identify which outcomes to check, then assess each outcome in the affected region.

In the [boot example](.ael/evidence_examples.k), a regional block storage check failed. Sunbeam cannot confirm boot from an existing volume. The separate image boot check and its dependencies passed. Those results say nothing about running instances or other regions.

## Worked handoff

For the Cinder image cache, the charm setting `image-volume-cache-max-size-gb` maps to the snap setting `cinder.image-volume-cache-max-size-gb`. With caching enabled, changing 100 to 0 requests an unlimited size. A consumer that retains 100, disables caching or drops the update fails this example.

The charm owns translation to the snap setting. The snap owns applying the value to the worker. A local snap test can start at the snap setting with no knowledge of the caller. A separate integration test must observe the effective limit after the change. The [interface](.ael/volume.k) requires both parties to preserve zero. Cinder owns its interpretation.

## Use the model

Run the [model tests](tests/test_ontology.py) alongside the AEL checks.
KCL validates the structure and scope of each record. The [assessments](tests/assessments.py)
compare evidence across records, resolve transitive dependencies and count survivors
after a shared failure. A passing schema check alone cannot establish that an option
is available or that a disruption is safe.

From this directory with AEL 0.3.0, run:

```sh
ael check --strict
ael vet
ael map
ael inspect requirement.maintenance
ael inspect requirement.block_storage
ael inspect component.volume_snap
ael inspect invariant.volume_ready
ael inspect flow.remove
ael inspect flow.configure_cache
ael inspect invariant.same_target
ael inspect assumption.model_identity
```

The product view includes consumers of a component. To check a payload's own view independently, select its declarations and the [shared payload environment](.ael/payload.k) in a temporary directory:

```sh
view=$(mktemp -d)
mkdir "$view/.ael"
cp -r .ael/kcl.mod .ael/ext .ael/payload.k .ael/volume.k "$view/.ael/"
ael --no-daemon --root "$view" check --strict
ael --no-daemon --root "$view" vet
ael --no-daemon --root "$view" inspect component.volume_worker
```

For the hypervisor, substitute `hypervisor.k` and `component.hypervisor`. Both views must resolve without the product or control declarations. Referencing an orchestration-only component in an isolated payload must fail. The isolation tests also exercise this boundary. The combined product check alone cannot enforce it.

## Decisions for maintainers

- Provider owners need to identify the evidence that distinguishes a replacement machine or a reused allocation before enabling automated retries.

- Sunbeam maintainers and service owners need to agree on the disruption limits and evidence for each role before enforcing maintenance admission.
- Service owners need to agree on the evidence required to declare readiness and how long observations remain useful. The examples describe desired outcomes, not existing health checks.
- Sunbeam maintainers need to choose how repositories consume versioned definitions before adopting local specs. Keep shared interface meaning here and source bindings, verification commands and implementation choices with their owning projects.
