# Day 05 suggested solutions

## Challenge

The [reviewed overlay](reviewed/kustomization.yaml) adds an annotation to the
Pod template while preserving the base readiness path. From the Day 5
directory, applying it starts a rollout in the isolated lab:

```bash
kubectl kustomize solutions/reviewed
kubectl --context kind-k8s-course-day-05 apply -k solutions/reviewed
kubectl --context kind-k8s-course-day-05 -n course-day-05 rollout status deployment/catalog --timeout=120s
kubectl --context kind-k8s-course-day-05 -n course-day-05 get deployment,pods -l app=catalog -o wide
kubectl --context kind-k8s-course-day-05 -n course-day-05 get endpointslices -l kubernetes.io/service-name=catalog -o yaml
kubectl --context kind-k8s-course-day-05 -n course-day-05 exec catalog-client -c client -- \
  wget -qO- http://catalog.course-day-05.svc.cluster.local/
kubectl --context kind-k8s-course-day-05 -n course-day-05 rollout history deployment/catalog
```

Expect two available replicas, ready endpoints, and `operations checkpoint`.
Changing `.spec.template` creates a new Deployment rollout; changing only
the Deployment object's own metadata does not. Reapplying the bad overlay can
restore the invalid probe and cause another stalled rollout.

## Day 5 assessment

1. `ProgressDeadlineExceeded` means the Deployment has not made progress
   within its configured deadline. Inspect Pods, events, and configuration to
   determine why.
2. A rolling update can retain healthy old replicas while the new ReplicaSet's
   Pods are unready. Availability of old replicas does not mean the new
   revision succeeded or that uninterrupted service is guaranteed.
3. An imperative rollback changes the live Deployment, not the repository or
   another controller's source of truth. Automation can reapply the bad
   template unless its desired configuration is corrected.

## Week 1 assessment guidance

**Knowledge:**

1. The API server accepts and serves objects; Deployment and ReplicaSet
   controllers reconcile workload state; the scheduler selects a node; kubelet
   and the runtime start containers. etcd commonly stores cluster state.
2. `spec` describes desired Deployment state; `status` reports observation.
   The Pod template change starts a rollout; applying a local file is an
   operator action, not automatic file watching by Kubernetes.
3. A Pod's containers share networking and explicitly mounted volumes.
   Readiness failure marks the container/Pod unready; it does not itself
   restart the container.
4. A Service selector matches Pod labels in its namespace. It does not own
   those Pods; the Deployment owns a ReplicaSet, which owns its Pods.
5. `kubectl diff` exit 0 means no difference, 1 means differences, and greater
   than 1 means an error. Recreated objects have new UIDs even if names match.

**Practical:** evidence should show the isolated context and namespace,
baseline availability and HTTP, a stalled revision with the actual 404 probe
evidence, a verified rollback, and a successful reviewed forward rollout.

**Incident response:** distinguish symptoms from the probe root cause, review
the last known healthy revision and potential impact, verify both workload and
traffic recovery, and correct the deployment source so automation cannot
reintroduce the bad probe. Never assume rollback reverses external data.
