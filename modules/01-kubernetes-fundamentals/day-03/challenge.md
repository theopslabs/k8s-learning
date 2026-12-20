# Daily challenge: repair a readiness failure

## Scenario

A service owner reports that a Pod is Running but does not receive normal
Service traffic. The troubleshooting lab showed that its HTTP server works
while the configured readiness path fails.

## Task

After completing the [lab](hands-on-lab.md) through the troubleshooting
exercise, create a new Kustomize overlay that:

1. Uses the [broken overlay](lab/overlays/broken/kustomization.yaml) as its
   resource and changes the web container's readiness path to `/ready.txt`.
2. Adds the name prefix `fixed-`, producing a separate Pod called
   `fixed-broken-shared-pod` in `course-day-03`.
3. Renders locally with `kubectl kustomize`, then applies only to the isolated
   Day 3 cluster and waits for the new Pod to become Ready.
4. Confirms the healthy request from its inspector container and compares
   readiness with the original broken Pod.

The new Pod consumes additional local resources. Do not apply it to a shared
or production cluster. Do not attempt to mutate the existing Pod's probe.
Use relative paths appropriate to your overlay's directory.

If you need a working example, see the
[suggested overlay](solutions/fixed/kustomization.yaml) and
[solutions](solutions/README.md).

## Deliverable

Record the rendered Pod name and readiness path, the original and repaired
readiness states, the successful HTTP response, and an explanation of how you
would make this change through a production workload controller.
