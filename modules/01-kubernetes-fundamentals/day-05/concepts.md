# Concepts: evidence-led workload operations

## From symptoms to evidence

Start by confirming context, namespace, and the affected resource. Establish
what changed and compare the Deployment's desired replicas, available
replicas, latest revision, Pod conditions, and Service endpoints. Inspect
`describe` output and events for scheduling, image, and probe failures; use
container logs as additional evidence, not as the only source of truth.
Events are transient and may be aggregated.

```mermaid
flowchart TD
    A[Confirm context, namespace and impact] --> B[Inspect Deployment rollout and history]
    B --> C[Compare ReplicaSets, Pods and readiness]
    C --> D[Inspect probe events and container logs]
    D --> E[Inspect Service, EndpointSlices and request path]
    E --> F{Cause and safe target confirmed?}
    F -->|No| C
    F -->|Yes| G[Review rollback or corrected rollout]
    G --> H[Verify replicas, endpoints and requests]
    H --> I[Align the deployment source of truth]
```

In the lab, the bad revision requests a nonexistent readiness path. Its
container can be Running while the Pod remains unready; a readiness failure
does not itself restart it. The Deployment reports stalled progress after its
deadline, but `ProgressDeadlineExceeded` is a symptom: inspect the Pod and
its events to determine the actual cause.

## Rolling updates and rollback limits

The lab uses two desired replicas, `maxUnavailable: 0`, and `maxSurge: 1`.
When the new Pod remains unready and the old Pods stay healthy, the controller
can retain the two available old replicas while the rollout stalls. This is
not a guarantee of zero downtime: node failure, capacity, readiness quality,
other writers, and real application behavior can still affect availability.
The short progress deadline is for the exercise, not a universal production
recommendation.

`kubectl rollout history` helps identify retained revisions; inspect the
target before undoing a change. `kubectl rollout undo` changes the live
Deployment's Pod template and creates a new rollout. It does not roll back
external data, database migrations, other resources, or a Git repository.
Production rollback requires considering those dependencies and impact.

## Reconcile live state with the source of truth

A deployment pipeline or GitOps controller may reapply its configured desired
state after an emergency `rollout undo`. If that source still contains the bad
template, the failure can return. Coordinate with the owners of the deployment
pipeline and correct or revert its source through the normal review process.
The lab explicitly reapplies the reviewed base after its isolated rollback;
it does not configure a GitOps controller.

## Production scenario

An application rollout stops progressing after an endpoint change. Old Pods
are still serving requests, but the new Pod is unready. Avoid deleting Pods
or changing the Service selector reflexively. Compare the probe path with the
server, review current traffic and revision history, choose an authorized
rollback or forward fix, and verify end-to-end recovery. Record observations,
impact, and follow-up work without exposing credentials or customer data.

## References

- [Deployment progress and rollback](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [kubectl rollout status](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_rollout/kubectl_rollout_status/)
- [kubectl rollout undo](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_rollout/kubectl_rollout_undo/)
- [Debugging Pods](https://kubernetes.io/docs/tasks/debug/debug-application/debug-pods/)
- [Probes](https://kubernetes.io/docs/concepts/workloads/pods/probes/)
