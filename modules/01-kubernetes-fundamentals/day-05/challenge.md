# Daily challenge: a reviewed forward rollout

## Scenario

The incident has been mitigated, and the team wants to exercise a safe
declarative rollout without reintroducing the failed readiness probe.

## Task

Complete the [lab](hands-on-lab.md) through rollback and base reapplication.
Create a new Kustomize overlay that references the
[reviewed base](lab/base/kustomization.yaml) and adds the annotation
`course.example.com/change: reviewed` to the Deployment's **Pod template**.
Keep its readiness path `/` and do not modify the Service selector.

1. Render the overlay locally and check the annotation and readiness path.
2. Review and apply it only to the isolated Day 5 cluster. Changing the Pod
   template starts a rollout and replaces Pods, so it can affect availability.
3. Wait for rollout completion; verify two available replicas, ready Service
   endpoints, and a successful in-cluster HTTP request.
4. Inspect rollout history and explain why a template annotation triggers a
   rollout while merely changing the Deployment's own metadata does not.

Use a relative resource path appropriate to your overlay's directory. If you
need a working example, see the
[suggested overlay](solutions/reviewed/kustomization.yaml) and
[solutions](solutions/README.md).

## Deliverable

Record the rendered annotation, rollout result and revision, ready endpoints,
and HTTP output. Explain what would happen if automation reapplied the
previously broken configuration instead of the reviewed one.
