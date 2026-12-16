def entries($subtype):
  [.matches[] | select(.entity.subtype == $subtype)]
  | if length == 0 then error("No \($subtype) entities. Check the checkout and AEL schema.")
    else sort_by(.entity.key.id)[] end;

def names:
  if length == 0 then "—" else sort | join(", ") end;

def incoming($kind; $relation):
  [.incoming[] | select(.rel == $relation and .src.kind == $kind) | .src.id]
  | unique | names;

"| Capability | Scenarios | Direct flows |",
"| --- | --- | --- |",
(entries("core_capability")
 | [.entity.extra.scenarios[]?.id] as $cases
 | "| `\(.entity.key.id)` | \($cases | names) | \(incoming("flow"; "satisfies")) |"),
"",
"| Domain | Motivated decisions | Requirements |",
"| --- | --- | --- |",
(entries("domain")
 | "| `\(.entity.key.id)` | \(incoming("decision"; "motivated_by")) | \(incoming("requirement"; "domains")) |"),
""
