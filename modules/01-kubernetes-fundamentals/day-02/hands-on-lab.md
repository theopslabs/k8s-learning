# Day 02 hands-on lab

## Lab objectives

Create and inspect a Deployment, compare a rendered overlay to live state,
apply a declarative change, and diagnose and correct an intentional drift.

## Environment requirements

Use the [prerequisites](../../../docs/prerequisites.md) and
[lab safety guide](../../../docs/lab-environment.md): Docker, kind v0.30.0,
and kubectl v1.33-v1.35. Kubernetes v1.34.0 is pinned below. Run the Bash
commands from `modules/01-kubernetes-fundamentals/day-02`. Internet access is
needed for the node and workload images. This lab creates its own cluster and
does not require a Day 1 cluster.

The lab uses kubectl's built-in Kustomize support. The local kind cluster is
for learning, not a production or high-availability environment. The pinned
version is a reproducible baseline, not a production support recommendation.

## Required files

- [kind-config.yaml](../day-01/lab/kind-config.yaml): reusable two-node configuration.
- [namespace.yaml](lab/namespace.yaml): the dedicated Day 2 namespace.
- [base](lab/base/kustomization.yaml): the one-replica Deployment and Kustomization.
- [two-replica overlay](lab/overlays/two-replicas/kustomization.yaml): the declarative change.

## 1. Create an isolated cluster

Cluster creation pulls images and creates local Docker containers. Check that
the cluster name and dedicated kubeconfig path are unused. If either exists,
stop; do not overwrite or use someone else's cluster or kubeconfig.

```bash
kind get clusters
export KUBECONFIG="$HOME/.kube/k8s-course-day-02"
if [ -e "$KUBECONFIG" ]; then
  echo "STOP: dedicated kubeconfig already exists: $KUBECONFIG"
else
  echo "Dedicated kubeconfig path is available."
fi
```

If `kind get clusters` lists `k8s-course-day-02`, **stop**. If the kubeconfig
already exists, **stop**. After confirming both are unused:

```bash
mkdir -p "$HOME/.kube"
kind create cluster \
  --name k8s-course-day-02 \
  --config ../day-01/lab/kind-config.yaml \
  --image 'kindest/node:v1.34.0@sha256:7416a61b42b1662ca6ca89f02028ac133a309a2a30ba309614e8ec94d976dc5a' \
  --kubeconfig "$KUBECONFIG" \
  --wait 120s
kubectl --context kind-k8s-course-day-02 cluster-info
kubectl --context kind-k8s-course-day-02 wait --for=condition=Ready node --all --timeout=120s
kubectl --context kind-k8s-course-day-02 get nodes
```

**Expected:** the context is `kind-k8s-course-day-02` and two nodes are Ready.
All remaining commands assume the dedicated `KUBECONFIG` remains exported.
If you open a new shell, set it again and verify the context before proceeding.

## 2. Render and apply the base

```bash
kubectl kustomize lab/base
kubectl --context kind-k8s-course-day-02 apply -f lab/namespace.yaml
kubectl --context kind-k8s-course-day-02 apply -k lab/base
kubectl --context kind-k8s-course-day-02 -n course-day-02 rollout status deployment/api-object-demo --timeout=120s
kubectl --context kind-k8s-course-day-02 -n course-day-02 get deployment,pods -o wide
```

**Expected:** Kustomize renders one `apps/v1` Deployment with
`spec.replicas: 1`; the Deployment eventually has one available replica and
one Running, Ready Pod. Names and node placement vary.

The manifest uses a minimal `pause` image, not an HTTP server. Requests,
limits, a non-root UID, a read-only filesystem, a runtime-default seccomp
profile, dropped capabilities, and a disabled service-account token limit
unnecessary privileges. The versioned image tag is convenient for this lab;
use verified image digests for production deployments.

## 3. Inspect identity, desired state, and observed state

```bash
kubectl --context kind-k8s-course-day-02 -n course-day-02 get deployment api-object-demo \
  -o jsonpath='uid={.metadata.uid}{"\n"}generation={.metadata.generation}{"\n"}resourceVersion={.metadata.resourceVersion}{"\n"}desired={.spec.replicas}{"\n"}observedGeneration={.status.observedGeneration}{"\n"}available={.status.availableReplicas}{"\n"}'
kubectl --context kind-k8s-course-day-02 -n course-day-02 get deployment api-object-demo -o yaml
```

**Expected:** desired and available replicas are 1 after the rollout. Record
the UID and generation for comparison. Generated metadata and status are
present in the live object but are not part of the base manifest. Values and
resource versions vary; do not treat resource versions as timestamps.

## 4. Preview and apply a declarative change

