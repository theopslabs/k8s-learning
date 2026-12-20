# Day 02: API objects and declarative configuration

**Module:** Kubernetes fundamentals  
**Estimated time:** 2-3 hours  
**Environment:** kind v0.30.0, Kubernetes v1.34.0, Docker, compatible kubectl

## Learning objectives

By the end of this day, you can:

1. Explain object identity, desired state, observed status, and object lifecycle.
2. Render a Kustomize base and overlay, preview a change, and apply it.
3. Distinguish Kubernetes controller reconciliation from reapplying a local
   manifest and diagnose an intentional configuration drift.
4. Inspect a Deployment's UID, generation, resource version, and status
   without assuming they represent the same thing.

## Prerequisites

Understand containers, YAML, shell commands, and the control loops explained
in [Day 1](../day-01/README.md). Install the
[required tools](../../../docs/prerequisites.md) and read the
[lab safety guide](../../../docs/lab-environment.md). The lab creates its own
isolated cluster; an existing cluster is not required.

## Learning sequence

1. Study [concepts](concepts.md) and the production scenario.
2. Complete the [hands-on lab](hands-on-lab.md), including troubleshooting.
3. Attempt the [daily challenge](challenge.md).
4. Answer the assessment below and check the
   [suggested solutions](solutions/README.md).

## Knowledge assessment

1. How do `apiVersion`, `kind`, name, namespace, and UID relate to object
   identification? Is API version part of the object's unique identity?
2. What is the difference between Deployment `spec.replicas`,
   `status.availableReplicas`, and `status.observedGeneration`?
3. Will a controller automatically read your local manifest and undo an
   imperative change to the live Deployment? Why or why not?
4. What do `kubectl diff` exit statuses 0, 1, and greater than 1 mean?
5. What can change when an object is deleted and recreated with the same name?
   Why is `resourceVersion` not a timestamp?

## Completion checklist

- [ ] Explain object identity, desired and observed state, and lifecycle.
- [ ] Create the isolated lab cluster, or document why it could not be run.
- [ ] Render and apply the base; inspect object metadata, spec, and status.
- [ ] Preview and apply the two-replica overlay; verify the live result.
- [ ] Diagnose and correct the controlled drift, with a record of the evidence.
- [ ] Complete the overlay challenge and answer the knowledge assessment.
- [ ] Review the suggested solutions and clean up the isolated lab when done.

## References

- [Kubernetes objects](https://kubernetes.io/docs/concepts/overview/working-with-objects/)
- [Object names and IDs](https://kubernetes.io/docs/concepts/overview/working-with-objects/names/)
- [Declarative configuration](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/declarative-config/)
- [Kustomize](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/)
- [kubectl diff](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_diff/)
