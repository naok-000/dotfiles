---
name: repair-rules
description: Analyze an agent mistake where behavior diverged from the user's implicit intent, then repair the governing rule system with minimal durable changes. Use when the user wants an agent mistake not to recur, points out a gap between documented rules and intended behavior, or wants rule debt removed.
---

# Repair Rules

An agent mistake that could recur is a defect in the rule system. Repair the
system that made the wrong behavior look reasonable; a new rule is the last
resort.

"Why did this happen?" asks for analysis: do steps 1–2, then report the
mismatch, the root cause, the recommended repair and its risks or tradeoffs,
with the rules left as they are. "Make sure this does not happen again" asks
for the whole workflow.

## Workflow

1. **Mismatch.** State what the agent did and what the user expected, marking
   which expectations were explicit instructions and which were implicit
   intent. If you cannot state both, ask one concise clarifying question
   before going on.

2. **Root cause.** Read every rule that governed the behavior before proposing
   anything. Name the cause as a defect in the rule system (a stale,
   misplaced, duplicated, contradictory or overly broad rule) and the smallest
   mechanism that would have prevented the mistake. "The agent forgot" and
   "one detail was missing" name no defect; keep looking.

3. **Rule debt.** Pay debt down before adding anything:
   - Delete or move the rules that made the wrong behavior locally reasonable.
   - Give each policy one owner, and replace every other copy with a pointer
     to it.
   - Return each rule document to its role (execution rules, domain policy,
     background rationale or user-facing navigation). Content outside that
     role moves out, including debt that predates this mistake.

4. **Least new rule.** Add a rule only when step 3 leaves the mechanism from
   step 2 still missing. The rule is:
   - action-oriented and testable;
   - general: it states the prevention mechanism, wider than the one incident;
   - durable: present-state policy that makes sense to a reader who never saw
     this conversation. A fix that only makes sense relative to a prior state,
     a previous version or the incident is rewritten as context-independent
     policy or left out;
   - a pointer to the source of truth wherever the detailed policy already
     lives elsewhere.

   It has to reduce future judgment cost; a rule that is only one more place
   to remember is new debt.

5. **Mechanical enforcement.** A script or checker is for a stable invariant
   that should hold whatever triggered this repair. Misplaced content is fixed
   by moving it, and a mistake that happened once by steps 3–4.

6. **Validate and report.** Run the repository checks that apply to the edited
   files, and review the diff for duplicated policy and scope creep. Report
   the mismatch, the root cause, the debt removed, the rule added or changed,
   and which validation passed or could not be run.
