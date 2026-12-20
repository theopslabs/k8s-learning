# Prerequisites

The audience is expected to be comfortable with Linux processes, containers,
DNS, HTTP, routing, TLS, YAML, shell commands, and version control. Familiarity
with deployment automation and incident response is useful.

## Days 1-5 tools

- A machine with Docker running, sufficient CPU, memory, and disk for two
  kind node containers, and registry access.
- `kind` v0.30.0 and the node image specified in the
  [environment guide](lab-environment.md).
- `kubectl` v1.33, v1.34, or v1.35. Kubernetes supports `kubectl` within one
  minor version of the API server; the lab uses Kubernetes v1.34.
- A POSIX-compatible shell with Bash for the inspection script.

Check `docker version`, `kind version`, and `kubectl version --client` before
starting. `docker version` should show both client and server information.
Consult the official [kubectl installation instructions](https://kubernetes.io/docs/tasks/tools/)
and [kind quick start](https://kind.sigs.k8s.io/docs/user/quick-start/) for
installation. Installation instructions vary by platform.

Later lessons may add Helm and other tools. Their exact versions and setup
will be specified in those lessons; Days 1-5 do not require Helm.

See the [version skew policy](https://kubernetes.io/releases/version-skew-policy/)
and [Day 1](../modules/01-kubernetes-fundamentals/day-01/README.md),
[Day 2](../modules/01-kubernetes-fundamentals/day-02/README.md),
[Day 3](../modules/01-kubernetes-fundamentals/day-03/README.md),
[Day 4](../modules/01-kubernetes-fundamentals/day-04/README.md), or
[Day 5](../modules/01-kubernetes-fundamentals/day-05/README.md).
