---
name: emacs-font-verification
description: Measure the font GUI Emacs actually renders, through emacsclient against the running daemon. Use when changing or debugging Emacs fonts, faces, fontsets, or CJK fallback.
---

# Emacs Font Verification

Batch and terminal Emacs never reach the GUI font backend, so the font a glyph
really gets is measured in the running GUI daemon. On macOS that daemon is the
launchd job from `nix/modules/dev/emacs.nix`.

1. Confirm the GUI daemon is up:

   ```sh
   pgrep -fl 'Emacs.app.*daemon'
   ```

2. Check that Emacs sees the expected family:

   ```sh
   emacsclient --eval '(member "IBM Plex Sans JP" (font-family-list))'
   emacsclient --eval '(font-info "IBM Plex Sans JP")'
   ```

3. Load the changed files into the daemon (`~/.emacs.d` links to this
   repository's `emacs/`):

   ```sh
   emacsclient --eval '(load-file "~/.emacs.d/lisp/my-font.el")'
   ```

4. Measure the resolved font per glyph and face with `font-at` and
   `font-xlfd-name`:

   ```sh
   emacsclient --eval '(font-xlfd-name (font-at 0 nil "日") t)'
   emacsclient --eval '(font-xlfd-name (font-at 0 nil (propertize "日" '\''face '\''fixed-pitch)) t)'
   emacsclient --eval '(font-xlfd-name (font-at 0 nil (propertize "A" '\''face '\''variable-pitch)) t)'
   ```

   `face-attribute` reports the configured attributes, not the font a glyph
   ends up with; use it only as context.

5. For a mode, measure inside a displayed temporary buffer — `font-at` on a
   buffer position needs the buffer in a window:

   ```sh
   emacsclient --eval '
   (save-window-excursion
     (let ((buf (get-buffer-create " *font-test*")))
       (switch-to-buffer buf)
       (erase-buffer)
       (org-mode)
       (mixed-pitch-mode 1)
       (insert "日本語 /日本語/ A /A/ ~code日本語~")
       (font-lock-ensure)
       (list :org-ja (font-xlfd-name (font-at 1) t)
             :org-ja-emph (font-xlfd-name (font-at 6) t)
             :org-a (font-xlfd-name (font-at 10) t)
             :org-a-emph (font-xlfd-name (font-at 13) t)
             :org-code-ja (font-xlfd-name (font-at 22) t))))'
   ```

   A check that creates a frame wraps it in `unwind-protect` and deletes the
   frame before returning.

Report the exact XLFD strings `font-xlfd-name` returned.

## Gotchas

- `mixed-pitch-mode` remaps `default` to the `:family` of `variable-pitch`
  only; a fontset attached to `variable-pitch` does not carry over.
- `set-fontset-font` with `FONTSET` `nil` changes the selected frame's
  fontset; with `t`, the default fontset.
