def key: .kind + "." + .id;
INDEX(.matches[]; .entity.key | key) as $entities |
$graph.data.bindings as $edges |
def linked($s; $p; $o):
  any($edges[]; .subject == $s and .relation == $p and .object == $o);
def targets($rel; $kind):
  .outgoing[]? | select(.rel == $rel) | $entities[.dst | key]
  | select(.entity.subtype == $kind);
def require_edge($s; $p; $o):
  if linked($s; $p; $o) then empty else error("Missing link: \($s) \($p) \($o)") end;

# Product links are outside the payload graph, even in a combined AEL checkout.
({payload:"Payload", configured_workload:"Workload", configuration:"Interface"} +
  (if $view == "product" then {orchestrator:"Orchestrator", capability:"ServiceIntegration", core_capability:"CoreCapability", service:"Service", operator:"Operator"}
   else {} end)) as $classes |
# Only compare consumers present in this view. The isolated payload omits orchestration.
INDEX($entities[] | select(.entity.extra.iri); .entity.extra.iri) as $by_iri |
($edges[] | select(.relation == "premise") |
  $by_iri[.subject] as $interface |
  if $interface.entity.subtype != "provider_interface" or
     ($interface.entity.extra.premise | key) != .object then
    error("Mismatched provider premise: " + .subject)
  elif ($entities[.object].entity.key.kind != "assumption") or
       (any($entities[.object].incoming[]; .rel == "assumes") | not) then
    error("No guarantee relies on " + .object)
  else empty end),
($edges[] | select(.relation == "consumes" or
  (.relation == "exposes" and linked(.subject; "type"; "https://example.org/sunbeam#ExternalSystem"))) |
  . as $edge | $by_iri[.subject] as $component |
  (if .relation == "exposes" then "implements" else "consumes" end) as $rel |
  if any($component.outgoing[]?; .rel == $rel and $entities[.dst | key].entity.extra.iri == $edge.object)
  then empty else error("Unmatched provider link: \($edge.subject) \($rel) \($edge.object)") end),
($by_iri[] | .entity.extra.iri as $iri |
  select($view == "product" or any($edges[]; .subject == $iri and .relation == "type")) |
  (if .entity.subtype == "external_system" then
     require_edge($iri; "type"; "https://example.org/sunbeam#ExternalSystem"),
     (targets("implements"; "provider_interface") | require_edge($iri; "exposes"; .entity.extra.iri))
   else empty end),
  (targets("consumes"; "provider_interface") | require_edge($iri; "consumes"; .entity.extra.iri))),
# Prism identifies one accountable component. Its AEL contract owns the rule.
($edges[] | select(.relation == "guarantee") | . as $rule |
  if any($entities[]; .entity.key.kind == "component" and
      linked(.entity.extra.iri; "decides"; $rule.subject) and
      any(.outgoing[]; .rel == "preserves" and (.dst | key) == $rule.object))
  then empty
  else error("Decision owner does not preserve \($rule.object) for \($rule.subject)") end),
# Every decision in a mapped scenario contributes an obligation to the flow.
($edges[] | select(.relation == "workflow") | . as $scenario |
  $entities[$scenario.object] as $flow |
  if $flow.entity.key.kind != "flow" then error("Unknown workflow: " + $scenario.object)
  else
    $edges[] | select(.relation == "guarantee" and linked($scenario.subject; "involves"; .subject)) |
    .object as $rule |
    if any($flow.outgoing[]; .rel == "preserves" and (.dst | key) == $rule) then empty
    else error("Missing workflow guarantee: \($scenario.object) needs \($rule)") end
  end),
# A recorded result must concern the workload in the readiness rule's scope.
($edges[] | select(.relation == "criterion") | . as $record |
  $entities[$record.object] as $rule |
  if $rule.entity.subtype != "readiness" then
    error("Unknown readiness criterion: " + $record.object)
  elif any($rule | targets("scope"; "configured_workload");
           linked($record.subject; "observes"; .entity.extra.iri)) then
    empty
  else error("Observation outside readiness scope: " + $record.subject) end),
(.matches[] | select(.entity.extra.iri) | .entity as $e |
  $classes[$e.subtype] as $class | select($class) |
  require_edge($e.extra.iri; "type"; "https://example.org/sunbeam#" + $class)),
(if $view == "product" then
  .matches[] | .entity.extra.iri as $iri |
  if .entity.subtype == "service" then
    (targets("satisfies"; "capability") | require_edge(.entity.extra.iri; "providedBy"; $iri)),
    (targets("uses"; "configured_workload") | require_edge($iri; "realisedBy"; .entity.extra.iri))
  elif .entity.subtype == "operator" then
    targets("consumes"; "configuration") | require_edge($iri; "configuresThrough"; .entity.extra.iri)
  else empty end
else empty end),
# The core catalogue and product intent must agree, even without worked examples.
(if $view == "product" then
  $edges[] | select(.relation == "type" and .object == "https://example.org/sunbeam#CoreCapability") |
  .subject as $iri |
  [$entities[] | select(.entity.subtype == "core_capability" and .entity.extra.iri == $iri)] as $matches |
  if ($matches | length) != 1 then error("Expected one core requirement for " + $iri)
  else
    ($matches[0].entity.key | key) as $requirement |
    (if any($entities["component.sunbeam"].outgoing[]; .rel == "satisfies" and (.dst | key) == $requirement)
     then empty else error("Unassigned core requirement: " + $requirement) end),
    ($edges[] | select(.relation == "workflow" and linked(.subject; "illustrates"; $iri)) |
     .object as $workflow |
     if any($entities[$workflow].outgoing[]; .rel == "satisfies" and (.dst | key) == $requirement)
     then empty else error("Missing intent: \($workflow) needs \($requirement)") end)
  end
else empty end),
([.matches[] | select(.entity.subtype == "configured_workload")] as $workers |
  if ($workers | length) == 0 then error("No linked workloads") else $workers[] end |
  .entity.extra.iri as $worker |
  [targets("parent"; "payload")] as $parents |
  if ($parents | length) != 1 then error("Missing payload owner for " + $worker) else . end |
  $parents[0].entity.extra.iri as $payload |
  [targets("implements"; "configuration")] as $configs |
  if ($configs | length) == 0 then error("Missing configuration for " + $worker) else $configs[] end |
  .entity.extra.iri as $config |
  require_edge($worker; "accepts"; $config),
  require_edge($payload; "packages"; $worker),
  require_edge($payload; "exposes"; $config),
  $payload,
  (.outgoing[] | select(.rel == "preserves")
   | $entities[.dst | key].entity | "\(.key | key) — \(.statement)"))
