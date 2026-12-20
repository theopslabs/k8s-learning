# Day 04 hands-on lab

## Lab objectives

Create namespaced workloads and Services, trace selectors and ownership,
inspect EndpointSlices, and diagnose and correct a selector mismatch.

## Environment requirements

Use the [prerequisites](../../../docs/prerequisites.md) and
[lab safety guide](../../../docs/lab-environment.md): Docker, kind v0.30.0,
and kubectl v1.33-v1.35. Kubernetes v1.34.0 is pinned below. Run commands in
Bash from `modules/01-kubernetes-fundamentals/day-04`. Internet access to the
node image registry and Docker Hub is required.

The lab creates its own isolated two-node cluster. No earlier lab cluster is
required. The fixed version is a learning baseline, not a production support
recommendation. kubectl's built-in Kustomize support renders the examples.

## Required files

- [kind-config.yaml](../day-01/lab/kind-config.yaml): reusable two-node configuration.
- [namespace.yaml](lab/namespace.yaml): the dedicated Day 4 namespace.
- [base](lab/base/kustomization.yaml): a two-replica Deployment, healthy Service,
  and separately labeled client Pod.
- [broken overlay](lab/overlays/broken/kustomization.yaml): a separate Service
  with an incorrect selector.

## 1. Create an isolated cluster

Cluster creation pulls images and creates local Docker containers. Check that
the cluster name and dedicated kubeconfig path are unused. If either exists,
stop; do not overwrite or use someone else's cluster or kubeconfig.

```bash
kind get clusters
export KUBECONFIG="$HOME/.kube/k8s-course-day-04"
if [ -e "$KUBECONFIG" ]; then
  echo "STOP: dedicated kubeconfig already exists: $KUBECONFIG"
else
  echo "Dedicated kubeconfig path is available."
fi
```

If `kind get clusters` lists `k8s-course-day-04`, **stop**. If the kubeconfig
already exists, **stop**. After confirming both are unused:

```bash
mkdir -p "$HOME/.kube"
kind create cluster \
  --name k8s-course-day-04 \
  --config ../day-01/lab/kind-config.yaml \
  --image 'kindest/node:v1.34.0@sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a' \
  --kubeconfig "$KUBECONFIG" \
  --wait 120s
kubectl --context kind-k8s-course-day-04 cluster-info
kubectl --context kind-k8s-course-day-04 wait --for=condition=Ready node --all --timeout=120s
kubectl --context kind-k8s-course-day-04 get nodes
```

**Expected:** the context is `kind-k8s-course-day-04` and two nodes are Ready.
Keep the dedicated `KUBECONFIG` exported. If using a new shell, set it again
and verify the context before proceeding.

## 2. Create and inspect namespaced resources

```bash
kubectl --context kind-k8s-course-day-04 apply -f lab/namespace.yaml
kubectl kustomize lab/base
kubectl --context kind-k8s-course-day-04 apply -k lab/base
kubectl --context kind-k8s-course-day-04 -n course-day-04 rollout status deployment/catalog --timeout=120s
kubectl --context kind-k8s-course-day-04 -n course-day-04 wait --for=condition=Ready pod/catalog-client --timeout=120s
kubectl --context kind-k8s-course-day-04 get namespace course-day-04
kubectl --context kind-k8s-course-day-04 -n course-day-04 get deployment,service,pods -o wide
kubectl --context kind-k8s-course-day-04 -n default get pods -l app=catalog
```

**Expected:** the lab namespace is Active, the Deployment has two available
replicas, the Service exists, and both workload Pods and the separate client
Pod are Running and Ready. In this new cluster, the final command finds no
`app=catalog` Pods in `default`. Names and IP addresses vary.

The Deployment uses a digest-pinned BusyBox image, resource requests and
limits, a non-root UID and group, a read-only root filesystem, a temporary
writable volume, a runtime-default seccomp profile, dropped capabilities, and
no service-account token. Its HTTP server binds an unprivileged container port;
the Service's port 80 is a virtual Service port, not a process binding port 80.
This HTTP server is a lab example, not a production application.

## 3. Follow selectors and Service endpoints

```bash
kubectl --context kind-k8s-course-day-04 -n course-day-04 get service catalog -o yaml
kubectl --context kind-k8s-course-day-04 -n course-day-04 get pods \
  -l app=catalog,tier=backend -L app,tier,track -o wide
kubectl --context kind-k8s-course-day-04 -n course-day-04 get endpointslices \
  -l kubernetes.io/service-name=catalog -o yaml
kubectl --context kind-k8s-course-day-04 -n course-day-04 exec catalog-client -c client -- \
  wget -qO- http://catalog.course-day-04.svc.cluster.local/
```

**Expected:** the Service selector requires both `app: catalog` and
`tier: backend`; two Pods match and also carry `track: stable`. After
controller reconciliation, the EndpointSlice output contains the two Pod
addresses with ready conditions. A Service can have multiple EndpointSlices;
inspect all slices bearing the Service-name label. The request prints
`catalog day 04` from the separate client Pod, which is not selected by the
Service. If endpoints have not appeared yet, repeat the inspection; if the
request fails, diagnose DNS, Pod readiness, and the Service path.

