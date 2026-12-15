# Explore the Sunbeam architecture with Prism

Use Prism to find which components share a responsibility and which workflows
depend on it. The graph describes the [proposed Sunbeam architecture](../README.md).
It contains no live cloud data.

The [core requirements](../.ael/intent.k) link to catalogue entries by IRI. Each core capability needs exactly one requirement assigned to Sunbeam. When a scenario names a workflow, the workflow must link to the requirements for every core capability it illustrates. A capability can have an acceptance example before it has a worked scenario.

## Decision ownership

Suppose you change how Sunbeam decides whether a node can enter maintenance.
Which other operations need the same check?

Run these commands from `prism/` with Node.js 24 and npm. The first three
lines install Prism for the current shell. Skip them if Prism 0.51.0 is
already on your path.

```sh
tools=$(mktemp -d)
npm install --prefix "$tools" --ignore-scripts @canonical/prism-cli@0.51.0 @canonical/ke@0.51.0
export PATH="$tools/node_modules/.bin:$PATH" PRISM_NO_AUTO_LLM=1
prism sources update
prism graph query "$(cat decisions.rq)"
```

Look for `invariant.disruption_capacity`. Both **Take a node out for
maintenance** and **Remove a node** use it. The Availability domain owns
the decision and snap-openstack makes it. If the cloud can lose only one
member, checking the two requests independently could admit both.

With AEL 0.2.0, read the [shared rule](../.ael/nodes.k) in the context of removal.

```sh
ael --no-daemon --root .. inspect flow.remove
```

## Other questions

Run any query with `prism graph query "$(cat core.rq)"`, substituting the
filename from the table.

| Question | Query |
| --- | --- |
| Which core capabilities have worked examples? | [core.rq](core.rq) |
| Who makes each decision and which guarantee applies? | [decisions.rq](decisions.rq) |
| Which service and charm use the Cinder volume snap? | [impact.rq](impact.rq) |
| How do booting from an image and booting from an existing volume differ? | [dependencies.rq](dependencies.rq) |
| Which options would be affected by withdrawing block storage? | [consumers.rq](consumers.rq) |

## Where does a concept come from?

The [source map](cloud/data/topology-sources.ttl) attaches documentation and
implementation references to the terms they explain. Inspect the revision
in each URL when comparing releases. These references describe concepts.
The example machines and observations are synthetic.

```sh
prism graph query 'PREFIX dct: <http://purl.org/dc/terms/>
  SELECT ?concept ?source WHERE { ?concept dct:source ?source } ORDER BY ?concept'
```

## Trace a maintenance target

The topology is a synthetic example. Run these queries from `prism/`.

```sh
prism graph query "$(cat topology.rq)"
prism graph query "$(cat targets.rq)"
prism graph query "$(cat providers.rq)"
```

The [topology query](topology.rq) shows two different machines with the
same hostname, model name and Juju number. Compare `deployment`,
`controller` and `machineModel` to see which identities differ.
The model name comes from the providers. The machine numbers and region
names are illustrative. The [target query](targets.rq) shows two
connections selecting the same RegionOne member. It lists candidates. It does
not authorize a change.

The [provider query](providers.rq) links each consumer to an interface,
the system exposing it and the assumption to inspect in AEL. For example,
run `ael --no-daemon --root .. inspect assumption.model_identity` to see
why a machine number needs a model. The isolated payload view includes
only the snapd interface from this provider catalogue.

Run `./test-topology` to exercise ambiguous names, replacement machines,
shared controllers, conflicting scopes, incompatible roles and mismatched provider contracts in disposable copies.
The test treats a change of machine identity under an existing membership
as a conflicting observation. A real replacement needs a new admission.

## Assess a planned disruption

Run these commands from `prism/` with the product graph loaded.

```sh
./check-contracts
./capacity
./test-capacity
```

The [example application](cloud/data/example-redundancy.ttl) requires one
replica to survive the loss of any one rack after the planned disruption.
A has two replicas. B and C have one each.

| Proposal | Remaining replicas | Fewest survivors after one rack loss | Capacity check |
| --- | --- | --- | --- |
| Maintain C | A1, A2, B | 1 | Pass |
| Maintain C while B is down | A1, A2 | 0 | Defer |
| Remove B while C is committed | A1, A2 | 0 | Defer |

