# Does a peer path suffice?

Eight new GPT-6 Luna trials reused the [two discovery tasks](README.md).
All agents got the same local AEL contract, six project READMEs and
catalogue access. Four received file and symbol references from a
[hand-written index](peers.json). Four received [Prism retrieval](../retrieve)
using shared AEL identities and peer bindings.

| Context | Opened peer | Working fix | Complete submission | Mean active seconds | Mean uncached input tokens |
| --- | ---: | ---: | ---: | ---: | ---: |
| Path index | 3/4 | 2/4 | 2/4 | 52.9 | 13,180 |
| Prism | 4/4 | 4/4 | 3/4 | 63.0 | 10,644 |

The difference in complete submissions was **one run**. In the index group,
one agent stayed in the snap despite the listed charm path. Another traced
the volume name to the template but stopped before editing. In the Prism
group, one agent repaired the template but split an existing test method.
Its new test failed on the repaired code with a NameError. It gets credit
only for the working fix.

The [run data](index-results.csv) include seven follow-ups. A passing suite
alone can mean an unchanged checkout. Active time sums agent turns and
excludes setup and waits between turns. Uncached input subtracts cached
input from session counters. Billing data was unavailable. The two index
runs without edits make time comparisons especially sensitive to stopping
behaviour.

For these handoffs a static index supplies the same navigation. The extra
context may help agents use it, but two runs per task per group leave that
uncertain. Try the same short interface explanation with static links before
requiring live graph queries. A different question for maintainers is how
often the links change and how reliably each approach detects stale links.

## What changed for the agent

Both routes returned exactly the same files and symbols in both directions.
The linked output added three lines describing the interface, the service
and the interpretation of a zero size limit. Neither fault was specified.
The [parity check](test-index) compares the staged projects, documentation
and context. Both arms use the local AEL tooling. Only the linked arm
queries Prism.

The agent sees a prepared text file. This experiment measures the effect
of the extra context. It cannot establish whether a graph is cheaper to
maintain, or whether the originating tool matters when the text is identical.

## Scoring

The [run plan](index-plan) interleaves both arms. Agents received the
[existing prompt](prompt.md) and at most one standard reminder. All attempts
count. Peer discovery requires opening the relevant project. A working fix
passes the independent handoff checks. A complete submission also passes
the opened projects' suites and contributes a test that detects both the
seeded fault and a new mutation. No agent saw the scoring scripts.

Run `./test-index` with the [existing setup](README.md#repeat-a-trial).
Use `index` or `linked` as the last argument to `./prepare`. Run
`./evaluate`, both opened project suites and `./replay` on each submission.
Replay checks the patched suite before transplanting the tests.
