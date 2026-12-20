# Daily challenge: repair Service selection

## Scenario

An application has two Ready Pods, but a newly created Service has no backend
addresses. Its selector uses a tier label that does not match the Pods.

## Task

Complete the [lab](hands-on-lab.md) through the troubleshooting exercise.
Create a Kustomize overlay that references the
[broken Service overlay](lab/overlays/broken/kustomization.yaml) and changes
the `broken-catalog` Service selector to `app: catalog` and `tier: backend`.
Keep the Service name and namespace unchanged; do not alter the Deployment.

1. Render your overlay locally and inspect the resulting Service selector.
2. Apply it only to the isolated Day 4 cluster. **Changing a Service selector
   changes traffic routing**; never perform this exercise on a shared or
   production Service.
3. Verify that both Pods match the selector and that all EndpointSlices for
   `broken-catalog` eventually contain ready backend addresses.
4. Make an in-cluster HTTP request through the repaired Service and compare
   its result with the healthy `catalog` Service.

Use relative paths appropriate to your overlay's directory. If you need a
working example, see the [suggested overlay](solutions/fix-selector/kustomization.yaml)
and [solutions](solutions/README.md).

## Deliverable

Record the original and corrected selectors, matching Pod names and labels,
EndpointSlice evidence, and HTTP result. Explain why this correction affects
selection but does not make the Service the owner of the Pods.
