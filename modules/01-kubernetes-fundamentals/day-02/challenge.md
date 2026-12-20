# Daily challenge: own the desired state

## Scenario

The application team now needs three replicas. The base must remain unchanged
because another environment uses its one-replica setting. Produce a separate
overlay and demonstrate a safe preview and verification.

## Task

Complete the [lab](hands-on-lab.md) through the drift exercise. Create a
Kustomization in a new directory of your choice that references the
[base](lab/base/kustomization.yaml) and sets the replica count of
`api-object-demo` to 3. Use a relative resource path appropriate to your
directory. Do not edit the base Deployment.

1. Render the overlay locally with `kubectl kustomize <overlay-directory>`.
2. Preview it with `kubectl --context kind-k8s-course-day-02 diff -k <overlay-directory>`.
   An exit status of 1 means differences were found; greater than 1 is an error.
3. After inspecting the preview, apply the overlay to the isolated cluster.
   Increasing the count consumes resources; do not apply it to a shared or
   production cluster.
4. Wait for rollout and verify desired and available replica counts are 3.
5. Reapply the same overlay, then run diff again. If there are no concurrent
   writers or relevant admission changes, the reapply should report unchanged
   and diff should return 0.

Replace `<overlay-directory>` with the directory you created; do not type the
angle brackets. For a concrete implementation, compare with the
[suggested overlay](solutions/three-replicas/kustomization.yaml) and
[solutions](solutions/README.md).

## Deliverable

Record the rendered replica count, preview, Deployment UID and generation
before and after the change, final desired and available counts, and the
second diff's result. Explain why applying a file is not the same as
Kubernetes continuously watching that file.
