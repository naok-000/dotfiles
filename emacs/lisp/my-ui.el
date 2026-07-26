;;; my-ui.el --- Interface defaults -*- lexical-binding: t -*-

(setopt line-number-mode t
        column-number-mode t
        x-underline-at-descent-line nil
        switch-to-buffer-obey-display-actions t
        show-trailing-whitespace nil
        indicate-buffer-boundaries nil)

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
  (tab-bar-history-mode 1)
  (set-face-attribute 'tab-bar nil
                      :inherit 'default
                      :box nil)
  (set-face-attribute 'tab-bar-tab nil
                      :inherit 'mode-line
                      :box nil
                      :weight 'semibold)
  (set-face-attribute 'tab-bar-tab-inactive nil
                      :inherit 'mode-line-inactive
                      :box nil
                      :weight 'regular))

(provide 'my-ui)

;;; my-ui.el ends here
