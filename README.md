# Kubernetes Engineering Course

A 12-week, 60-day engineering curriculum for intermediate and advanced DevOps
and platform engineers. It emphasizes Kubernetes operations, failure analysis,
security, and production trade-offs through hands-on practice.

## Start here

1. Review the [prerequisites](docs/prerequisites.md).
2. Read the [lab environment and safety guide](docs/lab-environment.md).
3. Follow the [course roadmap and progress tracker](docs/course-roadmap.md).
4. Start [Day 1: Cluster architecture and reconciliation](modules/01-kubernetes-fundamentals/day-01/README.md),
   then continue with [Day 2: API objects and declarative configuration](modules/01-kubernetes-fundamentals/day-02/README.md)
   and [Day 3: Pods and workload boundaries](modules/01-kubernetes-fundamentals/day-03/README.md).
   Continue with [Day 4: Namespaces, selectors, and ownership](modules/01-kubernetes-fundamentals/day-04/README.md)
   and [Day 5: Operations and the Week 1 assessment](modules/01-kubernetes-fundamentals/day-05/README.md).
5. Use the [assessment guide](docs/assessment-guide.md) to review your work.

The roadmap describes planned material, not 60 completed lessons. Days 1-5
are implemented. Further days will be added sequentially after review.

## Repository layout

```text
docs/          Roadmap, prerequisites, environment, and assessment guidance
modules/       Sequential modules and self-contained daily lessons
projects/      Reserved for integrated projects
assessments/   Weekly and course-wide assessments
scripts/       Reserved for reusable course-wide automation
```

Each day owns its lesson, lab assets, challenge, and solution. The lab uses a
local, isolated kind cluster, not a production cluster. Helm and other tools
are introduced where they are needed rather than assumed in the first lesson.
Read [CONTRIBUTING.md](CONTRIBUTING.md) and [AGENTS.md](AGENTS.md) before
contributing.
