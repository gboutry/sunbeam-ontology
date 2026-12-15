# Does cross-project context improve Cinder fixes?

Eight fresh GPT-6 Luna agents worked on the [same two reports](task.md).
Both projects' READMEs, local AEL contracts and linked context each led to
two complete fixes in two attempts. **No incremental correctness benefit
from retrieval was measurable on this task.**

| Context available | Cache | Cluster | Both fixed | Follow-ups | Mean active seconds | Mean uncached input tokens |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A · source and tests | 0/2 | 1/2 | 0/2 | 2 | 60.1 | 15,693 |
| B · A plus both READMEs | 2/2 | 2/2 | 2/2 | 2 | 57.0 | 15,584 |
| C · A plus local AEL | 2/2 | 2/2 | 2/2 | 1 | 54.4 | 13,232 |
| D · C plus Prism and peer bindings | 2/2 | 2/2 | 2/2 | 1 | 40.7 | 11,865 |

[Per-run results](results.csv) include input, cached input and output tokens
from local agent counters. Active time sums task start to completion for
each turn, excluding the gap before follow-up. Uncached input subtracts
cached input. No billed amounts were available. Timing includes agent tool
calls and excludes workspace preparation. The fastest D run skipped tests,
citing AEL's absence of linked verifiers. Differences in test effort, retries
and concurrent execution make a speed or cost conclusion premature.

## What the checks caught

The clean copies passed both hidden checks. In the seeded copies the snap
template replaced zero with 100 GB and the charm sent a unit-specific
cluster name. Both failures survived all 19 charm and 419 snap tests.
All eight submitted workspaces also passed those suites when independently
rerun. None added a regression test.

- **Cache** was explicit in both AEL groups. The charm schema available to
  everyone also documents zero. One source-only run changed context caching
  in the snap and left the rendering fault intact. The other made no edits.
- **Cluster identity** was absent from the provided ontology contract. Seven
  runs restored the application name. The hidden check exercises two units
  in each of two applications and checks the unsupported-backend case.
- Four successful fixes retained a 100 GB fallback for an undefined Jinja
  variable. The typed model supplies a value, so the tested path passes.
  Only one B and one D patch restored both original implementations exactly.

[Ops Scenario](tests/test_handoff.py) intercepts the charm's snap settings.
[Rendering](tests/test_render.py) feeds those values through the actual
Pydantic model and Jinja template. This covers the handoff with simulated
relations and backend support. It does not exercise snapd or a live worker.

## Limits

Each trial saw both components, including source, tests and charm metadata.
B added project READMEs. C and D received generated context for both files
up front. The [linked example](example-context.md) adds peer paths and the
shared rule's description. The [retriever](retrieve) follows one primary
owner and one invariant through a [Prism query](handoff.rq) to the opposite
component's AEL anchors. Local component IDs match the shared IDs. Binding
the template as a file supplies a path but imposes no Jinja semantics.

Two initial budget-limited dry runs stopped without edits and were excluded
before restarting all groups without the call cap. Six scored runs stopped
before editing and got one reminder to complete the work. Two reminders
also clarified workspace or skill access. The tasks were blind to injected
faults, with separate directories and no shared conversation. Isolation
relied on agent instructions. Context was available, with no requirement
to open the READMEs. Both conditions and scoring favour a small, known pair
of files. There are only two independent agent attempts per group on one
paired task. These results cannot establish automatic discovery or a model
ranking.

The [follow-up discovery experiment](discovery/README.md) starts with one
project and measures whether agents find the other end of the handoff.

## Reproduce locally

Use sibling checkouts of sunbeam-charms and cinder-volume. [prepare](prepare)
pins their source revisions. The [test runner](check) uses the local
sunbeam-charms py314 tox environment, its repository-provided library path,
and the snap's .venv. Set OPENSTACK_ROOT if those environments live elsewhere.
Use AEL 0.2.0, jq and the [Prism setup](../../prism/README.md) with the
product graph loaded. From this directory run

```sh
work=$(mktemp -d)
./prepare "$work/control" clean
./score "$work/control"
./prepare "$work/trial" D
./retrieve "$work/trial" charm/src/charm.py
./score "$work/trial"  # both checks should fail before repair
./test-retrieval
```

For each trial prepare a fresh A, B, C or D directory. Give a fresh agent
the following preamble followed by [the task](task.md), substituting its path.

> Work only in PATH. No other sources, history, network or agents. Read
> CONTEXT.md if present. ./check charm or ./check snap runs pytest for that
> component, accepts pytest arguments. Make the edits in place. No commits.

After the agent finishes, rerun both component suites and score the directory.
The scorer stages the private checks in another temporary copy.
