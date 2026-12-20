# Day 03 suggested solutions

## Challenge

The [fixed overlay](fixed/kustomization.yaml) references the broken overlay,
adds a new name prefix, and changes only the web readiness path. From the
Day 3 directory, the following creates another Pod in the isolated lab cluster:

```bash
kubectl kustomize solutions/fixed
kubectl --context kind-k8s-course-day-03 apply -k solutions/fixed
kubectl --context kind-k8s-course-day-03 -n course-day-03 wait --for=condition=Ready pod/fixed-broken-shared-pod --timeout=120s
kubectl --context kind-k8s-course-day-03 -n course-day-03 get pods
kubectl --context kind-k8s-course-day-03 -n course-day-03 exec fixed-broken-shared-pod -c inspector -- wget -qO- http://127.0.0.1:8080/ready.txt
```

Expect the fixed Pod to be `2/2` Ready and the original broken Pod to remain
`1/2` Ready; the request prints `hello from init`. In production, update the
probe in the owning workload's Pod template and deploy a reviewed rollout;
do not assume an existing Pod's probe can be changed in place.

## Assessment

1. Containers share the Pod network namespace, including its IP, localhost, and
   port space. They share only the volumes mounted into each container; image
   filesystems are separate. Process namespaces are separate by default.
2. All regular init containers must complete successfully, in order, before
   regular application containers start.
3. A restart can start a container again within the same Pod UID, preserving
   the Pod's `emptyDir`. A replacement is a different Pod UID with a new
   `emptyDir`; the old volume is removed when the old Pod leaves its node.
4. No. Inspect per-container readiness and restarts, Pod conditions, events,
   probe configuration, and the actual endpoint. Readiness failure and a
   successful direct request can coexist.
5. A standalone Pod has no workload controller to replace it after deletion or
   failure. Grouping containers also couples scheduling, network ports,
   scaling, and lifecycle, so use a multi-container Pod for genuinely
   co-located responsibilities rather than independent scaling.
