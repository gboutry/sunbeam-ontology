import ext

ext.Domain("availability") {
    title = "Availability boundary"
    statement = "Decide whether a proposed disruption fits the remaining service capacity, including concurrent changes."
    outside_scope = "Service providers implement quorum and replication."
}

ext.Domain("capabilities") {
    title = "Capabilities boundary"
    statement = "Decide whether the requested integration is delivered from evidence about the deployment."
    outside_scope = "OpenStack services define API behaviour and resource lifecycles."
}

ext.Domain("configuration") {
    title = "Configuration boundary"
    statement = "Distinguish requested, accepted and applied settings and preserve intent across interfaces."
    outside_scope = "Upstream services interpret the settings they receive."
}

ext.Domain("context") {
    title = "Context boundary"
    statement = "Identify the cloud and region targeted by a request, including a retry."
    outside_scope = "The identity provider authenticates the connection."
}

ext.Domain("membership") {
    title = "Membership boundary"
    statement = "Identify the current member and roles associated with a machine in that cloud."
    outside_scope = "The infrastructure provider assigns machine identities."
}

ext.Domain("networking") {
    title = "Networking boundary"
    statement = "Map requested network roles to available networks and check the connectivity needed for deployment."
    outside_scope = "Neutron, the dataplane and the physical network implement forwarding and isolation."
}

ext.Domain("placement") {
    title = "Placement boundary"
    statement = "Select eligible targets and track exclusions requested by Sunbeam."
    outside_scope = "Nova and Kubernetes schedule individual workloads."
}

ext.Domain("storage") {
    title = "Storage boundary"
    statement = "Select and connect the requested backend and account for storage prerequisites before changes."
    outside_scope = "Cinder and the backend govern volume operations, replication and durability."
}

ext.Domain("trust") {
    title = "Trust boundary"
    statement = "Determine which authority a deployment operation requires and limit its use to the intended scope."
    outside_scope = "External identity services authenticate principals and enforce their own policies."
}
