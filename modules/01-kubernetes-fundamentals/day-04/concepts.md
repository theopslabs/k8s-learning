# Concepts: scope, selection, and ownership

## Namespaces and scope

Namespaces scope namespaced objects such as Deployments, Services, Pods, and
EndpointSlices. Objects of the same kind can use the same name in different
namespaces. A Namespace itself, Nodes, and PersistentVolumes are examples of
cluster-scoped resources. A Service's Pod selector selects Pods in the
Service's namespace, not identically labeled Pods across the entire cluster.

Namespaces are a useful organizational and policy scope, not a complete
security boundary by themselves. RBAC, network policy enforcement, admission
controls, workload security, and other controls must be designed separately.
Namespaced dependents may reference an owner in their own namespace or a
cluster-scoped owner; cross-namespace namespaced owner references are invalid.

## Labels and selectors

Labels are non-unique key/value metadata. A selector identifies a set of
matching objects; multiple requirements are combined with logical AND.
For example, `app=catalog,tier=backend` matches a Pod with both values even
if it also has other labels. Service `spec.selector` uses equality matching.
The Deployment's selector identifies the Pods managed through its
ReplicaSets and must match its Pod template. An `apps/v1` Deployment selector
is immutable after creation.

Use selectors deliberately: a broad selector can send traffic to unintended
Pods, while a mismatch can leave a Service with no matching backends. Multiple
workload controllers with overlapping selectors can conflict; avoid designing
overlapping selectors in the same namespace.

## Ownership is not selection

```mermaid
flowchart LR
    D[Deployment] -->|owns| R[ReplicaSet]
    R -->|owns| P[Pods]
    S[Service] -->|selector matches| P
    C[EndpointSlice controller] -->|manages| E[EndpointSlices]
    E -->|owner reference| S
    E -->|addresses and target references| P
```

In this lab, a Deployment owns a ReplicaSet, which owns its Pods. The Service
does **not** own those Pods: it selects them by labels. For a Service with a
selector, the EndpointSlice controller creates and updates EndpointSlices.
Those slices normally have an owner reference to the Service and contain
addresses and conditions for selected Pods. Selection, target references,
and ownership are different relationships.

Owner references identify an owner by name and UID and support garbage
collection. Deletion behavior depends on propagation policy, owner references,
and finalizers; deletion can cascade or be delayed. Do not remove finalizers
or delete production owners without understanding their dependents and
operational impact.

## Production scenario: Service with no ready backends

A release's Pods are Running, but the Service has no ready endpoints. First
verify the namespace, Service selector, Pod labels and readiness, and all
EndpointSlices associated with the Service. A selector mismatch is one
possible cause; readiness, named target ports, scheduling, and controller
delays are other possibilities. Confirm intended routing before changing a
selector: selecting the wrong Pods can direct traffic to an unintended version.
The lab creates a separate broken Service so the healthy Service is untouched.

## References

- [Namespaces](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/)
- [Labels and selectors](https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/)
- [Owners and dependents](https://kubernetes.io/docs/concepts/overview/working-with-objects/owners-dependents/)
- [Garbage collection](https://kubernetes.io/docs/concepts/architecture/garbage-collection/)
- [EndpointSlices](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/)
