# Lab environment and safety

Days 1-5 use kind v0.30.0 with its published Kubernetes v1.34.0 node image.
The image is pinned by digest in the lab so that the tag cannot silently
select a different image. This is a fixed teaching baseline, not a claim that
the release is currently supported or appropriate for production. Review the
[Kubernetes release and support information](https://kubernetes.io/releases/)
before choosing production versions.

The example creates one control-plane node and one worker node as containers
on the local Docker host. It is not highly available, and its networking and
failure domains differ from a managed or multi-machine production cluster.

## Isolation rules

- Use a local Docker host you are authorized to use. Do not use a production
  or shared cluster for these exercises.
- Use the dedicated kubeconfig and cluster name in the lab. Stop if either
  already exists; do not overwrite or reuse another person's environment.
- Confirm each `kubectl` command uses its day's dedicated kubeconfig and
  context. Day 1 uses `kind-k8s-course` and namespace `course-day-01`;
  Day 2 uses `kind-k8s-course-day-02` and namespace `course-day-02`;
  Day 3 uses `kind-k8s-course-day-03` and namespace `course-day-03`;
  Day 4 uses `kind-k8s-course-day-04` and namespace `course-day-04`;
  Day 5 uses `kind-k8s-course-day-05` and namespace `course-day-05`.
  The commands set the context explicitly.
- Cluster creation pulls images and creates Docker containers. Cleanup removes
  the lab namespace or the named kind cluster and its data; inspect the target
  and obtain authorization before running it.
- Never put credentials or sensitive production configuration in lab files.

See the [Day 1 lab](../modules/01-kubernetes-fundamentals/day-01/hands-on-lab.md),
the [Day 2 lab](../modules/01-kubernetes-fundamentals/day-02/hands-on-lab.md),
the [Day 3 lab](../modules/01-kubernetes-fundamentals/day-03/hands-on-lab.md),
the [Day 4 lab](../modules/01-kubernetes-fundamentals/day-04/hands-on-lab.md),
the [Day 5 lab](../modules/01-kubernetes-fundamentals/day-05/hands-on-lab.md),
and the [kind v0.30.0 image release](https://github.com/kubernetes-sigs/kind/releases/tag/v0.30.0).
