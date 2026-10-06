;;; my-modeline.el --- Mode line -*- lexical-binding: t -*-

;; Segments set no boxes or separators and inherit colours from modus, so tty
;; and GUI frames render the same construct.  Vertical padding comes from the
;; mode-line :box that spacious-padding sets (my-ui.el).

(require 'nerd-icons)

;; DDSKK prepends this to the default `mode-line-format' on every skk-mode call
;; unless the symbol is already in it; placing it below keeps it out of
;; position 0.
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

;; Tint icons through nerd-icons' :face argument: its string already carries
;; the Symbols Nerd Font family as a face property, which a propertize wrapper
;; would lose to.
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

;; mode-line-front-space and mode-line-end-spaces are omitted because they
;; evaluate to "-" and "-%-" on tty, drawing rules across both ends.
;; mode-line-process is kept for compilation and comint status.
;; mode-line-misc-info is where eglot pushes itself; global-mode-string is
;; shown in the tab bar (my-ui.el), so nothing is duplicated.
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
