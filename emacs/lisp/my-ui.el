;;; my-ui.el --- Interface defaults -*- lexical-binding: t -*-

(setopt switch-to-buffer-obey-display-actions t)

(setopt mouse-wheel-tilt-scroll t
        mouse-wheel-flip-direction t)

(setopt use-dialog-box nil
        use-file-dialog nil
        inhibit-startup-screen t)

;; display-graphic-p is nil at daemon init; client frames are still graphical.
(when (or (daemonp) (display-graphic-p))
  (context-menu-mode 1))

(blink-cursor-mode -1)
(pixel-scroll-precision-mode 1)
(xterm-mouse-mode 1)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(setopt display-line-numbers-width 3)
(setq-default truncate-lines t)

(use-package hl-line
  :ensure nil
  :hook ((text-mode prog-mode conf-mode) . hl-line-mode)
  :custom-face
  (hl-line ((t (:inherit highlight :extend t)))))

(use-package tab-bar
  :ensure nil
  :custom
  (tab-bar-show 1)
  (tab-bar-new-button-show nil)
  (tab-bar-close-button-show nil)
  (tab-bar-tab-hints nil)
  (tab-bar-auto-width nil)
  (tab-bar-format
   '(tab-bar-format-tabs
     tab-bar-separator
     tab-bar-format-align-right
     tab-bar-format-global))
  :config
  (tab-bar-mode 1)
  (tab-bar-history-mode 1))

(use-package spacious-padding
  :ensure t
  :custom
  (spacious-padding-widths
   '( :internal-border-width 18
      :header-line-width 4
      :mode-line-width 6
      :tab-width 4
      :right-divider-width 24
      :scroll-bar-width 8
      :fringe-width 10))
  ;; Pinned to the default: enabling it separates the mode line with an overline
  ;; instead of a background, and tty frames cannot draw one, so they would be
  ;; left with no visible mode line.  A background band plus :box degrades
  ;; cleanly, since tty simply ignores the :box.
  (spacious-padding-subtle-frame-lines nil)
  :config
  ;; spacious-padding-set-faces reads (face-background 'default) from the
  ;; selected frame, and the daemon's initial frame is a terminal one answering
  ;; "unspecified-bg", which would poison the fringe and :box colours.  Once
  ;; enabled it tracks later frames on after-make-frame-functions itself.
  (defun my/spacious-padding-enable (&optional frame)
    (when (display-graphic-p frame)
      (remove-hook 'after-make-frame-functions #'my/spacious-padding-enable)
      (with-selected-frame (or frame (selected-frame))
        (spacious-padding-mode 1))))
  (if (display-graphic-p)
      (spacious-padding-mode 1)
    (add-hook 'after-make-frame-functions #'my/spacious-padding-enable)))

;; spacious-padding paints vertical-border with bg-main, which is the intent on
;; GUI frames but erases the only window separator a tty frame has -- it gets no
;; window divider.  Two subtleties force the exact shape of this: it must be an
;; override spec rather than custom-set-faces, because spacious-padding enables
;; a theme of its own after the user theme and so wins the theme ordering; and
;; the colours must be reset to unspecified before :inherit, which otherwise
;; supplies nothing over the explicit ones spacious-padding already set.
(face-spec-set 'vertical-border
               '((((type tty))
                  :foreground unspecified :background unspecified
                  :inherit shadow))
               'face-override-spec)

(provide 'my-ui)

;;; my-ui.el ends here
