# Week 1 assessment: Kubernetes fundamentals

Complete [Day 5](../../modules/01-kubernetes-fundamentals/day-05/README.md)
first. Use sanitized evidence from its isolated lab and challenge. Do not
include kubeconfigs, tokens, credentials, or sensitive logs. This assessment
tests understanding and observable outcomes, not a particular command sequence.

## Scoring and safety

The assessment is worth 100 points: knowledge 40, practical evidence 40, and
incident response 20. A recommended passing score is 80, with all safety
requirements met and practical evidence actually demonstrated.

For each 8-point item, award 8 for a correct, complete answer or evidence;
4 for a partially correct answer; and 0 for missing or incorrect work. For
each 5-point item, award 5 for complete reasoning, 2 for partial reasoning,
and 0 for missing or unsafe reasoning. If the lab could not be run, document
the blocker; the practical items remain unverified rather than passed.

Safety requirements: use the isolated lab context and namespace, do not
perform exercises on production or shared infrastructure, explain disruptive
actions, and do not expose secrets. Any safety failure must be corrected and
the affected practical work repeated before passing.

## A. Knowledge: 40 points

Answer each question for 8 points.

1. Trace a Deployment from API submission through controllers, scheduling,
   and container startup. Identify the usual cluster backing store.
2. Contrast Deployment `spec` and `status`. What starts a Deployment rollout,
   and who reapplies a changed local manifest?
3. What do containers within a Pod share? Does a readiness failure itself
   restart the container?
4. How does a Service select Pods, and which objects own those Pods?
5. Explain `kubectl diff` exit statuses 0, 1, and greater than 1. What happens
   to an object's UID if it is deleted and recreated with the same name?

## B. Practical evidence: 40 points

Provide evidence for each item for 8 points.

1. The dedicated Day 5 context and namespace were confirmed before changes;
   include the target names, not kubeconfig contents.
2. The baseline had two available replicas, ready Service endpoints, and a
   successful in-cluster HTTP response.
3. The failed rollout was diagnosed using Deployment status and the new Pod's
   HTTP 404 readiness-probe evidence, not only a timeout or exit code.
4. Rollback and base reapplication were followed by verification of replicas,
   ready endpoints, and HTTP response.
5. The reviewed challenge overlay changed the Pod template, completed a new
   rollout, and retained ready endpoints and a successful request.

## C. Incident response: 20 points

For the stalled rollout, answer each item for 5 points.

1. Separate the observed symptoms from the demonstrated root cause.
2. Describe how you would choose and authorize a recovery target, including
   at least one risk of rollback.
3. State the workload and traffic evidence required to declare recovery.
4. Explain how to prevent the deployment source from reintroducing the bad
   probe and why rollback may not undo all external effects.

Compare your work with the
[suggested solutions](../../modules/01-kubernetes-fundamentals/day-05/solutions/README.md)
only after attempting the assessment.
