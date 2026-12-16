---
name: sunbeam-ontology
description: Audit, explain or extend the global Canonical OpenStack (Sunbeam) AEL/KCL ontology. Use for operator capability coverage, cross-repository responsibility boundaries and evidence gaps. Ordinary charm implementation and live cloud diagnosis belong to their own workflows.
---

# Sunbeam ontology

Start in the sunbeam-ontology checkout. Identify the requested outcome, base revision, AEL version and local changes. For review or planning, keep the spec and pins untouched. For authorized changes, use the installed AEL editing workflow within the requested scope. Consult `ael skill show understand` for navigation and `ael skill show edit` for audits. Do not copy their instructions into the ontology.

## Match the release

Use the ontology revision for the target Sunbeam release. For example, assess 2024.1 against its own ontology baseline and matching component revisions. Check the actual release manifest, branches, tags or pinned commits available. Record the resolved SHAs. Use main for development. If a release baseline is missing, report that gap and limit conclusions to available evidence. A later target can inform an explicit upgrade comparison without becoming a retroactive requirement.

## Separate what exists from what is wanted

For each journey, record the documented procedure, what the implementation and tests establish, the existing AEL promise, and the desired operator outcome. Identify which aspirations the product owner has stated and which designs are proposals. Preserve uncertainty when desired behavior is undecided. Current CLI affordances do not automatically become requirements. A model test cannot establish that the product delivers the modeled behavior.

When an operator wants less manual work, identify the human decision, routine coordination, evidence needed for safe continuation and exceptions requiring renewed authority. For maintenance, distinguish the request to enter, readiness for physical work, authorization to return and verified capacity. A current confirmation prompt alone does not determine future policy.

Classify the next action. An accepted contract ahead of the implementation calls for a delivery or evidence gap in the owning project. A missing or misleading promise calls for a spec proposal. A disputed outcome needs an owner decision first.

## Find the contract

Read README.md and sources.md for scope and pinned evidence. Use `ael --no-daemon check --strict`, `ael --no-daemon vet` and `ael --no-daemon map`. For an inventory, run the [coverage filter](scripts/coverage.jq) from the repo root with jq.

```sh
ael --no-daemon inspect --all --json | jq -r -f .agents/skills/sunbeam-ontology/scripts/coverage.jq
```

The tables show direct graph links. Inspect the relevant IDs individually before drawing conclusions. A clean map can have zero declared gaps and still lack evidence.

- Start with operator outcomes in .ael/intent.k. Follow the capability's acceptance example, boundary, domains and scenarios. Count a flow through its native satisfies edge. Distinguish shared flows, illustrative scenarios, and capabilities intentionally assessed without a workflow.
- Read .ael/ext/{ontology,vocabulary,records}.k for current types. A constraint may be a term or a decision domain. A responsibility is a decision whose motivated_by links identify a domain and invariant, and whose governs link identifies the responsible component. Check the owner's preserved invariant and the workflow that relies on it.
- Trace native steps, uses, consumes, preserves, reads and writes. Keep shared defaults in typed KCL parameters. Before adding a custom relation, inspect the native graph for an equivalent path. Lifecycle rules preserve structured evidence used by tests/test_changes.py. Preserve those facts when evaluating alternatives to transition condition text.
- Follow .ael/verification.k to the actual test assertion. Separate synthetic records, bound tests, unbound tests, documented support and deployed observations. A resolved anchor only identifies a symbol.

## Audit from the product inward

Record which revision of each source you used. If a sibling checkout is on an experiment, use the requested release or a named baseline via Git without switching the user's branch. Label local tracking refs. A mismatch between versions is a question to resolve.

Inventory operator journeys from canonical-openstack-docs and compare with snap-openstack/sunbeam-python/sunbeam (provider commands, feature registration, workflow steps and tests). Check sunbeam-charms for the receiving component's contract and evidence. Include supported provider variants, prerequisites, failure, interruption, retry, cancellation, partial success and teardown where relevant. Identify missing outcomes even when no existing requirement names them. A hidden CLI path alone cannot establish support.

Keep operator-visible guarantees, shared vocabulary, decision authority and cross-component handoffs global. Put sequencing and configuration translation in snap-openstack. Put relation details, local invariants and reported status in the owning charm or payload. Use a typed extension only where native AEL loses a necessary distinction. Compare compiled graph edges before and after a change.

For example, after a refresh is interrupted, ask whether the same accepted target can resume, what evidence identifies confirmed progress, and who can authorize a restart. Separate a component-specific reset procedure from the global promise. Do not generalize MySQL behavior to every service.

## Report for review

For each material gap, give an entity ID or missing outcome, source revision and path, declared promise, observed evidence and limits, consequence, proposed owner and a falsifiable acceptance case. Distinguish a missing model from a product defect. Flag unsupported promises and disagreements for maintainer review. Prioritize by operator consequence and reuse across workflows. Avoid a completeness percentage based on entity count.

When editing is authorized, check existing tests and extend the closest behavioral case. Run the repository's documented test command, strict AEL checks and targeted inspection. Report separately what ran against fixtures, components and a real deployment. For review-only requests stop at the recommendations.