The Service port is 80 and its named target port `http` resolves to container
port 8080. The fully qualified name uses kind's default `cluster.local` DNS
domain. A successful request verifies this lab's in-cluster path, not an
external ingress path or production availability.

## 4. Trace ownership separately from selection

```bash
kubectl --context kind-k8s-course-day-04 -n course-day-04 get replicasets -l app=catalog \
  -o jsonpath='{range .items[*]}{.metadata.name}{" owned by "}{.metadata.ownerReferences[0].kind}{"/"}{.metadata.ownerReferences[0].name}{"\n"}{end}'
kubectl --context kind-k8s-course-day-04 -n course-day-04 get pods -l app=catalog \
  -o jsonpath='{range .items[*]}{.metadata.name}{" owned by "}{.metadata.ownerReferences[0].kind}{"/"}{.metadata.ownerReferences[0].name}{"\n"}{end}'
kubectl --context kind-k8s-course-day-04 -n course-day-04 get endpointslices \
  -l kubernetes.io/service-name=catalog \
  -o jsonpath='{range .items[*]}{.metadata.name}{" owned by "}{.metadata.ownerReferences[0].kind}{"/"}{.metadata.ownerReferences[0].name}{"\n"}{end}'
```

**Expected:** the ReplicaSet references Deployment `catalog`, each Pod
references the ReplicaSet, and controller-managed EndpointSlices reference
Service `catalog`. Generated names vary. The Service selects the Pods but
does not own them. Inspect the YAML if owner references differ or the
EndpointSlice controller has not yet reconciled.

## 5. Troubleshooting exercise: selector mismatch

The following creates a separate Service named `broken-catalog`. It does not
modify the healthy `catalog` Service or the Deployment.

```bash
kubectl kustomize lab/overlays/broken
kubectl --context kind-k8s-course-day-04 apply -k lab/overlays/broken
kubectl --context kind-k8s-course-day-04 -n course-day-04 get service broken-catalog -o yaml
kubectl --context kind-k8s-course-day-04 -n course-day-04 get pods -l app=catalog,tier=frontend
kubectl --context kind-k8s-course-day-04 -n course-day-04 get endpointslices \
  -l kubernetes.io/service-name=broken-catalog -o yaml
```

**Expected:** `broken-catalog` requires `tier: frontend`, but the two
workload Pods have `tier: backend`. No Pods match the broken selector.
After reconciliation, its EndpointSlices contain no backend addresses; an
empty slice or no slice may be visible. The healthy `catalog` Service remains
unchanged. Repeat the EndpointSlice query if the controller has not caught up.

Record the Service selector, actual Pod labels, and EndpointSlice evidence.
Do not change the Deployment's immutable selector, relabel production Pods,
or restart workloads without understanding the intended traffic target.

## 6. Challenge and verification

Complete the [challenge](challenge.md). After you apply the repaired selector,
verify the Service and all its slices:

```bash
kubectl --context kind-k8s-course-day-04 -n course-day-04 get service broken-catalog -o yaml
kubectl --context kind-k8s-course-day-04 -n course-day-04 get endpointslices \
  -l kubernetes.io/service-name=broken-catalog -o yaml
kubectl --context kind-k8s-course-day-04 -n course-day-04 exec catalog-client -c client -- \
  wget -qO- http://broken-catalog.course-day-04.svc.cluster.local/
```

**Expected:** the repaired selector matches the two backend Pods; the
EndpointSlices eventually show their ready addresses and the request prints
`catalog day 04`. A selector update changes routing, so this exercise is only
for the isolated lab Service.

## Troubleshooting guidance

- **Cannot connect to Docker or pull images:** check `docker version`,
  `kind version`, registry access, and local resource capacity.
- **Wrong context or namespace:** inspect `echo "$KUBECONFIG"`,
  `kubectl config get-contexts`, and the explicit `-n` value. Stop if the
  dedicated Day 4 file or context is missing.
- **Pods are not Ready:** describe the Deployment and Pods; inspect scheduling,
  image pulls, and readiness probe events before investigating Service routing.
- **No matching endpoints:** compare the Service selector with actual Pod
  labels in the same namespace. Also check Pod readiness, named target ports,
  and every EndpointSlice for the Service; allow time for reconciliation.
- **DNS or HTTP request fails despite ready endpoints:** check the fully
  qualified name, CoreDNS, Service port and target port, and networking.
  A successful selector match alone does not prove the traffic path.

## Cleanup

**Disruptive:** deleting the namespace removes its Deployment, Services, Pods,
and other namespaced resources. Deleting the named kind cluster removes the
cluster and its data. Run these only after confirming the target is the
isolated lab you created and no one else needs it.

```bash
kubectl --context kind-k8s-course-day-04 get namespace course-day-04
kind get clusters
kubectl --context kind-k8s-course-day-04 delete namespace course-day-04 --wait=true
kind delete cluster --name k8s-course-day-04 --kubeconfig "$KUBECONFIG"
```

The dedicated kubeconfig file may remain. Inspect it before removing it
manually, and never delete a kubeconfig that contains other contexts.
