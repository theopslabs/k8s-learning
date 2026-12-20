# Day 03: Pods, containers, and workload boundaries

**Module:** Kubernetes fundamentals  
**Estimated time:** 2-3 hours  
**Environment:** kind v0.30.0, Kubernetes v1.34.0, Docker, compatible kubectl

## Learning objectives

By the end of this day, you can:

1. Explain Pod scheduling, lifecycle, container restarts, and replacement.
2. Distinguish shared Pod networking and explicitly mounted volumes from
   container-specific filesystems and process isolation.
3. Use a regular init container to initialize data before application
   containers start, and explain how a companion container differs from a
   Kubernetes-native sidecar.
4. Diagnose a Running but unready Pod using container status and probe events.

## Prerequisites

Understand containers, Linux processes, HTTP, YAML, and basic Kubernetes
control loops. [Day 1](../day-01/README.md) and
[Day 2](../day-02/README.md) provide useful background, but no existing cluster
is needed. Install the [required tools](../../../docs/prerequisites.md) and
review the [lab safety guide](../../../docs/lab-environment.md).

## Learning sequence

1. Read [concepts](concepts.md), including the production scenario.
2. Complete the [hands-on lab](hands-on-lab.md) and troubleshooting exercise.
3. Attempt the [daily challenge](challenge.md).
4. Answer the assessment below, then check the
   [suggested solutions](solutions/README.md).

## Knowledge assessment

1. What do containers in the same Pod share by default, and do they
   automatically share every filesystem path?
2. What must happen before regular application containers start when a Pod
   has regular init containers?
3. How does a container restart differ from replacing a Pod? What happens to
   an `emptyDir` volume in each case?
4. A Pod is Running but not Ready. Does a failed readiness probe itself restart
   the container? What evidence would you inspect?
5. Why is a standalone Pod a poor default choice for a production service, and
   why should tightly coupled containers be placed together only deliberately?

## Completion checklist

- [ ] Explain Pod scheduling, sharing boundaries, and container lifecycle.
- [ ] Create the isolated lab cluster, or document why it could not be run.
- [ ] Verify init completion, Pod readiness, shared networking, and volumes.
- [ ] Diagnose the intentionally broken readiness probe with evidence.
- [ ] Create and verify a separately named repaired Pod for the challenge.
- [ ] Answer the assessment and compare it with the suggested solutions.
- [ ] Review the cleanup targets and clean up the isolated lab when finished.

## References

- [Pods](https://kubernetes.io/docs/concepts/workloads/pods/)
- [Pod lifecycle](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/)
- [Init containers](https://kubernetes.io/docs/concepts/workloads/pods/init-containers/)
- [Container probes](https://kubernetes.io/docs/concepts/workloads/pods/probes/)
- [Volumes](https://kubernetes.io/docs/concepts/storage/volumes/)
