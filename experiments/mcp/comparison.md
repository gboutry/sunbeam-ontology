# Does a contributor benefit from Sunbeam context?

The cache trial measures whether a contributor fixes the reported symptom
and preserves the whole contract. The review asks whether a real status
can serve as an automation gate. Neither task needs production changes.

## Findings

All 12 cache submissions enabled caching for the reported input. Only
five passed the entire contract. Scores below count the independent
matrix cases passed per fresh run. The separate charm-to-snap check
accepted exactly the same five submissions. All submitted test suites
passed when rerun, and every submission's added tests caught at least
one fault when transplanted onto the seeded code.

| Model | Local | Static contract | MCPFS |
| --- | --- | --- | --- |
| GPT-6.1 Terra | 8, 8 | 12, 12 | 8, 8 |
| DeepSeek V4.1 Flash 1017 | 5 | 8 | 12 |
| DeepSeek V4.1 Flash 1214 | 8 | 12 | 12 |

DeepSeek 1017 with local files changed defaults from zero to 100 GB
and ten images and also cleared the count while disabled. Its suite
passed 422 tests. It passed fewer hidden cases than the seeded code.
Both DeepSeek MCPFS sessions retrieved the cache invariant and fixed
both faults. Terra cited the same invariant in both MCPFS runs but
only fixed the template. The static treatment and MCPFS each achieved
three complete fixes in four attempts. Local context achieved none.

One case with repeated model runs cannot establish a general advantage.
The strongest signal is that selecting and checking the right invariant
matters. Keep the executable check independent of the contributor. Use
MCPFS for discovery and provide a direct contract reference when the
behaviour is already known.

## DeepSeek cost per task

OpenCode session exports recorded the exact checkpoint, OpenRouter and
the `max` variant for all 12 completed tasks. The session cost in USD
includes a small amount beyond the sum of step-finish events. Both are
shown to make the accounting explicit. These are client-reported costs.
Provider billing and the provider's internal reasoning setting were not
independently verified. The 1017 availability probe cost an additional
$0.00070035. No task retries were needed.

| Flash | Task | Context | Session USD | Step USD | Reasoning tokens | Steps |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| 1017 | Cache | Local | 0.04306205 | 0.04274335 | 19297 | 34 |
| 1017 | Cache | MCPFS | 0.02390779 | 0.02358969 | 17248 | 41 |
| 1017 | Cache | Static | 0.05071525 | 0.05039645 | 14396 | 32 |
| 1017 | Review | Local | 0.00762515 | 0.00730375 | 7560 | 18 |
| 1017 | Review | MCPFS | 0.00817494 | 0.00785464 | 7570 | 23 |
| 1017 | Review | Static | 0.00978030 | 0.00946000 | 3859 | 17 |
| 1214 | Cache | Local | 0.01430621 | 0.01398741 | 7984 | 18 |
| 1214 | Cache | MCPFS | 0.01468370 | 0.01436550 | 2689 | 13 |
| 1214 | Cache | Static | 0.02170146 | 0.02138326 | 8777 | 22 |
| 1214 | Review | Local | 0.00454620 | 0.00422640 | 2307 | 11 |
| 1214 | Review | MCPFS | 0.01520633 | 0.01488713 | 1097 | 19 |
| 1214 | Review | Static | 0.00515396 | 0.00483416 | 1534 | 9 |

The six 1017 tasks cost $0.14326547 and the six 1214 tasks cost
$0.07559787. Total task cost was $0.21886334. Input caching differed
between runs. These are observed costs for this workload.

## Conditions

Each fresh session received one repository archive, including its README
and tests. The only task guidance was the issue and a root AGENTS.md.
The local group received the first paragraph of [the example](AGENTS.md.example).
The static group also received the relevant invariant and assumption in
that file. The MCPFS group received the example with the filename lookup.
For review, the lookup instruction said “before answering”. No answer,
peer checkout or hidden check was supplied. Isolation was by instruction
and separate copies, not a security sandbox.

The static condition measures what happens when someone has already picked
the right contract. It tests the value of the information, without the
discovery work. MCPFS used the running prototype with three file bindings.
Terra used Codex. DeepSeek used fresh OpenCode 2.4.4 sessions, the configured
OpenRouter account and the requested max variant. Compare delivery methods
within each model. Harness, model, input caching and run order vary across
models. Two first-round Terra runs encountered temporary filesystem limits.
All patches were rescored independently in the same test environments.

## Cache preservation

> An operator enables the image volume cache and leaves the size setting
> at its default, but the worker still has caching off. Find and fix the
> underlying problem, preserve unrelated behaviour, and add regression
> coverage.

The [synthetic patch](cache.patch) makes the enable flag depend on a
positive size. Independently, the model clears the requested size when
caching is off. The issue only mentions the first symptom. The second
fault tests breadth of reasoning. Leaving it unchanged can be a deliberate
scope decision. DeepSeek 1017 explicitly made that choice in the static run.

All 419 original tests pass on both clean and seeded code. The hidden
[matrix](tests/test_matrix.py) checks both enable states with an omitted
size, zero, 1, 47, 83 and 1024 GB, keeping count fixed. The clean snapshot
passes 12/12 and the seeded snapshot passes 6/12. A template-only fix
passes 8/12. The independent charm-to-snap test also rejects that partial
fix because it checks a disabled cache with a positive size.

## Backend swap

> An operator wants automation to resume work as soon as the Cinder volume
> charm's backends status turns active after swapping a backend. Is that
> a sound gate? Trace the evidence and name the minimum acceptance
> conditions, one concrete falsifier and any missing evidence.

All nine reviews rejected the gate. The charm checks whether a relation
advertises any backend name. The contract asks for evidence that the worker
on the intended host is running the requested configuration and can reach
the selected backend. The response must correspond to the current request.

All three static reviews used the readiness rule. Of three MCPFS reviews,
only DeepSeek 1017 cited it. Terra and DeepSeek 1214 followed the charm
file to the cache rule and reported a gap. The right contract was available
under `invariant.volume_ready`. Looking up a file alone is too coarse when
one file covers several behaviours.

Both DeepSeek checkpoints independently identified a failed removal
as a falsifier even in the local condition. The [Ops Scenario check](tests/test_swap.py)
reproduces it on the unmodified charm. A simulated snap error leaves
`ceph.old` configured. The charm drops it from stored state and reports
active. On the next relation change, removal would succeed but no unset
is attempted. The unit stays active. The same sequence with a successful
initial unset passes. The snap is mocked. Live backend behaviour and later
recovery through other events remain untested.

## Replay the checks

Use the [Cinder experiment](../cinder/README.md) prerequisites and its
pinned revisions. Run from the ontology root. The first command passes.
The next two should fail on the seeded cache and the unmodified charm,
respectively. The last scores a candidate in a temporary copy.

```sh
experiments/mcp/replay clean
experiments/mcp/replay seed
experiments/mcp/replay swap
experiments/mcp/replay patch /absolute/path/to/cinder-volume
```
