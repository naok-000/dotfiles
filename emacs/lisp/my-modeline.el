;;; my-modeline.el --- Mode line -*- lexical-binding: t -*-

;; Segments carry no boxes or separators of their own and inherit their colours
;; from modus, so a tty frame renders the same construct as a GUI one.  The
;; vertical padding comes from the mode-line :box that spacious-padding sets in
;; my-ui.el.

(require 'nerd-icons)

;; DDSKK re-prepends this to (default-value 'mode-line-format) on every
;; skk-mode call unless the symbol is already memq in it (skk.el:568-574).
;; Placing it deliberately is the only way to keep it out of position 0.
(defvar skk-modeline-input-mode nil)

(defface my/mode-line-dim '((t :inherit shadow))
  "Face for secondary mode line segments.")

(defvar-local my/mode-line-state
    '(:eval
      (propertize (concat (if (file-remote-p default-directory) "@" "")
                          (cond (buffer-read-only "○")
                                ((buffer-modified-p) "●")
                                (t " ")))
                  'face 'my/mode-line-dim))
  "Remote, read-only and modified state, in one or two characters.")

(defvar-local my/mode-line-buffer-name
    '(:eval (propertize "%b" 'face (if (mode-line-window-selected-p)
                                       'mode-line-emphasis
                                     'my/mode-line-dim)))
  "Buffer name, emphasised only in the selected window.")

(defvar-local my/mode-line-position
    '(:eval (propertize "  %l:%C%n" 'face 'my/mode-line-dim))
  "Line, column and narrowing state.")

;; The icons are tinted through nerd-icons' own :face argument: it returns a
;; string that already carries the Symbols Nerd Font family as a face property,
;; which a propertize wrapper would lose to.
(defvar-local my/mode-line-vc
    '(:eval
      (when (and vc-mode (mode-line-window-selected-p))
        (concat "  "
                (nerd-icons-devicon "nf-dev-git_branch" :face 'my/mode-line-dim)
                " "
                (propertize (string-trim
                             (replace-regexp-in-string
                              "\\`[[:space:]]*[A-Za-z]+[-:@!?]" "" vc-mode))
                            'face 'my/mode-line-dim))))
  "Branch name, with the VC backend prefix stripped.")

(defvar-local my/mode-line-flymake
    '(:eval
      (when (and (bound-and-true-p flymake-mode) (mode-line-window-selected-p))
        (list "  " flymake-mode-line-counters)))
  "Flymake counters, without the mode's own label.")

(defvar-local my/mode-line-major-mode
    '(:eval
      (let ((icon (nerd-icons-icon-for-mode major-mode :face 'my/mode-line-dim)))
        (concat (if (stringp icon) (concat icon " ") "")
                (propertize (format-mode-line mode-name) 'face 'my/mode-line-dim))))
  "Major mode name, with its nerd-icons glyph.")

(dolist (construct '(my/mode-line-state my/mode-line-buffer-name
                     my/mode-line-position my/mode-line-vc
                     my/mode-line-flymake my/mode-line-major-mode))
  (put construct 'risky-local-variable t))

;; The stock mode-line-front-space and mode-line-end-spaces are omitted rather
;; than reused because they evaluate to "-" and "-%-" on tty, drawing rules
;; across both ends.  mode-line-process is kept: dropping it would silently lose
;; compilation, vterm and comint status.  mode-line-misc-info is where eglot
;; pushes itself, and global-mode-string shows in the tab bar (my-ui.el), so the
;; two do not duplicate.
(setq-default mode-line-format
              '("%e" " "
                my/mode-line-state
                " "
                skk-modeline-input-mode
                my/mode-line-buffer-name
                my/mode-line-position
                mode-line-format-right-align
                my/mode-line-flymake
                my/mode-line-vc
                "  "
                my/mode-line-major-mode
                mode-line-process
                mode-line-misc-info
                "  "))

(provide 'my-modeline)

;;; my-modeline.el ends here