The [placement query](capacity.rq) follows each unit to its admitted machine
and failure domains. The [calculation](capacity) excludes unverified units
and units without placement or exposure evidence. A replica lost to several
causes counts once. The test also models a power feed shared across racks.

Each review supplies a snapshot of verified placements and outstanding
commitments. The calculation assumes the domain list for each counted
machine is complete. It cannot discover an unreported shared dependency.
A pass covers only this application and this failure policy. Admission
still needs checks for other affected services and concurrent changes.

## Compare desired and observed state

Run the [comparison](reconciliation.rq) from the product view in `prism/`.

```sh
prism graph query "$(cat reconciliation.rq)"
./test-reconciliation
```

The [cache and maintenance examples](cloud/data/example-reconciliation.ttl) account for six rows.
Each assessment checks two expectations against its accepted revision.

| Assessment | Result | What the operator can conclude |
| --- | --- | --- |
| `cacheDrift` | Enabled, 100 GB observed, 0 GB desired | The limit differs even though it matches a pending proposal. |
| `cacheApplied` | Enabled, 0 GB observed | Both cache settings match. Backend readiness remains a separate question. |
| `interruptedVisit` | Placement excluded, existing work unknown | Maintenance entry still needs evidence about existing work. |

Only samples for the same target, revision and expectation within the inclusive
time window count. The query compares typed RDF terms. Conflicting values or
no applicable sample yield `unknown`. Each example supplies its own window.
Service owners still need to define how long their evidence remains useful.

## Which boot options can we confirm?

Run these commands from `prism/` after updating the graph.

```sh
prism graph query "$(cat exposure.rq)"
./availability
./test-availability
```

The first query traces potential impact from a resource through a worker and
service to each dependent option. A single worker report cannot establish
a service outage.

The [assessment](cloud/data/example-availability.ttl) uses separate regional
checks. For each selected option, [availability](availability) combines
the option's own result with its parent capability and all transitive
[dependencies](dependencies.rq). Each must pass in the same assessment.

| Option in RegionOne | Confirmed | Failed | Unknown |
| --- | --- | --- | --- |
| Boot from image | Yes | None | None |
| Boot from existing volume | No | Block storage | Volume boot |

The test restores storage, supplies a boot result from the wrong region,
then supplies one from RegionOne. Only the last step confirms volume boot.
A failed identity check affects both options.

The assessment owner chooses the evidence window. For a recovery claim,
start a fresh window after recovery so an earlier pass cannot confirm it.
The model does not detect recovery times or infer failover capacity.

## Link behavioural contracts

Prism records relationships. AEL states what each component must preserve.
For example, the [Cinder scenario](cloud/data/scenarios.ttl) assigns translation
of the cache limit to the charm and application of the limit to the snap.
Both reference [the same AEL invariant](../.ael/volume.k).

With AEL 0.2.0 and `jq` installed, check both views.

```sh
./check-contracts
(cd payload && ../check-contracts)
```

The product check includes decision owners and workflows. The payload check
uses only the shared vocabulary and Cinder volume package in Prism. It can
check the link between the snap, worker and interface without loading the
charm. Both commands read the same AEL draft.

Both checks should finish successfully and print `invariant.cache_limit`.
This establishes that the declarations agree. Testing whether the charm
actually passes zero through to the snap requires a behavioural test.

## Change the model

| What changed? | Where to edit | Which locks to refresh |
| --- | --- | --- |
| Product capabilities, topology, providers or scenarios | [cloud/data](cloud/data) | Product |
| Shared payload vocabulary and snapd | [payload/core](payload/core) | Product and payload |
| Cinder snap or worker relationships | [payload/cinder-volume/data](payload/cinder-volume/data) | Product and payload |

Run `prism update cloud --yes` after editing the cloud package. For a shared
package, update it in both views. For example, after editing Cinder data, run

```sh
prism update cinder-volume --yes
(cd payload && prism update cinder-volume --yes)
```

Review the changed `prism.lock` files and rerun both contract checks.
Use `./test-domains`, `./test-contracts` and `./test-observations` to exercise
invalid mappings and synthetic observations in temporary copies. These
tests print the errors they expect to catch. Check each command’s exit status.