The overlay sets the same Deployment's desired replica count to two. Scaling
up consumes additional resources; only use the dedicated lab cluster.

```bash
kubectl kustomize lab/overlays/two-replicas
if kubectl --context kind-k8s-course-day-02 diff -k lab/overlays/two-replicas; then
  echo "No difference found; check the current Deployment."
else
  diff_status=$?
  if [ "$diff_status" -eq 1 ]; then
    echo "Difference found; review the preview before applying."
  else
    echo "Diff failed with status $diff_status; stop and troubleshoot." >&2
    false
  fi
fi
```

**Expected:** the rendered Deployment specifies two replicas. A diff exit
status of 1 is expected for a change; it is not a failed preview. The diff
should include a change from `replicas: 1` to `replicas: 2`, potentially
alongside other metadata. If the diff reports an error, stop.

```bash
kubectl --context kind-k8s-course-day-02 apply -k lab/overlays/two-replicas
kubectl --context kind-k8s-course-day-02 -n course-day-02 rollout status deployment/api-object-demo --timeout=120s
kubectl --context kind-k8s-course-day-02 -n course-day-02 get deployment,pods -o wide
kubectl --context kind-k8s-course-day-02 -n course-day-02 get deployment api-object-demo \
  -o jsonpath='uid={.metadata.uid}{"\n"}generation={.metadata.generation}{"\n"}desired={.spec.replicas}{"\n"}observedGeneration={.status.observedGeneration}{"\n"}available={.status.availableReplicas}{"\n"}'
```

**Expected:** desired and available replicas become 2; UID remains the same.
The generation increases when the spec changes. After the controller observes
the update, observed generation catches up. Verify availability separately:
matching generations alone do not prove both Pods are available.

## 5. Troubleshooting exercise: configuration drift

**Disruptive:** scaling from two replicas to one removes a Pod and reduces
capacity. This is intentional only in the isolated lab namespace; never use
this command on a production or shared workload as an exercise.

```bash
kubectl --context kind-k8s-course-day-02 -n course-day-02 scale deployment/api-object-demo --replicas=1
kubectl --context kind-k8s-course-day-02 -n course-day-02 rollout status deployment/api-object-demo --timeout=120s
kubectl --context kind-k8s-course-day-02 -n course-day-02 get deployment api-object-demo
```

**Expected:** the live Deployment returns to one desired and available
replica, although the overlay still declares two. Record the mismatch.
Repeat the diff command from step 4, then, after checking the preview, reapply
the two-replica overlay and repeat the rollout and inspection commands.

**Expected after correction:** two replicas become available. Explain why the
Deployment controller did not independently read the local overlay and
restore the value, and why applying the overlay is a deliberate action.

## 6. Challenge and verification

Complete the [challenge](challenge.md). Verify your final desired and
available replica counts with:

```bash
kubectl --context kind-k8s-course-day-02 -n course-day-02 rollout status deployment/api-object-demo --timeout=120s
kubectl --context kind-k8s-course-day-02 -n course-day-02 get deployment,pods -o wide
```

**Expected:** the challenge overlay has three desired and available replicas.
If capacity is insufficient, inspect events and document the limitation rather
than assuming the API update failed.

## Troubleshooting guidance

- **Docker or cluster creation fails:** run `docker version` and `kind version`;
  verify the daemon, required version, registry access, and available capacity.
- **Wrong context or missing kubeconfig:** inspect `echo "$KUBECONFIG"` and
  `kubectl config get-contexts`. Stop if the Day 2 file or context is missing;
  never substitute a production context.
- **Diff returns greater than 1:** inspect the error, connection, manifest
  rendering, and API authorization. Server-side dry-run needs permissions;
  do not interpret an error as a valid diff.
- **Replica remains unavailable:** inspect
  `kubectl --context kind-k8s-course-day-02 -n course-day-02 describe deployment api-object-demo`
  and the affected Pod's events for scheduling or image-pull failures.
- **An update is rejected:** inspect API validation output. Some fields, such
  as a Deployment's selector, are immutable after creation; changing them
  requires a different migration strategy, not an indiscriminate delete.

## Cleanup

**Disruptive:** deleting the namespace removes all resources inside it;
deleting the named kind cluster removes the cluster and its data. Run these
only after checking the target is the isolated lab you created and no one
else needs it.

```bash
kubectl --context kind-k8s-course-day-02 get namespace course-day-02
kind get clusters
kubectl --context kind-k8s-course-day-02 delete namespace course-day-02 --wait=true
kind delete cluster --name k8s-course-day-02 --kubeconfig "$KUBECONFIG"
```

The dedicated kubeconfig file may remain. Inspect it before removing it
manually, and never delete a kubeconfig that contains other contexts.
