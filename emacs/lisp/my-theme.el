;;; my-theme.el --- Theme configuration -*- lexical-binding: t -*-

(use-package emacs
  :ensure nil
  :init
  (require-theme 'modus-themes)
  :config
  (setopt modus-themes-bold-constructs t
          modus-themes-italic-constructs t
          modus-themes-mixed-fonts t
          modus-themes-variable-pitch-ui nil
          modus-themes-prompts '(bold)
          modus-themes-headings
          '((1 . (variable-pitch 1.0))
            (2 . (variable-pitch 1.0))
            (3 . (variable-pitch 1.0))
            (agenda-date . (1.15))
            (agenda-structure . (variable-pitch light 1.20))
            (t . (1.0))))

  ;; Flatten the mode line and tab bar through palette overrides, not
  ;; set-face-attribute: spacious-padding reapplies its own faces on
  ;; enable-theme-functions and after-make-frame-functions and would undo the
  ;; latter.  Only assignments change; colours stay as
  ;; nix/theme/modus-operandi-tinted.nix defines them.
  (setopt modus-themes-common-palette-overrides
          '((border-mode-line-active unspecified)
            (border-mode-line-inactive unspecified)
            (bg-mode-line-active bg-dim)
            (fg-mode-line-active fg-main)
            (bg-mode-line-inactive bg-dim)
            (fg-mode-line-inactive fg-dim)
            (bg-tab-bar bg-main)
            (bg-tab-current bg-dim)
            (bg-tab-other bg-main)
            ;; modus tints the fringe darker than the buffer, which reads as a
            ;; band once spacious-padding widens it; olivetti-fringe inherits
            ;; the same value in every Org buffer.
            (fringe bg-main)))

  (modus-themes-load-theme 'modus-operandi-tinted)

  ;; DDSKK derives skk-background-mode from frame-background-mode, falling back
  ;; to a window-system check.  With no graphical frame at daemon init that
  ;; yields nil, and the skk-cursor-*-color defaults take their dark-theme
  ;; values on this light theme.  Kept beside the theme because it must change
  ;; with it.  setopt, not setq: the defcustom's :set updates existing frames.
  (setopt frame-background-mode 'light))

(provide 'my-theme)

;;; my-theme.el ends here
