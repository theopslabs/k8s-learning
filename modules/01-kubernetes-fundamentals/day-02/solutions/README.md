# Day 02 suggested solutions

## Challenge

The [three-replica overlay](three-replicas/kustomization.yaml) references the
same base and uses Kustomize's `replicas` transformer. From the Day 2 directory:

```bash
kubectl kustomize solutions/three-replicas
kubectl --context kind-k8s-course-day-02 diff -k solutions/three-replicas
```

The diff normally exits 1 because it found a change from two to three
replicas. Exit status greater than 1 indicates an error; stop and investigate.
After reviewing the diff, the following creates a third replica in the isolated
lab cluster and increases its resource use:

```bash
kubectl --context kind-k8s-course-day-02 apply -k solutions/three-replicas
kubectl --context kind-k8s-course-day-02 -n course-day-02 rollout status deployment/api-object-demo --timeout=120s
kubectl --context kind-k8s-course-day-02 -n course-day-02 get deployment,pods -o wide
kubectl --context kind-k8s-course-day-02 apply -k solutions/three-replicas
kubectl --context kind-k8s-course-day-02 diff -k solutions/three-replicas
```

Expect three available replicas and, absent other writers or relevant
admission changes, an unchanged reapply and a final diff exit status of 0.
The UID remains the same because the existing object was updated. Generation
changes for the spec update; controllers and their status updates are
asynchronous. The Deployment controller follows the live spec, not the
local overlay file.

## Assessment

1. API group, resource type, namespace when applicable, and name identify an
   object; `apiVersion` selects a representation, while UID identifies an
   individual object incarnation. `kind` identifies the representation's
   type; resource type is used in the API identity.
2. `spec.replicas` is the desired count, `status.availableReplicas` reports
   availability observed by the controller, and `status.observedGeneration`
   identifies the generation the controller has observed. They may temporarily
   diverge during reconciliation.
3. No. Controllers reconcile against live API state; an operator or external
   automation must apply a local or repository configuration.
4. `0` means no differences, `1` means differences, and a value greater than
   `1` means kubectl or the diff command failed.
5. A recreated object gets a new UID, even if its name is reused. Its status
   and other server-assigned metadata may differ. Resource version is an opaque
   concurrency and watch token, not wall-clock time.
