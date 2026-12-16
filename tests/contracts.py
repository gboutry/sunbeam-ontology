"""Query declared workflow interactions in the compiled Sunbeam model."""

import argparse
import json
import subprocess
from pathlib import Path


def load_model(root=Path(__file__).resolve().parents[1]):
    output = subprocess.check_output(
        ["ael", "--no-daemon", "inspect", "--all", "--json"],
        cwd=root,
    )
    return {
        key(item["entity"]["key"]): item
        for item in json.loads(output)["matches"]
    }


def key(ref):
    return f"{ref['kind']}.{ref['id']}"


def effects(model, flow):
    """Follow nested steps and calls, counting shared state only once."""
    todo = [f"flow.{flow}"]
    seen = set()
    reads, writes, obligations = set(), set(), set()
    while todo:
        current = todo.pop()
        if current in seen:
            continue
        seen.add(current)
        for edge in model[current].get("outgoing", []):
            target = key(edge["dst"])
            match edge["rel"]:
                case "steps" | "calls":
                    todo.append(target)
                case "reads":
                    reads.add(target)
                case "writes":
                    writes.add(target)
                case "preserves" if current.startswith("operation."):
                    obligations.add(target)
    return reads, writes, obligations


def shared_state(model, first, second):
    left, left_writes, _ = effects(model, first)
    right, right_writes, _ = effects(model, second)
    # Independent requests have separate progress even in the same cloud.
    common = (left_writes & (right | right_writes)) | (right_writes & left)
    return common - {"state.orchestration::request"}


if __name__ == "__main__":
    graph = load_model()
    flows = sorted(k.removeprefix("flow.") for k in graph if k.startswith("flow."))
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("first", choices=flows)
    parser.add_argument("second", choices=flows)
    args = parser.parse_args()
    for state in sorted(shared_state(graph, args.first, args.second)):
        print(state, "—", graph[state]["entity"]["title"])
