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

  (modus-themes-load-theme 'modus-operandi-tinted)

  ;; skk-vars.el derives skk-background-mode from frame-background-mode, falling
  ;; back to (cond ((and window-system (x-display-color-p)) ...) (t nil)) when
  ;; that is unset. With no graphical frame at daemon init it lands on nil, so
  ;; the four skk-cursor-*-color defaults that branch on it -- hiragana,
  ;; katakana, jisx0201, latin -- take their dark-theme values (pink, green,
  ;; thistle, gray) on top of this light theme. Setting frame-background-mode
  ;; here makes that independent of whether DDSKK happened to load inside a GUI
  ;; frame. It lives next to the theme because it must change if the theme is
  ;; ever switched to a dark modus variant. setopt rather than setq because the
  ;; defcustom's :set runs (mapc #'frame-set-background-mode (frame-list)).
  (setopt frame-background-mode 'light))

(provide 'my-theme)

;;; my-theme.el ends here
