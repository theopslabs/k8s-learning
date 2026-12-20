# Daily challenge: observe reconciliation

## Scenario

A single replica was accidentally removed from a nonproduction cluster. Show
how the control plane restores the declared replica count, and identify what
this does not prove about application availability.

## Task

Complete the workload setup in the [lab](hands-on-lab.md) first. Record the
Pod name and its owner. In the isolated `course-day-01` namespace only, delete
that specific Pod, then watch the Deployment recover. Pod deletion interrupts
that replica; because this lab has one replica, expect a temporary outage for
any workload it might represent. Never perform this exercise on a production
workload or a cluster shared with other users.

```bash
kubectl --context kind-k8s-course -n course-day-01 get pods -l app=architecture-demo -o wide
```

Choose the single Pod shown and replace `<pod-name>` below with its exact
name after checking the target:

```bash
kubectl --context kind-k8s-course -n course-day-01 delete pod <pod-name>
kubectl --context kind-k8s-course -n course-day-01 rollout status deployment/architecture-demo --timeout=120s
kubectl --context kind-k8s-course -n course-day-01 get pods -l app=architecture-demo -o wide
```

**Expected:** a new Pod with a different name eventually becomes Running and
Ready, and the Deployment returns to one available replica. A replacement can
start before the deleted Pod fully disappears; wait for termination if both
are visible.

## Deliverable

Record the old and new Pod names, the owner chain, node placement, and your
explanation of the control loops involved. Explain why this observation does
not demonstrate uninterrupted availability or successful application traffic.
Compare with the [suggested solution](solutions/README.md).
