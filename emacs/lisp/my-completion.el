;;; my-completion.el --- Minibuffer and completion settings -*- lexical-binding: t -*-

;; Nothing here configures the stock *Completions* buffer: vertico replaces it
;; in the minibuffer and corfu replaces it in-buffer, so those options never
;; reach a display.
(setopt enable-recursive-minibuffers t)
(setopt completion-cycle-threshold 1)
(setopt tab-always-indent 'complete)

(use-package which-key
  :ensure t
  :config
  (which-key-mode))

(use-package consult
  :ensure t
  :bind (("C-x b" . consult-buffer)
         ("M-y" . consult-yank-pop)
         ("M-g i" . consult-imenu)
         ("M-s l" . consult-line)
         ("M-s r" . consult-ripgrep))
  :custom
  ;; Without this the source narrowing that consult-buffer is built around has
  ;; no key to reach it.
  (consult-narrow-key "<")
  ;; consult-xref is autoloaded, so pointing xref here still leaves consult
  ;; itself deferred until something actually lists references.
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref))

(use-package vertico
  :ensure t
  :init
  (vertico-mode))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :ensure t
  :init
  (marginalia-mode))

(use-package corfu
  :ensure t
  :custom
  (corfu-auto t)
  (corfu-cycle t)
  :init
  (global-corfu-mode))

;; Emacs 30 cannot draw child frames in terminal frames (tty-child-frames
;; is Emacs 31+), so corfu's popup needs this fallback there.  It checks
;; `display-graphic-p' at runtime and defers to plain corfu on GUI frames,
;; so it is safe to enable globally even with a mixed GUI/tty daemon.
(use-package corfu-terminal
  :ensure t
  :after corfu
  :config
  (corfu-terminal-mode 1))

(use-package nerd-icons
  :ensure t)

(use-package nerd-icons-completion
  :ensure t
  :after (marginalia nerd-icons)
  :config
  (nerd-icons-completion-mode 1)
  (add-hook 'marginalia-mode-hook #'nerd-icons-completion-marginalia-setup))

(use-package nerd-icons-corfu
  :ensure t
  :after (corfu nerd-icons)
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

(provide 'my-completion)

;;; my-completion.el ends here
