# Concepts: API objects and declarative configuration

## Object identity and lifecycle

A Kubernetes object is accessed through an API resource. Its identity is the
combination of API group, resource type, namespace when applicable, and name.
An API version is a representation of that resource, not part of its unique
identity. A cluster-scoped object such as a Namespace has no namespace.
Kubernetes assigns a UID to each object incarnation: deleting and recreating
an object with the same name yields a different UID.

Manifests commonly contain `apiVersion`, `kind`, and `metadata`, along with
resource-specific fields. Many resources, including Deployments, use `spec`
for desired state and `status` for observed state. Not every resource follows
that exact shape: for example, ConfigMaps store configuration in `data`.
Avoid copying generated `status`, UID, or resource version from a live object
into a reusable desired-state manifest.

For a Deployment, `.metadata.generation` tracks revisions of desired
configuration, while `.status.observedGeneration` indicates the generation
observed by the Deployment controller. Matching values do not alone prove that
the desired number of replicas is available. `metadata.resourceVersion` is an
opaque server-provided concurrency and watch token; it is not a timestamp,
and clients should not infer timing or arithmetic from it.

```mermaid
flowchart LR
    M[Base manifest] --> K[Kustomize overlay]
    K --> R[Rendered desired configuration]
    R -->|diff previews / apply writes| A[Kubernetes API server]
    A --> L[Live Deployment spec]
    L --> C[Deployment controller]
    C --> P[ReplicaSets and Pods]
    P --> S[Observed Deployment status]
    S --> A
```

Kustomize renders configuration locally; `kubectl apply` then writes it to the
API. The Kubernetes controller responds to the **live** Deployment spec. It
does not monitor the local files: a person or separate automation must reapply
the intended configuration for file-to-cluster reconciliation.

## Apply, diff, and multiple writers

This lab uses client-side `kubectl apply`, which records last-applied
configuration and calculates an update using that record, the supplied
configuration, and live state. `kubectl diff` previews the would-be update
using server-side dry-run; it can require `PATCH`, `CREATE`, and `UPDATE`
authorization. A diff does not persist the previewed change. Its exit status
is 0 for no differences, 1 for differences, and greater than 1 for an error.

Reapplying the same configuration is intended to converge managed fields,
but it does not mean every live field is overwritten or that all external
changes are removed. Defaults, admission, other writers, and fields omitted
from the manifest matter. Server-side apply has different field-management and
conflict behavior; it is covered later in the course. Do not mix management
approaches for the same fields without understanding ownership and conflicts.

## Production scenario: an emergency scale change

An operator temporarily scales a Deployment to one replica during an
incident, while the checked-in overlay specifies two. The Deployment
controller follows the live value of one; it does not compare the cluster to
the repository. Previewing and reapplying the overlay can restore two, but
first confirm whether the emergency change remains intentional, who owns the
field, and whether an autoscaler or another automation is also writing it.
Do not blindly overwrite an active incident mitigation.

## References

- [Kubernetes objects](https://kubernetes.io/docs/concepts/overview/working-with-objects/)
- [Names and UIDs](https://kubernetes.io/docs/concepts/overview/working-with-objects/names/)
- [API concepts and resource versions](https://kubernetes.io/docs/reference/using-api/api-concepts/)
- [Declarative configuration](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/declarative-config/)
- [Server-side apply](https://kubernetes.io/docs/reference/using-api/server-side-apply/)
