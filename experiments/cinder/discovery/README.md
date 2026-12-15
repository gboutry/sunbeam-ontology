# Can an agent find the other end of a configuration change?

In eight blind GPT-6 Luna runs, the linked context helped agents starting
in the snap find the upstream charm. Every agent starting in the charm
found the downstream snap. Each cell below represents two runs.

| Starting point and symptom | Context | Opened peer | Correct fix | Effective regression test |
| --- | --- | ---: | ---: | ---: |
| Snap · cache entry count | Local | 0/2 | 0/2 | 0/2 |
| Snap · cache entry count | Linked | 2/2 | 2/2 | 2/2 |
| Charm · volume type name | Local | 2/2 | 2/2 | 1/2 |
| Charm · volume type name | Linked | 2/2 | 2/2 | 1/2 |

The two unsuccessful local runs established that the snap could parse and
render a count, then stopped. Neither opened another project. Both linked
runs found that the charm populated the count from the size setting. Their
tests used distinct values for count and size.

In the opposite direction all four agents removed the worker template's
lowercase conversion. One local agent tested only the outgoing charm value.
That test passed with both broken templates. One linked agent omitted a
test and cited missing AEL verifier coverage before reporting a tooling
problem. Both patches passed the independent handoff checks.

## Interpretation

The [follow-up comparison](index.md) tests a simple peer path index against
graph-derived links with the same local contract. This experiment
cannot separate the value of the paths from the additional description of
cache semantics. It also confounds direction with the specific fault. The
smallest demonstrated benefit is locating an upstream writer that the local
code does not name.

[Per-run results](results.csv) record active agent time, including follow-up
turns, and session token counts. Local runs averaged 40.2 seconds and 10,074
uncached input tokens. Linked runs averaged 56.9 seconds and 7,440 uncached
input tokens. Two local runs ended without a patch. The comparison cannot
establish a speed or cost advantage. Billing data was unavailable.

## Design and checks

Each agent received a fresh working directory with one source project,
the same six README files, the same catalogue and one starting file.
Only the symptom and starting path varied by task. No prompt named the
peer. Source for other projects became available through `./open NAME`.
The first project opened was logged. Instructions restricted access to the
trial directory and approved helpers. This was instruction-based isolation.

Both arms received the entry file's AEL edit contract. The linked arm also
received [the retriever's](../retrieve) output in the same context file,
generated before launch. The agents had to choose whether to open the peer.
The AEL rule covers size in GB. Neither the independent count mapping nor
the spelling of a volume type appears in it.

The [plan](plan) assigns two runs per task and arm. Five unfinished runs got
one identical reminder. All attempts count. The [evaluation](evaluate) uses
Ops Scenario output, the snap configuration model and Jinja rendering. Both
seeded faults failed their respective assertions before repair. All six
fixes passed all three independent checks. All opened components' test
suites passed, including in the two runs that stopped at the wrong project.
No live cloud or snapd was involved.

A regression test earns credit only if it passes on the agent's patch and
fails for the relevant reason on both the original and a fresh mutation.
[Replay](replay) transplants just the tests, then substitutes an off-by-one
count or uppercase conversion. Inspect the failed assertions before scoring.

## Repeat a trial

Use the [parent experiment's dependencies](../README.md#reproduce-locally)
and the sibling snap-openstack-hypervisor checkout. Launch from this folder
with the product Prism graph loaded. For example, to prepare the linked
count task, run

```sh
lab=$(mktemp -d)
./prepare "$lab/run" count linked
./evaluate "$lab/run.catalog"  # expect test_cache to fail
```

Give a fresh agent only the trial path and the appropriate section of
[prompt.md](prompt.md). Keep the catalogue, evaluation and replay outside
its working directory. Afterward run

```sh
cat "$lab/run.catalog/open.log"  # absent if no project was opened
./evaluate "$lab/run"
./replay "$lab/run" count
```

Use `type` for the other task and `local` for the control. Replay exits
with 0 when changed suites pass on the patch and both mutations trigger failures, 1 for a surviving mutation
or execution error, and 2 when no tests changed.
