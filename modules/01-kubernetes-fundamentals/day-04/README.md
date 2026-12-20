# Day 04: Namespaces, labels, selectors, and ownership

**Module:** Kubernetes fundamentals  
**Estimated time:** 2-3 hours  
**Environment:** kind v0.30.0, Kubernetes v1.34.0, Docker, compatible kubectl

## Learning objectives

By the end of this day, you can:

1. Distinguish namespace-scoped resources from cluster-scoped resources and
   explain why namespaces alone are not a complete security boundary.
2. Use labels and selectors to determine which Pods a Service selects.
3. Trace Deployment, ReplicaSet, Pod, Service, and EndpointSlice relationships
   without confusing selection with ownership.
4. Diagnose a selector mismatch and verify a deliberate correction.

## Prerequisites

Understand Deployments, Pods, HTTP, DNS, YAML, and basic Kubernetes API
operations. [Day 2](../day-02/README.md) and
[Day 3](../day-03/README.md) provide useful background. Install the
[required tools](../../../docs/prerequisites.md) and read the
[lab safety guide](../../../docs/lab-environment.md). No existing cluster is
required.

## Learning sequence

1. Read [concepts](concepts.md) and the production incident scenario.
2. Complete the [hands-on lab](hands-on-lab.md), including troubleshooting.
3. Attempt the [daily challenge](challenge.md).
4. Answer the assessment below, then check the
   [suggested solutions](solutions/README.md).

## Knowledge assessment

1. Which of Namespace, Node, Deployment, Service, and Pod are namespaced?
   Why is a namespace not sufficient by itself for security isolation?
2. Given `app=catalog,tier=backend`, must a matching Pod have both labels?
   Can it have additional labels?
3. Does a Service own the Pods selected by its selector? Explain the
   Deployment-to-Pod ownership chain.
4. A Service exists but has no ready endpoints. What evidence would you gather
   before changing labels or restarting Pods?
5. What can happen to dependents when an owner is deleted? Why should you
   inspect cascading deletion and finalizers before deleting production objects?

## Completion checklist

- [ ] Explain namespace scope, selector matching, and owner references.
- [ ] Create the isolated lab cluster, or document why it could not be run.
- [ ] Verify the healthy Service's selected Pods, EndpointSlices, and HTTP path.
- [ ] Trace the workload and EndpointSlice owner references.
- [ ] Diagnose the intentionally mismatched Service selector.
- [ ] Repair the lab Service in the challenge and verify its endpoints.
- [ ] Complete the assessment and review the isolated cleanup targets.

## References

- [Namespaces](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/)
- [Labels and selectors](https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/)
- [Owners and dependents](https://kubernetes.io/docs/concepts/overview/working-with-objects/owners-dependents/)
- [Services](https://kubernetes.io/docs/concepts/services-networking/service/)
- [EndpointSlices](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/)
