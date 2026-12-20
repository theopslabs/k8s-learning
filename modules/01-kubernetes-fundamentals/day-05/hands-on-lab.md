# Day 05 hands-on lab

## Lab objectives

Establish a healthy workload baseline, introduce a controlled readiness
failure, diagnose the stalled rollout, and verify an isolated rollback and
declarative recovery.

## Environment requirements

Use the [prerequisites](../../../docs/prerequisites.md) and
[lab safety guide](../../../docs/lab-environment.md): Docker, kind v0.30.0,
and kubectl v1.33-v1.35. Kubernetes v1.34.0 is pinned below. Run commands in
Bash from `modules/01-kubernetes-fundamentals/day-05`. Internet access to the
node image registry and Docker Hub is required.

The lab creates its own isolated two-node cluster. It reuses repository files
from Day 4, not a running Day 4 cluster. The fixed version is a learning
baseline, not a production support recommendation.

## Required files

- [kind-config.yaml](../day-01/lab/kind-config.yaml): reusable two-node configuration.
- [namespace.yaml](lab/namespace.yaml): the dedicated Day 5 namespace.
- [base](lab/base/kustomization.yaml): the reused Day 4 workload with Day 5
  namespace, rollout settings, and lab response.
- [broken overlay](lab/overlays/broken/kustomization.yaml): a deliberately
  incorrect readiness path.

## 1. Create an isolated cluster

Cluster creation pulls images and creates local Docker containers. Check that
the cluster name and dedicated kubeconfig path are unused. If either exists,
stop; do not overwrite or use someone else's cluster or kubeconfig.

```bash
kind get clusters
export KUBECONFIG="$HOME/.kube/k8s-course-day-05"
if [ -e "$KUBECONFIG" ]; then
  echo "STOP: dedicated kubeconfig already exists: $KUBECONFIG"
else
  echo "Dedicated kubeconfig path is available."
fi
```

If `kind get clusters` lists `k8s-course-day-05`, **stop**. If the kubeconfig
already exists, **stop**. After confirming both are unused:

```bash
mkdir -p "$HOME/.kube"
kind create cluster \
  --name k8s-course-day-05 \
  --config ../day-01/lab/kind-config.yaml \
  --image 'kindest/node:v1.34.0@sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a' \
  --kubeconfig "$KUBECONFIG" \
  --wait 120s
kubectl --context kind-k8s-course-day-05 cluster-info
kubectl --context kind-k8s-course-day-05 wait --for=condition=Ready node --all --timeout=120s
kubectl --context kind-k8s-course-day-05 get nodes
```

**Expected:** the context is `kind-k8s-course-day-05` and two nodes are Ready.
Keep the dedicated `KUBECONFIG` exported. If using a new shell, set it again
and verify the context before proceeding.

## 2. Establish the baseline

```bash
kubectl --context kind-k8s-course-day-05 apply -f lab/namespace.yaml
kubectl kustomize lab/base
kubectl --context kind-k8s-course-day-05 apply -k lab/base
kubectl --context kind-k8s-course-day-05 -n course-day-05 rollout status deployment/catalog --timeout=120s
kubectl --context kind-k8s-course-day-05 -n course-day-05 wait --for=condition=Ready pod/catalog-client --timeout=120s
kubectl --context kind-k8s-course-day-05 -n course-day-05 get deployment,replicasets,pods,services -o wide
kubectl --context kind-k8s-course-day-05 -n course-day-05 get endpointslices -l kubernetes.io/service-name=catalog -o yaml
kubectl --context kind-k8s-course-day-05 -n course-day-05 exec catalog-client -c client -- \
  wget -qO- http://catalog.course-day-05.svc.cluster.local/
kubectl --context kind-k8s-course-day-05 -n course-day-05 rollout history deployment/catalog
```

**Expected:** two workload Pods and the separate client Pod are Ready, the
Deployment has two available replicas, and the Service's EndpointSlices
eventually contain two ready Pod addresses. The HTTP request prints
`operations checkpoint`. Record the initial rollout revision. EndpointSlice
updates are asynchronous; repeat the query if needed.

The reused workload pins its BusyBox image by digest and sets resource
requests and limits, non-root security contexts, read-only root filesystems,
dropped capabilities, and disabled service-account token mounting. The
server's temporary writable volume is not durable storage.

## 3. Introduce the controlled failure

**Disruptive:** this changes the isolated Deployment's Pod template and starts
a rollout that is intentionally unable to complete. It consumes an additional
surge Pod. Never apply the broken overlay to a production or shared workload.

```bash
kubectl kustomize lab/overlays/broken
kubectl --context kind-k8s-course-day-05 apply -k lab/overlays/broken
kubectl --context kind-k8s-course-day-05 -n course-day-05 rollout status deployment/catalog --timeout=90s
```

