# Look up a Sunbeam contract from a source file

An agent editing one repository can follow a setting into a peer project
without checking out its source. The server joins Prism concepts to AEL
entities by IRI. It serves a snapshot over stdio with two tools, `search`
and `context`. Neither tool takes a filesystem path to open or a query to
execute. File IDs select entries in the snapshot.

## Run locally

Set up [AEL](../../README.md) and [Prism](../../prism/README.md) first.
Use the same environment as `prism/check-contracts`. Run the following
from the ontology root with uv, jq and mcpfs-fusefs on PATH. The example
expects sibling checkouts of sunbeam-charms and cinder-volume.

```sh
experiments/mcp/check ..
m="$HOME/.codex/sunbeam-prism/sunbeam"
mkdir -p "$m"
mcpfs-fusefs mount stdio:// "$m" -- "$PWD/experiments/mcp/serve" --cinder-workspace "$PWD/.."
```

Leave that terminal open. MCPFS probes `server/discover` before using
`initialize` with this SDK. In another terminal, try the same commands
a contributor would find in [AGENTS.md.example](AGENTS.md.example).

```sh
m="$HOME/.codex/sunbeam-prism/sunbeam"
"$m/tools/search" --query cinder.conf.j2
"$m/tools/context" --identifier cinder-volume/cinder_volume/templates/cinder.conf.j2
dd if="$m/resources/sunbeam/concepts/maintenance.md" status=none
```

The template lookup should identify the charm source, the cache limit
invariant and the assumption about explicit settings. The maintenance
page should show the operator requirement and the entry workflow.
Use `dd` for resources because a first read with `cat` can see a zero
length before MCPFS fetches the content.

Unmount with `fusermount3 -u "$m"`. After changing the ontology, refresh
Prism sources and restart the mount. For the graph and contracts alone,
omit `--cinder-workspace` and its argument, and run `experiments/mcp/check`
without a workspace.

## Coverage

The optional file index uses the [Cinder experiment](../cinder/README.md).
Startup checks its AEL bindings on temporary copies of the charm source,
snap configuration and template. The Prism handoff identifies the shared
interface and rule. Source locations refer to the checkouts at startup.
These examples establish where to investigate. They provide no evidence
that the current implementation satisfies a contract.

The [contributor trial](trial.md) records how agents used this mount from a single repository.

The [follow-up comparison](comparison.md) tests local guidance, a static AEL contract and MCPFS on a cache fix and a backend readiness review.
