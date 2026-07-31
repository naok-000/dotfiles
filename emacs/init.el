;;; init.el --- Emacs configuration entry point -*- lexical-binding: t -*-

;; 30 rather than 29: my-modeline.el uses mode-line-format-right-align, which
;; is silently inert on 29 and would leave the whole right side unaligned.
(when (< emacs-major-version 30)
  (error "This configuration requires Emacs 30 or newer; you have version %s"
         emacs-major-version))

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

(require 'my-core)
(require 'my-completion)
(require 'my-dev)
(require 'my-theme)
(require 'my-ui)
(require 'my-modeline)                  ; before my-japanese: DDSKK prepends to
                                        ; mode-line-format unless already there
(require 'my-font)
(require 'my-japanese)
(require 'my-tools)
(require 'my-org)
(require 'my-org-research)

(unless noninteractive
  (require 'server)
  (unless (server-running-p)
    (server-start)))

(setq gc-cons-threshold
      (if (boundp 'my/initial-gc-threshold)
          my/initial-gc-threshold
        800000))

;;; init.el ends here
