# How the Sunbeam vocabulary relates to the documentation

Use the [source map](prism/cloud/data/topology-sources.ttl) to trace selected concepts to a specific revision of the documentation or provider code. The examples describe possible deployments. The AEL guarantees are proposals for review. A passing model check establishes agreement between declarations.

## Reading the four documentation sections

| Section | Question | Example and consequence |
| --- | --- | --- |
| Explanation | What does this term mean? | [Architecture](../canonical-openstack-docs/docs/explanation/architecture.rst) describes the storage role as a Ceph responsibility. It cannot establish where a Cinder unit runs. |
| Reference | What inputs and constraints are documented? | [Configuration prompts](../canonical-openstack-docs/docs/reference/interactive-configuration-prompts.rst) associate external traffic with the network role. Interface names belong to individual deployments. |
| How-to | Which decision does the operator face? | [Maintenance](../canonical-openstack-docs/docs/how-to/operations/maintenance-mode.rst) distinguishes a dry run from changing the node. A successful preview provides no evidence that the change occurred. |
| Tutorial | Which example should the model admit? | [Getting started](../canonical-openstack-docs/docs/tutorial/get-started-with-openstack.rst) places control, compute, network and storage on one node. The topology test accepts that combination. |

## Terminology and scope

- **Cloud, deployment and connection.** The [multi-region guide](../canonical-openstack-docs/docs/how-to/misc/multiregion-deployments.rst) describes separate deployments sharing services. The example uses a standard primary deployment. A dedicated region controller is another option. A connection is the operator's way to select a target.
- **Region and availability zone.** [Design considerations](../canonical-openstack-docs/docs/explanation/design-considerations.rst) describes regional resources and user-visible zones. A zone can reflect physical separation. Establish shared rack and power exposure independently before counting redundancy.
- **Traffic direction.** [Network traffic isolation](../canonical-openstack-docs/docs/explanation/network-traffic-isolation-with-maas.rst) uses east–west for hypervisor traffic. RegionOne and RegionTwo are example names with no routing meaning.
- **Node role and architectural responsibility.** The [provider role enumeration](../snap-openstack/sunbeam-python/sunbeam/core/common.py) identifies five selectable roles. Juju controller and Sunbeam also appear as responsibilities in the architecture guide. A dedicated region controller serves shared OpenStack services. A Juju controller manages models.
- **Membership and status.** [Maintenance mode](../canonical-openstack-docs/docs/explanation/maintenance-mode.rst) describes Active, Maintenance and Decommissioned. The AEL visit tracks work in progress. A role listing cannot establish that maintenance completed. Decommissioning a member differs from retiring an entire deployment.

## Which Juju model?

The [local](../snap-openstack/sunbeam-python/sunbeam/provider/local/deployment.py) and [MAAS](../snap-openstack/sunbeam-python/sunbeam/provider/maas/deployment.py) providers both name the machine model `openstack-machines`. The [backup guide](../canonical-openstack-docs/docs/how-to/operations/backup-and-restore.rst) uses that model for MicroCeph. The [inspection guide](../canonical-openstack-docs/docs/how-to/troubleshooting/inspecting-the-cluster.rst) places machine applications in `admin/controller`. Documentation maintainers should clarify which versions and deployment modes the latter covers. The example follows the provider code.

The [external controller guide](../canonical-openstack-docs/docs/how-to/misc/using-an-existing-juju-controller.rst) allows several deployments to use one controller. The example gives every model a distinct identity even when display names coincide. A real adapter must establish model and machine identity from current provider evidence.

## Coverage limits

This map covers topology, node responsibilities and selected lifecycle decisions. The [manifest explanation](../canonical-openstack-docs/docs/explanation/deployment-manifest.rst) and [reference](../canonical-openstack-docs/docs/reference/manifest-file-reference.rst) describe inputs to configuration. The shared ontology tracks accepted intent and effective state. Individual configuration keys, installation commands and optional feature settings remain in their owning documentation.
