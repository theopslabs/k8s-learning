# Day 01 hands-on lab

## Lab objectives

Create an isolated two-node cluster, inspect its architecture, deploy a
minimal workload declaratively, diagnose an unschedulable Pod, and observe a
controller replacing a deleted Pod.

## Environment requirements

Use the versions and local Docker environment in the
[prerequisites](../../../docs/prerequisites.md) and
[environment guide](../../../docs/lab-environment.md). Run from the
`modules/01-kubernetes-fundamentals/day-01` directory. Commands are for Bash.
Internet access is needed to pull the node and workload images.

The fixed node image is published for kind v0.30.0 on amd64 and arm64. Use
the same platform as your host. This baseline is for learning, not an
endorsement for unsupported production versions.

## Required files

- [kind-config.yaml](lab/kind-config.yaml): one control-plane node and one worker.
- [namespace.yaml](lab/namespace.yaml): isolated lab namespace.
- [deployment.yaml](lab/deployment.yaml): one minimal, resource-bounded Pod.
- [inspect.sh](scripts/inspect.sh): read-only inspection using the lab context.

## 1. Create and identify the cluster

Cluster creation creates local Docker containers and changes the dedicated
kubeconfig, not your default kubeconfig. First check that the cluster name and
the dedicated kubeconfig path are unused. If either exists, stop and choose a
different isolated environment; do not overwrite or reuse it.

```bash
kind get clusters
export KUBECONFIG="$HOME/.kube/k8s-course-day-01"
if [ -e "$KUBECONFIG" ]; then
  echo "STOP: dedicated kubeconfig already exists: $KUBECONFIG"
else
  echo "Dedicated kubeconfig path is available."
fi
```

If `kind get clusters` includes `k8s-course`, **stop**. If the kubeconfig
already exists, **stop**. After confirming both are unused:

```bash
mkdir -p "$HOME/.kube"
kind create cluster \
  --name k8s-course \
  --config lab/kind-config.yaml \
  --image 'kindest/node:v1.34.0@sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a' \
  --kubeconfig "$KUBECONFIG" \
  --wait 120s
kubectl --context kind-k8s-course cluster-info
kubectl --context kind-k8s-course wait --for=condition=Ready node --all --timeout=120s
kubectl --context kind-k8s-course get nodes -o wide
```

**Expected:** the context is `kind-k8s-course`; two nodes are listed as Ready.
The control-plane node has the `control-plane` role and the worker commonly
shows `<none>` as its role. Names, IPs, and Kubernetes patch versions are
environment-dependent.

## 2. Inspect control-plane and node components

```bash
kubectl --context kind-k8s-course -n kube-system get pods -o wide
kubectl --context kind-k8s-course get nodes
bash scripts/inspect.sh
```

**Expected:** in this kind cluster, the system namespace includes API server,
scheduler, controller-manager, and etcd Pods on the control-plane node, plus
other cluster components. Component names and counts depend on the cluster
implementation. The inspection script prints cluster, node, system Pod, and
lab workload information, or reports that the lab namespace is not created yet.

## 3. Declare and verify a workload

```bash
kubectl --context kind-k8s-course apply -f lab/namespace.yaml
kubectl --context kind-k8s-course apply -f lab/deployment.yaml
kubectl --context kind-k8s-course -n course-day-01 rollout status deployment/architecture-demo --timeout=120s
kubectl --context kind-k8s-course -n course-day-01 get deployment,replicaset,pods -o wide
kubectl --context kind-k8s-course -n course-day-01 describe deployment architecture-demo
```

**Expected:** rollout completes; the Deployment has one available replica,
one ReplicaSet, and one Running, Ready Pod. Generated names and node placement
vary. If the Pod cannot run, use the troubleshooting section before continuing.

The image is a minimal process used for observation, not an HTTP server.
The manifest disables service-account token mounting and privilege escalation,
drops capabilities, uses a read-only root filesystem and non-root UID, and
sets CPU and memory requests and limits. It uses a versioned image tag for
readability; production builds should pin verified image digests.

## 4. Trace ownership and placement

```bash
kubectl --context kind-k8s-course -n course-day-01 get replicasets \
  -l app=architecture-demo -o jsonpath='{range .items[*]}{.metadata.name}{" owned by "}{.metadata.ownerReferences[0].kind}{"/"}{.metadata.ownerReferences[0].name}{"\n"}{end}'
kubectl --context kind-k8s-course -n course-day-01 get pods \
  -l app=architecture-demo -o jsonpath='{range .items[*]}{.metadata.name}{" owned by "}{.metadata.ownerReferences[0].kind}{"/"}{.metadata.ownerReferences[0].name}{" on "}{.spec.nodeName}{"\n"}{end}'
```

**Expected:** the ReplicaSet is owned by the Deployment, and the Pod is owned
by that ReplicaSet and has a node name. The owner references show object
relationships, not proof that the application is healthy.

## 5. Troubleshooting exercise: impossible node selection

The following command creates a separate Pod in the isolated lab namespace.
Its deliberately impossible node selector leaves it Pending; it does not
modify the healthy Deployment. No existing nodes are modified.

```bash
kubectl --context kind-k8s-course apply -f lab/unschedulable-pod.yaml
kubectl --context kind-k8s-course -n course-day-01 get pod scheduling-exercise
kubectl --context kind-k8s-course -n course-day-01 describe pod scheduling-exercise
```

**Expected:** the Pod remains Pending. In the Events section, a
`FailedScheduling` message indicates no node matched the selector. Exact
wording and counts vary. Identify the conflicting selector and verify the
available labels with:

```bash
kubectl --context kind-k8s-course get nodes --show-labels
```

Explain a safe correction: change the workload's selector to a valid,
intentional constraint, or provision an appropriately labeled node after
checking placement requirements. Do not label production nodes just to force
scheduling. This standalone Pod's selector is not changed in the exercise;
clean it up in the cleanup step.

## 6. Challenge and verification

Complete the [challenge](challenge.md), then run:

```bash
bash scripts/inspect.sh
kubectl --context kind-k8s-course -n course-day-01 rollout status deployment/architecture-demo --timeout=120s
```

**Expected:** the Deployment again has one available replica and its
replacement Pod is Running and Ready.

## Troubleshooting guidance

- **Cannot connect to Docker:** run `docker version`; start or repair the local
  Docker service before creating the cluster.
- **Wrong or missing context:** check `echo "$KUBECONFIG"` and
  `kubectl config get-contexts`; stop if the dedicated file or context is
  missing. Do not substitute a production context.
- **Image pull failure:** describe the affected Pod and inspect events; verify
  registry access and proxy settings. Avoid exposing credentials in output.
- **Pod remains Pending:** inspect `kubectl --context kind-k8s-course -n
  course-day-01 describe pod <pod-name>` and node labels and capacity.
- **Rollout times out:** inspect Deployment and Pod status and events. An
  accepted manifest alone is not evidence that a container started.

## Cleanup

**Disruptive:** the first command deletes the entire `course-day-01` namespace,
including all resources in it. The second removes the named kind cluster and
all data inside it. Only run these after verifying that both are the isolated
resources you created and that no one else needs them.

```bash
kubectl --context kind-k8s-course get namespace course-day-01
kind get clusters
kubectl --context kind-k8s-course delete namespace course-day-01 --wait=true
kind delete cluster --name k8s-course --kubeconfig "$KUBECONFIG"
```

The dedicated kubeconfig file may remain after cluster deletion. Inspect it
before removing it manually; never delete a kubeconfig that contains other
contexts. See the [kind quick start](https://kind.sigs.k8s.io/docs/user/quick-start/)
for cluster lifecycle details.
