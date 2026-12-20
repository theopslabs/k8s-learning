# AGENTS.md

## Project Identity

Project: Kubernetes Engineering Course
Purpose: Build an advanced, practical, production-oriented Kubernetes learning repository.

## 1. General Rules

- All course content MUST be written in English.
- Target audience: Intermediate to Advanced DevOps and Platform Engineers.
- Prioritize technical accuracy, practical implementation, and production use cases.
- Avoid shallow explanations and unnecessary theoretical content.
- Use official Kubernetes documentation as the primary technical reference.
- Never invent commands, API behavior, or configuration options.

## 2. Development Workflow

Follow this workflow for every project task:

1. Project Discovery
2. Requirements Analysis
3. Architecture and Content Design
4. Documentation Structure
5. Implementation
6. Technical Validation
7. Review and Improvement

Do not skip planning for major structural changes.

## 3. Daily Learning Content

Every learning day MUST include:

- Learning objectives
- Prerequisites
- Detailed concept explanations
- Architecture diagrams where applicable
- Step-by-step hands-on labs
- Expected outputs
- Real-world engineering scenarios
- Troubleshooting exercises
- Daily challenge
- Knowledge assessment
- Completion checklist
- References

## 4. Technical Standards

- Use valid Kubernetes YAML manifests.
- Prefer declarative configuration.
- Include resource requests and limits where appropriate.
- Apply security best practices.
- Explain important configuration decisions.
- Include verification and cleanup commands in labs.
- Identify environment and Kubernetes version requirements.
- Avoid deprecated Kubernetes APIs.
- Clearly distinguish upstream Kubernetes features from vendor-specific implementations.

## 5. Documentation Standards

- Use Markdown.
- Use consistent headings and naming conventions.
- Use Mermaid for architecture and workflow diagrams.
- Include copy-paste-ready commands.
- Explain expected command output.
- Keep each learning day independently understandable.
- Link related lessons and prerequisites.

## 6. Hands-on Lab Standards

Every lab must specify:

1. Lab objectives
2. Environment requirements
3. Required files
4. Implementation steps
5. Verification steps
6. Expected results
7. Troubleshooting guidance
8. Cleanup procedure

Never assume learners have an existing production cluster.

## 7. Repository Management

- Keep modules organized by learning sequence.
- Avoid duplicate documentation.
- Keep examples reusable.
- Separate lab manifests, scripts, and solutions.
- Update the main README when course structure changes.
- Maintain a course progress tracker.

## 8. AI Agent Restrictions

- Do not commit changes.
- Do not push changes.
- Do not create or modify Git branches without explicit permission.
- Do not delete existing files without approval.
- Do not execute destructive infrastructure operations.
- Do not expose secrets, credentials, or sensitive configuration.
- Explain potentially disruptive commands before recommending execution.

## 9. Quality Assurance

Before completing a task:

- Validate Markdown formatting.
- Validate YAML syntax.
- Check Kubernetes API compatibility.
- Verify commands and manifests where possible.
- Check internal links.
- Ensure all required daily learning sections exist.
- Summarize created and modified files.

## 10. Implementation Strategy

Work incrementally:

- Complete one module at a time.
- Complete one learning day at a time.
- Do not generate all 60 days in one unreviewed batch.
- Wait for review before moving to major subsequent milestones.
- Maintain consistent technical depth throughout the course.

The goal is a high-quality, reproducible Kubernetes Engineering Course suitable for real-world DevOps and Platform Engineering practice.
