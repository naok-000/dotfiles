# AGENTS.md

## Communication

Talk with the user in Japanese.

## Principles

- Keep the repository clean.
  - After implementing, check that the change sits naturally in the repository.
    - A good implementation looks, on a second read, as if it had always been there.
    - Every change has such a form.
  - If something feels off, a better solution exists. Revisit the design. If it is still complicated, question whether the approach fits the goal at all, and revisit your assumptions.
- Follow the open/closed principle.
  - Before adding or changing something, check that the change follows it.
    - If it doesn't, the current code is likely at fault. Refactor first.
  - After implementing, check that the code still satisfies it.
    - If it doesn't, there is likely a better design.

## Smells

When you notice any of these, stop and revisit your assumptions.

- The approach is complex for what it achieves.
  - Look for something simpler, and check that the method hasn't become the goal. A simple goal rarely needs a complex solution.
- One fix or feature means a large diff, the same edit in several places, or edits scattered across the codebase.
  - The design is likely wrong. Refactor before making the change.
- Something feels off, but you leave it alone for fear of breaking things.
  - It turns into debt. Maintain the code continuously to keep it clean.

## Checks

After every change, run the following to make sure nothing is broken.

- Every change: `nix flake check`
- `emacs/`: `emacs --batch -l emacs/init.el`
- `nvim/`: `XDG_CONFIG_HOME="$PWD" nvim --headless "+qa"` from the repository root

