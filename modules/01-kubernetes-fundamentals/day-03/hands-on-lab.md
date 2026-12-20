# Day 03 hands-on lab

## Lab objectives

Observe a regular init container and two co-located application containers,
verify network and volume boundaries, and diagnose a deliberately failing
readiness probe.

## Environment requirements

Use the [prerequisites](../../../docs/prerequisites.md) and
[lab safety guide](../../../docs/lab-environment.md): Docker, kind v0.30.0,
and kubectl v1.33-v1.35. Kubernetes v1.34.0 is pinned below. Run commands in
Bash from `modules/01-kubernetes-fundamentals/day-03`. Internet access to
the node image registry and Docker Hub is required.

The lab creates its own isolated two-node cluster. It does not need a cluster
from an earlier day. This fixed baseline is for learning, not a production
support recommendation. kubectl's built-in Kustomize support renders the
examples; no separate Kustomize installation is required.

## Required files

- [kind-config.yaml](../day-01/lab/kind-config.yaml): reusable two-node configuration.
- [namespace.yaml](lab/namespace.yaml): the dedicated Day 3 namespace.
- [base](lab/base/kustomization.yaml): the healthy multi-container Pod.
- [broken overlay](lab/overlays/broken/kustomization.yaml): a separate Pod
  with an incorrect readiness path.

## 1. Create an isolated cluster

Cluster creation pulls images and creates local Docker containers. Check that
the cluster name and dedicated kubeconfig path are unused. If either exists,
stop; do not overwrite or use someone else's cluster or kubeconfig.

```bash
kind get clusters
export KUBECONFIG="$HOME/.kube/k8s-course-day-03"
if [ -e "$KUBECONFIG" ]; then
  echo "STOP: dedicated kubeconfig already exists: $KUBECONFIG"
else
  echo "Dedicated kubeconfig path is available."
fi
```

If `kind get clusters` lists `k8s-course-day-03`, **stop**. If the kubeconfig
already exists, **stop**. After confirming both are unused:

```bash
mkdir -p "$HOME/.kube"
kind create cluster \
  --name k8s-course-day-03 \
  --config ../day-01/lab/kind-config.yaml \
  --image 'kindest/node:v1.34.0@sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a' \
  --kubeconfig "$KUBECONFIG" \
  --wait 120s
kubectl --context kind-k8s-course-day-03 cluster-info
kubectl --context kind-k8s-course-day-03 wait --for=condition=Ready node --all --timeout=120s
kubectl --context kind-k8s-course-day-03 get nodes
```

**Expected:** the context is `kind-k8s-course-day-03` and two nodes are Ready.
Keep the dedicated `KUBECONFIG` exported. If using a new shell, set it again
and verify the context before proceeding.

## 2. Create and inspect the Pod

```bash
kubectl kustomize lab/base
kubectl --context kind-k8s-course-day-03 apply -f lab/namespace.yaml
kubectl --context kind-k8s-course-day-03 apply -k lab/base
kubectl --context kind-k8s-course-day-03 -n course-day-03 wait --for=condition=Ready pod/shared-pod --timeout=120s
kubectl --context kind-k8s-course-day-03 -n course-day-03 get pod shared-pod -o wide
kubectl --context kind-k8s-course-day-03 -n course-day-03 logs shared-pod -c init-content
kubectl --context kind-k8s-course-day-03 -n course-day-03 describe pod shared-pod
```

**Expected:** the init log contains `initialized shared content`; its state
is `Terminated` with reason `Completed`. The Pod is `Running` and `2/2` Ready.
The web and inspector containers are both running; node name and Pod IP vary.
If the wait times out, inspect the Pod's events before continuing.

The manifest pins the BusyBox multi-platform image by digest. Each container
has resource requests and limits. It uses a non-root UID, `fsGroup` for
writable `emptyDir` mounts, read-only root filesystems, a runtime-default
seccomp profile, dropped capabilities, and no service-account token. The
standalone Pod is intentionally used to expose lifecycle behavior; a
production service would normally use a workload controller.

## 3. Verify shared networking and volume boundaries

```bash
kubectl --context kind-k8s-course-day-03 -n course-day-03 exec shared-pod -c inspector -- cat /shared/ready.txt
kubectl --context kind-k8s-course-day-03 -n course-day-03 exec shared-pod -c inspector -- wget -qO- http://127.0.0.1:8080/ready.txt
kubectl --context kind-k8s-course-day-03 -n course-day-03 exec shared-pod -c inspector -- sh -c 'printf "inspector only\n" > /private/marker'
kubectl --context kind-k8s-course-day-03 -n course-day-03 exec shared-pod -c web -- sh -c 'if [ -e /private/marker ]; then echo "unexpected marker"; exit 1; else echo "marker not visible in web container"; fi'
```

