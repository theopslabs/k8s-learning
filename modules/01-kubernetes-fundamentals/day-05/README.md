# Day 05: Fundamental operations and Week 1 assessment

**Module:** Kubernetes fundamentals  
**Estimated time:** 3-4 hours, including assessment  
**Environment:** kind v0.30.0, Kubernetes v1.34.0, Docker, compatible kubectl

## Learning objectives

By the end of this day, you can:

1. Establish a workload baseline using Deployment, Pod, Service, EndpointSlice,
   log, and HTTP evidence.
2. Recognize a stalled rollout and distinguish a readiness failure from a
   container crash or an image-pull failure.
3. Inspect rollout history, perform a scoped lab rollback, and verify both the
   workload and Service path after recovery.
4. Explain the difference between an emergency imperative rollback and the
   desired configuration maintained by deployment automation.
5. Demonstrate the Week 1 fundamentals in a scored assessment.

## Prerequisites

Understand [cluster control loops](../day-01/README.md),
[declarative objects](../day-02/README.md), [Pod readiness](../day-03/README.md),
and [Service selectors](../day-04/README.md). Install the
[required tools](../../../docs/prerequisites.md) and review the
[lab safety guide](../../../docs/lab-environment.md). The lab creates its own
cluster and does not require earlier lab clusters.

## Learning sequence

1. Read [concepts](concepts.md), including the incident scenario.
2. Complete the [hands-on lab](hands-on-lab.md).
3. Attempt the [daily challenge](challenge.md).
4. Answer the questions below and complete the
   [Week 1 assessment](../../../assessments/week-01/README.md).
5. Check the [suggested solutions](solutions/README.md) and assessment rubric.

## Knowledge assessment

1. What does `ProgressDeadlineExceeded` tell you, and why is it not a root
   cause by itself?
2. Why can a Deployment have available old replicas while its latest rollout
   is stalled?
3. Why must an imperative rollback be followed by a review of the configuration
   used by the deployment pipeline?

## Completion checklist

- [ ] Explain the incident evidence and the limits of rollout status.
- [ ] Create the isolated lab cluster, or document why it could not be run.
- [ ] Record baseline replicas, endpoints, and an in-cluster HTTP response.
- [ ] Diagnose the controlled readiness failure before making a change.
- [ ] Roll back the isolated Deployment and verify workload and Service recovery.
- [ ] Complete the declarative rollout challenge.
- [ ] Complete the Week 1 assessment and compare it with the suggested answers.
- [ ] Inspect cleanup targets and clean up the isolated lab when finished.

## References

- [Deployments and rollbacks](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [kubectl rollout status](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_rollout/kubectl_rollout_status/)
- [kubectl rollout undo](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_rollout/kubectl_rollout_undo/)
- [Pod troubleshooting](https://kubernetes.io/docs/tasks/debug/debug-application/debug-pods/)
- [Readiness probes](https://kubernetes.io/docs/concepts/workloads/pods/probes/)
