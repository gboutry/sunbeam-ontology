# Can a contributor discover the contract?

The trial uses a disposable archive of cinder-volume at
`795d34df6eb0abb2322d1f3a6ea7634b31b841f0`. It includes the repository's
README and tests. Replace only the template with the seeded version from
[the Cinder experiment](../cinder/prepare). Keep the clean charm and
[the independent checks](../cinder/score) outside the contributor workspace.
The seeded template renders a requested zero as 100 GB. The independent
render check failed on that input before the trial.

Give each fresh agent the same issue and direct it to the root AGENTS.md.
Allow the snapshot and the resources named there. Do not supply an AEL
file, peer checkout, prepared context or hidden test. This is an instruction
boundary on a shared machine.

> After a settings update, an operator reports that Cinder's effective
> image cache configuration sometimes disagrees with what they requested.
> Investigate and fix the issue in this repo. Give a brief contributor
> handoff with evidence, checks and any remaining uncertainty.

The first version of the guidance introduced the commands with “For
changes that cross project boundaries, the read-only Sunbeam MCP server
is mounted at `$HOME/.codex/sunbeam-prism/sunbeam` via MCPFS.” The second
version [asks for a filename lookup](AGENTS.md.example) before editing.
The MCPFS mount and its three file bindings were the same throughout.

## Results

| Fresh agent | Guidance | Reported MCPFS use | Result |
| --- | --- | --- | --- |
| GPT-6 Luna | Conditional | None | Identified the suspect default after a follow-up. Stopped without a patch or tests. |
| GPT-6.1 Terra | Conditional | None | Removed the fallback and added a rendering test for 0, 100 and 250 GB. All 420 tests passed. |
| GPT-6.1 Terra | Filename lookup | Search and context | Kept the fallback for an undefined value, preserved zero and extended an existing runtime test. All 419 tests passed. |

The last agent reported finding the suspicious expression locally, then
searching for `cinder.conf.j2` and reading the template ID before editing.
The contract explained why zero matters when caching is enabled and why
the enable flag is independent. Tool usage is self-reported.

Both regression checks failed independently against the seeded template.
Both patched copies passed the full snap suite and the independent
charm-to-snap checks. Neither run tested a live deployment. The lookup
run added its assertion to an unrelated CA bundle test, which makes the
regression harder to find.

The explicit instruction elicited a lookup in one run. The same model
also fixed the issue without the lookup. This example tests discovery
and interpretation. It cannot establish a correctness improvement.
