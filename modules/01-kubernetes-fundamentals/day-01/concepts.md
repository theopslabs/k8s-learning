# Concepts: cluster architecture and reconciliation

## Control plane and nodes

The API server is the front door to the Kubernetes API. Clients submit desired
state to it; authentication, authorization, admission, and validation are
part of the request path. In a typical cluster etcd is the backing store. The
controller manager runs controllers that compare desired and observed state
and make changes through the API. The scheduler selects a node for an
unscheduled Pod; it does not start containers.

On each node, kubelet observes Pods assigned to that node and asks the
container runtime to manage their containers. Networking is provided by the
cluster's implementation; kube-proxy is common but alternatives exist. The
cloud-controller-manager, when used, integrates infrastructure-specific
operations; it is not required in all installations.

```mermaid
flowchart LR
    U[Operator / kubectl] -->|API requests| A[kube-apiserver]
    A <--> E[(etcd)]
    C[Deployment and ReplicaSet controllers] <-->|watch and update| A
    S[kube-scheduler] <-->|watch and bind| A
    K[kubelet on selected node] <-->|observe Pod and report status| A
    K -->|CRI| R[Container runtime]
    R --> P[Pod containers]
```

This is a conceptual view, not a network diagram. Managed services may hide
control-plane hosts and components. The locally visible kind layout is an
implementation detail, not a requirement for every Kubernetes cluster.

## Desired state and reconciliation

A Deployment declares a desired Pod template and replica count. Its controller
manages ReplicaSets; a ReplicaSet controller creates or deletes Pods to match
its desired count. The scheduler assigns eligible Pods to nodes, then the
node's kubelet and runtime attempt to run them. These are asynchronous control
loops: API acceptance does not mean scheduling, startup, readiness, or
application health has succeeded. Status and events provide evidence of
progress and failures, but events are transient and may be aggregated.

Changing a template causes a rollout through ReplicaSets. Deleting a Pod
owned by a ReplicaSet normally results in a replacement while its desired
replica count remains positive. The new Pod has a different identity; this is
replacement, not recovery of the original Pod.

## Production scenario: rollout accepted, service unavailable

An operator applies a Deployment and sees the API accept it, but requests still
fail. First inspect rollout status and Pod conditions, then events, node
placement, and container state. A Pending Pod may have unsatisfied resource
requests, affinity rules, taints, or storage constraints; avoid assuming the
scheduler itself has failed. If the Pod is Running, inspect readiness and
the traffic path before declaring the service healthy. This lab's `pause`
container intentionally does not serve application traffic, so its Ready
status only demonstrates basic container startup.

## References

- [Cluster architecture](https://kubernetes.io/docs/concepts/architecture/)
- [Kubernetes controllers](https://kubernetes.io/docs/concepts/architecture/controller/)
- [Pod lifecycle](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/)
- [Scheduler](https://kubernetes.io/docs/concepts/scheduling-eviction/kube-scheduler/)
