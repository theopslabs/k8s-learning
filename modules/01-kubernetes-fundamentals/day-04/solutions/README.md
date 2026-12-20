# Day 04 suggested solutions

## Challenge

The [fixed overlay](fix-selector/kustomization.yaml) references the broken
Service and changes only `tier` to `backend`. From the Day 4 directory, the
following changes routing for `broken-catalog` in the isolated lab:

```bash
kubectl kustomize solutions/fix-selector
kubectl --context kind-k8s-course-day-04 apply -k solutions/fix-selector
kubectl --context kind-k8s-course-day-04 -n course-day-04 get pods -l app=catalog,tier=backend -L app,tier
kubectl --context kind-k8s-course-day-04 -n course-day-04 get endpointslices \
  -l kubernetes.io/service-name=broken-catalog -o yaml
kubectl --context kind-k8s-course-day-04 -n course-day-04 exec catalog-client -c client -- \
  wget -qO- http://broken-catalog.course-day-04.svc.cluster.local/
```

The selector now matches both Pods; after EndpointSlice reconciliation, their
ready addresses appear and the request prints `catalog day 04`. The Pods
remain owned by the ReplicaSet, not by either Service.

## Assessment

1. Deployments, Services, and Pods are namespaced; Namespaces and Nodes are
   cluster-scoped. Namespaces scope names and policies but do not by themselves
   enforce all access, network, or workload isolation.
2. Both equality requirements must match. Additional Pod labels are allowed.
3. No. The Service selects Pods by label. The Deployment owns a ReplicaSet,
   which owns its Pods.
4. Check namespace, selector, Pod labels and readiness, EndpointSlices, target
   ports, and reconciliation status. Investigate DNS and the network path if
   endpoints are ready but requests still fail.
5. Dependents can be garbage-collected according to ownership and propagation
   policy; finalizers may delay deletion. Inspecting these avoids unexpected
   disruption or incomplete cleanup.
