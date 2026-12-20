# Concepts: Pods and workload boundaries

## The Pod as a scheduling and sharing boundary

A Pod is the smallest Kubernetes deployable unit. Its containers are
co-scheduled on one node and share a network namespace, including the Pod IP,
loopback interface, and port space. Two containers cannot both bind the same
address and port in that network namespace. A container can use `localhost`
to reach a process listening in another container of the same Pod.

Each container has its own image filesystem and writable layer unless
additional volumes are mounted. Containers can share a volume by mounting the
same Pod volume; a volume mounted in only one container is not automatically
visible in another. Process namespaces are separate by default; optional
process namespace sharing changes that behavior. These boundaries are useful
but should not be treated as a strong multi-tenant security boundary.

```mermaid
flowchart LR
    subgraph POD["One Pod: shared IP, loopback and port space"]
        I["Regular init: write ready.txt, then exit"]
        W["web: HTTP server :8080"]
        D["inspector: HTTP client"]
        V[("emptyDir: shared content")]
        P[("emptyDir: inspector only")]
        I -->|writes| V
        W -->|reads| V
        D -->|reads| V
        D -->|writes| P
        D -->|127.0.0.1:8080| W
    end
    K["kubelet"] -->|HTTP readiness probe| W
```

The init container completes before either app container starts; the diagram
shows relationships, not simultaneous execution. The inspector is a regular
app container used as a companion in this lab, not a Kubernetes-native sidecar.

## Initialization, lifetime, and restarts

Regular init containers run sequentially and must succeed before application
containers start. An init failure can block the whole Pod. The lab uses an
`emptyDir` to pass a file from init to the web container. `emptyDir` survives
individual container restarts within the same Pod but is removed when that
Pod is removed from its node; it is not durable storage.

The kubelet can restart a failed container according to the Pod's restart
policy without changing the Pod UID. A Pod is scheduled only once; if a
workload controller replaces it, the replacement has a different UID and may
run on another node. Standalone Pods have no workload controller to recreate
them after deletion. Deployments or other suitable controllers are normally
used for production workloads.

Kubernetes-native sidecars are restartable init containers with their own
lifecycle behavior. A regular long-running companion under `containers`, like
the lab inspector, does not acquire native sidecar startup and termination
semantics merely because it runs beside another container. The companion also
shares the Pod's scheduling and lifecycle constraints; for example, a
long-running regular container can prevent a Job's Pod from completing.

## Readiness is not liveness

A readiness probe indicates whether a container is ready to serve traffic;
failure makes the Pod unready and does not by itself restart that container.
Liveness failures can cause a restart, while startup probes protect slow
initialization before liveness and readiness probing begins. Pod phase
`Running` does not mean all containers are Ready or that a request path works.

## Production scenario: sidecar works, application receives no traffic

An application and a proxy share a Pod. Both processes are running, but a
readiness endpoint was changed without updating the probe. Inspect Pod
conditions, per-container readiness and restart counts, and probe events.
Compare the configured path with an actual local request. Do not repair this
by blindly restarting containers: the same invalid probe can fail again.
Review the workload template and deploy a corrected revision through its
owning controller. The lab uses separately named standalone Pods to avoid
changing a running Pod's immutable probe configuration.

## References

- [Pods](https://kubernetes.io/docs/concepts/workloads/pods/)
- [Pod lifecycle](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/)
- [Init containers](https://kubernetes.io/docs/concepts/workloads/pods/init-containers/)
- [Sidecar containers](https://kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/)
- [Probes](https://kubernetes.io/docs/concepts/workloads/pods/probes/)
- [emptyDir](https://kubernetes.io/docs/concepts/storage/volumes/#emptydir)
