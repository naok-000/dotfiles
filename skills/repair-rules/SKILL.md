---
name: repair-rules
description: Analyze an agent mistake where behavior diverged from the user's implicit intent, then repair the governing rule system with minimal durable changes. Use when the user says a mistake should not recur, asks to update rules after a failure, identifies a mismatch between documented rules and intended behavior, or wants to remove rule debt instead of merely adding another instruction.
---

# Repair Rules

Use this skill to prevent a repeated agent mistake by repairing the rule system, not by adding a reflexive patch.

## Workflow

1. Identify the mismatch.
   - State what the agent did.
   - State what the user expected.
   - Distinguish explicit instructions from implicit intent.
   - If the mismatch is unclear, ask one concise clarification before editing rules.

2. Find the root cause.
   - Inspect the relevant existing rules before proposing new ones.
   - Look for stale, misplaced, duplicated, contradictory, or overly broad rules.
   - Prefer causes in the rule system over ad hoc explanations such as "the agent forgot" or "one detail was missing."
   - Name the smallest mechanism that would have prevented the mistake.

3. Remove rule debt first.
   - Delete or move obsolete rules that made the wrong behavior seem locally reasonable.
   - Collapse duplicate rules into one source of truth.
   - Keep rule documents scoped to their role; do not mix execution rules, domain policy, background rationale, and user-facing navigation unless that is the documented purpose.
   - Prefer deleting or relocating misplaced rules over adding new constraints.

4. Add the least new rule needed.
   - Add a rule only when deletion, relocation, or clearer ownership is insufficient.
   - Make the rule action-oriented and testable.
   - Point to the source of truth instead of copying detailed policy into multiple files.
   - Avoid encoding the single incident too narrowly; write the general prevention mechanism.
   - Write rules as stable policy for future readers, not as references to the incident that triggered the change.
   - Use present-state wording for durable rules and knowledge; avoid wording that assumes a prior state, previous version, or triggering incident unless writing an incident log.

5. Be conservative with mechanical enforcement.
   - Add or change scripts only for stable invariants that should remain true independent of the triggering incident.
   - Do not add a linter/checker case just to prevent the exact mistake that happened once.
   - If the problem is misplaced content, fix the placement first; a checker is secondary and often unnecessary.

6. Validate and report.
   - Run any repository checks that apply to the edited rule files.
   - Review the diff for accidental policy duplication or scope creep.
   - Report the mismatch, root cause, debt removed, new or changed rule, and validation result.

## Heuristics

- A good rule reduces future judgment cost; a bad rule creates another place to remember.
- A durable rule should make sense to someone who has not seen the conversation that created it.
- If a rule file already contains content outside its intended scope, fix that existing debt while updating the rule.
- If the same policy appears in two places, choose one owner and replace the other with a pointer.
- If the proposed fix depends on a prior state, previous version, regression, or specific incident, rewrite it as context-independent policy or do not make it a rule.
- If the user says "why did this happen?", analyze before editing.
- If the user says "make sure this does not happen again", perform the workflow end to end.

## Output Shape

When the user asks for analysis only, answer with:

- mismatch
- root cause
- recommended rule repair
- risks or tradeoffs

When the user asks to update rules, implement the change and then summarize:

- what changed
- what debt was removed
- what validation passed or could not be run
