# Contributing

Follow [AGENTS.md](AGENTS.md), the [roadmap](docs/course-roadmap.md), and the
existing Day 1 structure. Implement and review one day at a time.

- Use English and link primary upstream references.
- Keep prerequisites, version requirements, commands, expected results, and
  cleanup instructions explicit. Warn before disruptive operations.
- Isolate runnable lab assets from solutions. Avoid secrets and real
  infrastructure credentials.
- Add requests and limits and appropriate security controls to workload examples;
  explain exceptions. Distinguish Kubernetes behavior from tool-specific behavior.
- Validate Markdown, local links, YAML, current API compatibility, and commands
  with the available tooling. State any validation that could not be performed.
- Update the roadmap and main README when their status or structure changes.

Do not commit, push, change branches, delete existing files, or run destructive
infrastructure operations as part of automated agent work without the
permissions specified in [AGENTS.md](AGENTS.md).
