# Day 01: Cluster architecture and reconciliation

**Module:** Kubernetes fundamentals  
**Estimated time:** 2-3 hours  
**Environment:** kind v0.30.0, Kubernetes v1.34.0, Docker, compatible kubectl

## Learning objectives

By the end of this day, you can:

1. Trace a declared Deployment from the API server through controllers,
   scheduling, kubelet, and the container runtime.
2. Distinguish desired state, observed state, and reconciliation.
3. Inspect control-plane and node components without relying on a particular
   managed Kubernetes provider.
4. Diagnose a simple workload incident using status and events, and verify
   controller recovery after a controlled Pod deletion.

## Prerequisites

Understand containers, basic shell commands, YAML, and networking. Install the
tools in the [prerequisites](../../../docs/prerequisites.md) and follow the
[lab safety guide](../../../docs/lab-environment.md). No pre-existing cluster
is needed. The lab assumes commands are run from this directory.

## Learning sequence

1. Read [concepts](concepts.md), including the architecture and scenario.
2. Complete the [hands-on lab](hands-on-lab.md), including troubleshooting.
3. Attempt the [daily challenge](challenge.md).
4. Answer the assessment below, then check the
   [suggested solutions](solutions/README.md).

## Knowledge assessment

1. Which component chooses a node for an unscheduled Pod, and which component
   starts the container on that node?
2. Does the API server itself create replacement Pods for a Deployment?
   Describe the relevant ownership and reconciliation chain.
3. A Deployment exists but its Pod is Pending. What evidence would you inspect
   before concluding that the scheduler is broken?
4. Why does one Ready replica in a two-node kind cluster not prove
   production high availability?
5. If the Pod is Running, what can and cannot you conclude about application
   availability?

## Completion checklist

- [ ] Explain the control-plane and node responsibilities and trace the
  Deployment-to-container path.
- [ ] Create the isolated lab cluster, or explicitly document why you could
  not run it.
- [ ] Apply the namespace and Deployment; verify rollout, ownership, and
  node placement.
- [ ] Inspect a simulated scheduling failure and describe a safe correction.
- [ ] Complete the controlled reconciliation challenge.
- [ ] Answer the assessment and compare your reasoning with the solutions.
- [ ] Clean up the lab resources when finished, after checking the target.

## References

- [Kubernetes cluster architecture](https://kubernetes.io/docs/concepts/architecture/)
- [Controllers](https://kubernetes.io/docs/concepts/architecture/controller/)
- [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Debugging Pods](https://kubernetes.io/docs/tasks/debug/debug-application/debug-pods/)
- [kind quick start](https://kind.sigs.k8s.io/docs/user/quick-start/)
