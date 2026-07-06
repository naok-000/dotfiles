;;; init.el --- Emacs configuration entry point -*- lexical-binding: t -*-

(when (< emacs-major-version 29)
  (error "This configuration requires Emacs 29 or newer; you have version %s"
         emacs-major-version))

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

(require 'my-core)
(require 'my-completion)
(require 'my-dev)
(require 'my-theme)
(require 'my-ui)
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
