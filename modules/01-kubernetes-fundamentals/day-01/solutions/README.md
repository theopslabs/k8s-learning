# Day 01 suggested solutions

## Challenge

The original Pod belongs to a ReplicaSet, which belongs to the Deployment.
After the deletion is observed, the ReplicaSet controller creates a replacement
to satisfy the desired replica count. The scheduler assigns the replacement to
an eligible node; kubelet and the runtime then start the container. The new
Pod has a different name and UID. The exact timing and placement vary.

A single replica can be unavailable during replacement. The `pause` image does
not serve requests, and a Running or Ready Pod is not a successful end-to-end
traffic test. One local Docker host is also a shared failure domain.

## Assessment

1. The scheduler selects a node; kubelet requests container execution from
   the runtime on that node.
2. No. The Deployment controller manages a ReplicaSet, and the ReplicaSet
   controller maintains the requested Pods. The API server stores and serves
   the objects and mediates updates.
3. Inspect Pod conditions and events, node resources and labels, taints,
   affinity, and storage requirements. Pending alone is not proof of a
   scheduler failure.
4. Two containers on one Docker host share host failure and do not provide
   a highly available control plane or multiple independent failure domains.
   One replica cannot provide workload redundancy.
5. Running indicates the Pod has been bound to a node, all containers have
   been created, and at least one container is running, starting, or
   restarting. It does not prove readiness, functional requests, correct
   Service endpoints, or end-to-end availability.

For the scheduling exercise, the selector requires
`course.example.com/nonexistent-node: "true"`, which no kind node has by
default. Check the actual node labels before deciding what change is safe.
