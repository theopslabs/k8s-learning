#!/usr/bin/env bash
set -euo pipefail

context=kind-k8s-course
namespace=course-day-01

if [[ "${KUBECONFIG:-}" != "$HOME/.kube/k8s-course-day-01" ]]; then
  echo "Set KUBECONFIG to \$HOME/.kube/k8s-course-day-01 first." >&2
  exit 1
fi

kubectl --context "$context" cluster-info
kubectl --context "$context" get nodes -o wide
kubectl --context "$context" -n kube-system get pods -o wide

existing_namespace=$(kubectl --context "$context" get namespace "$namespace" --ignore-not-found -o name)
if [[ "$existing_namespace" == "namespace/$namespace" ]]; then
  kubectl --context "$context" -n "$namespace" get deployments,replicasets,pods -o wide
else
  echo "Namespace $namespace is not present; apply the lab manifests first."
fi