**Expected:** the rendered Deployment's web readiness probe requests
`/missing.txt`. The rollout does not complete; after the 30-second progress
deadline it should report that the Deployment exceeded its progress deadline
and exit nonzero. A client timeout or another error is not proof of the
intended failure: investigate before proceeding. In shells using `set -e`,
run the expected-failing `rollout status` command interactively or handle its
nonzero status explicitly.

## 4. Diagnose before recovery

```bash
kubectl --context kind-k8s-course-day-05 -n course-day-05 get deployment,replicasets,pods -l app=catalog -o wide
kubectl --context kind-k8s-course-day-05 -n course-day-05 describe deployment catalog
kubectl --context kind-k8s-course-day-05 -n course-day-05 describe pods -l app=catalog
kubectl --context kind-k8s-course-day-05 -n course-day-05 logs -l app=catalog -c web --prefix --max-log-requests=10 --tail=20
kubectl --context kind-k8s-course-day-05 -n course-day-05 get endpointslices -l kubernetes.io/service-name=catalog -o yaml
kubectl --context kind-k8s-course-day-05 -n course-day-05 rollout history deployment/catalog
```

**Expected:** the old ReplicaSet normally retains two Ready Pods while the
new ReplicaSet has a Running but unready Pod. Its probe events report HTTP
404 for `/missing.txt`; web logs include `starting operations checkpoint`.
The Deployment's condition reports stalled progress. The Service's slices
may include an unready endpoint as well as ready old endpoints; inspect their
conditions rather than counting addresses alone.

If the new Pod is still pulling its image or events are not present, wait and
inspect again. If log retrieval fails, inspect the affected Pod's state and
report the actual error. Do not treat a pull failure, an API error, or
insufficient capacity as the intended 404 diagnosis.

## 5. Roll back and restore the reviewed desired configuration

Before running these commands, confirm that rollout history contains the
healthy revision followed by the intentionally broken revision. **Disruptive:**
`rollout undo` changes the live Pod template and replaces Pods. It may affect
traffic and does not undo external data or configuration. Use it only on the
isolated lab Deployment after reviewing the target.

```bash
kubectl --context kind-k8s-course-day-05 -n course-day-05 rollout undo deployment/catalog
kubectl --context kind-k8s-course-day-05 -n course-day-05 rollout status deployment/catalog --timeout=120s
kubectl --context kind-k8s-course-day-05 apply -k lab/base
kubectl --context kind-k8s-course-day-05 -n course-day-05 rollout status deployment/catalog --timeout=120s
kubectl --context kind-k8s-course-day-05 -n course-day-05 get deployment,pods -l app=catalog -o wide
kubectl --context kind-k8s-course-day-05 -n course-day-05 get endpointslices -l kubernetes.io/service-name=catalog -o yaml
kubectl --context kind-k8s-course-day-05 -n course-day-05 exec catalog-client -c client -- \
  wget -qO- http://catalog.course-day-05.svc.cluster.local/
```

**Expected:** the Deployment returns to two available replicas, ready
endpoints converge, and HTTP again prints `operations checkpoint`. Reapplying
the reviewed base aligns the live workload with the intended lab manifest;
it does not change a Git repository or configure a GitOps system. Record
both recovery evidence and the bad overlay that must not be reapplied.

## 6. Challenge and weekly assessment

Complete the [challenge](challenge.md), then the
[Week 1 assessment](../../../assessments/week-01/README.md). Preserve only
sanitized evidence. Do not submit kubeconfigs, tokens, or sensitive logs.

## Troubleshooting guidance

- **Docker, image pull, or cluster creation fails:** check `docker version`,
  `kind version`, registry access, and local resource capacity.
- **Wrong context or namespace:** inspect `echo "$KUBECONFIG"`,
  `kubectl config get-contexts`, and the explicit `-n` value. Stop if the
  dedicated Day 5 file or context is missing.
- **Baseline has no ready endpoints:** inspect Pod readiness, Service selector,
  named target port, and all EndpointSlices before introducing the failure.
- **Rollout fails for a different reason:** inspect Deployment and Pod events,
  image status, and node resources. Do not assume every stalled rollout is
  caused by the deliberate readiness path.
- **Rollback does not restore service:** check the target revision, rollout
  status, Pod readiness, EndpointSlices, DNS, and the HTTP path. A successful
  undo request alone is not proof of recovery.

## Cleanup

**Disruptive:** deleting the namespace removes its Deployment, Service, Pods,
and other namespaced resources. Deleting the named kind cluster removes the
cluster and its data. Run these only after confirming the target is the
isolated lab you created and no one else needs it.

```bash
kubectl --context kind-k8s-course-day-05 get namespace course-day-05
kind get clusters
kubectl --context kind-k8s-course-day-05 delete namespace course-day-05 --wait=true
kind delete cluster --name k8s-course-day-05 --kubeconfig "$KUBECONFIG"
```

The dedicated kubeconfig file may remain. Inspect it before removing it
manually, and never delete a kubeconfig that contains other contexts.