**Expected:** both `cat` and the HTTP request print `hello from init`. The
HTTP request uses Pod-local loopback to reach the web container. The final
command prints `marker not visible in web container`: the private volume is
mounted only in the inspector. This demonstrates mount configuration, not a
complete security isolation guarantee.

The shared `emptyDir` is temporary: it survives a container restart in this
Pod, but not removal of the Pod from its node. The image's root filesystem is
read-only; the two writable paths are explicitly mounted volumes.

## 4. Troubleshooting exercise: Running but not Ready

The following creates a separate Pod in the isolated namespace. Its web server
still serves `/ready.txt`, but the readiness probe requests `/missing.txt`.
The original healthy Pod is not modified.

```bash
kubectl kustomize lab/overlays/broken
kubectl --context kind-k8s-course-day-03 apply -k lab/overlays/broken
kubectl --context kind-k8s-course-day-03 -n course-day-03 get pod broken-shared-pod -w
```

Wait until it shows `Running` and `1/2` Ready, then press Ctrl-C to stop the
watch. Image pulls and scheduling can take time. If it does not reach that
state, use the troubleshooting guidance below. After at least a few probe
intervals, inspect it:

```bash
kubectl --context kind-k8s-course-day-03 -n course-day-03 describe pod broken-shared-pod
kubectl --context kind-k8s-course-day-03 -n course-day-03 exec broken-shared-pod -c inspector -- wget -qO- http://127.0.0.1:8080/ready.txt
kubectl --context kind-k8s-course-day-03 -n course-day-03 get pod broken-shared-pod \
  -o jsonpath='{range .status.containerStatuses[*]}{.name}{" ready="}{.ready}{" restarts="}{.restartCount}{"\n"}{end}'
```

**Expected:** the valid HTTP request succeeds, but `describe` shows the web
container's readiness probe targeting `/missing.txt` and events reporting
HTTP 404 probe failures. The web container is unready; the inspector is ready.
Probe failure alone does not restart the web container, so its restart count
normally remains zero. If an event is not yet visible, wait and inspect again.

Record the failing path, the valid path, readiness, and restart counts.
Changing an existing Pod's readiness probe is not a supported in-place Pod
update. In a production workload, correct the owning workload's Pod template
and roll out a replacement after reviewing the impact. In this lab, create a
separately named repaired Pod in the challenge.

## 5. Challenge and verification

Complete the [challenge](challenge.md), then verify the repaired Pod:

```bash
kubectl --context kind-k8s-course-day-03 -n course-day-03 wait --for=condition=Ready pod/fixed-broken-shared-pod --timeout=120s
kubectl --context kind-k8s-course-day-03 -n course-day-03 get pod fixed-broken-shared-pod -o wide
```

**Expected:** the separately created Pod becomes Running and `2/2` Ready. The
original broken Pod remains unready until cleanup.

## Troubleshooting guidance

- **Cannot connect to Docker or pull images:** check `docker version`,
  `kind version`, registry access, and local resource capacity.
- **Wrong context or missing kubeconfig:** inspect `echo "$KUBECONFIG"` and
  `kubectl config get-contexts`. Stop if the Day 3 file or context is missing;
  never substitute a production context.
- **Init does not complete:** describe the Pod and inspect
  `kubectl --context kind-k8s-course-day-03 -n course-day-03 logs shared-pod -c init-content`.
  Check image pulls, writable volume mounts, and permissions.
- **Healthy Pod is unready:** inspect `describe pod shared-pod`, web logs,
  and probe events; confirm that port 8080 and `/ready.txt` match the server.
- **Broken Pod has no 404 event yet:** wait for image pulls and probe intervals,
  then describe it again. A connection error during startup is not the same
  evidence as the deliberate wrong path.
- **Exec fails:** confirm the named container is running and use the explicit
  `-c inspector` or `-c web` option.

## Cleanup

**Disruptive:** deleting the namespace removes all Pods and other resources in
it; deleting the named kind cluster removes the cluster and its data. Run
these only after confirming the target is the isolated lab you created and
no one else needs it.

```bash
kubectl --context kind-k8s-course-day-03 get namespace course-day-03
kind get clusters
kubectl --context kind-k8s-course-day-03 delete namespace course-day-03 --wait=true
kind delete cluster --name k8s-course-day-03 --kubeconfig "$KUBECONFIG"
```

The dedicated kubeconfig file may remain. Inspect it before removing it
manually, and never delete a kubeconfig that contains other contexts.
