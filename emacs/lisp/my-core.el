;;; my-core.el --- Core Emacs defaults -*- lexical-binding: t -*-

(defun my/xdg-emacs-directory (environment-variable fallback-name child)
  "Return CHILD under ~/.local or XDG Emacs data for ENVIRONMENT-VARIABLE."
  (file-name-as-directory
   (expand-file-name child
                     (expand-file-name
                      "emacs/"
                      (or (getenv environment-variable) fallback-name)))))

(defun my/ensure-directory (directory)
  "Create DIRECTORY when needed, then return it."
  (unless (file-directory-p directory)
    (make-directory directory t))
  directory)

(setq package-user-dir
      (my/ensure-directory
       (my/xdg-emacs-directory "XDG_DATA_HOME" "~/.local/share" "elpa/")))

(require 'package)

(add-to-list 'package-archives
             '("melpa" . "https://melpa.org/packages/")
             t)

;; `package-refresh-contents' stays out of init: startup would then hang on
;; the network and the archives' state.  Run it by hand before installing a
;; new package or when a tarball comes back `Not found'.
(package-initialize)

(use-package no-littering
  :ensure t
  :init
  (setq no-littering-etc-directory
        (my/ensure-directory
         (my/xdg-emacs-directory "XDG_CONFIG_HOME" "~/.config" "etc/")))
  (setq no-littering-var-directory
        (my/ensure-directory
         (my/xdg-emacs-directory "XDG_STATE_HOME" "~/.local/state" "var/"))))

(setq custom-file (expand-file-name "custom.el" no-littering-etc-directory))
(load custom-file 'noerror)

(setopt initial-major-mode 'fundamental-mode)
(setopt sentence-end-double-space nil)

;; GUI and tty clients share the daemon; recursive edits must not lock out
;; input from the other terminal.
(setopt multiple-terminals-merge-keyboards t)

(let ((state-directory
       (my/xdg-emacs-directory "XDG_STATE_HOME" "~/.local/state" "")))
  (setq backup-directory-alist
        `(("." . ,(my/ensure-directory
                   (expand-file-name "backups/" state-directory)))))
  (setq auto-save-file-name-transforms
        `((".*" ,(my/ensure-directory
                  (expand-file-name "auto-save/" state-directory))
           t)))
  (setq auto-save-list-file-prefix
        (expand-file-name
         ".saves-"
         (my/ensure-directory
          (expand-file-name "auto-save-list/" state-directory)))))

;; Auto-saving a remote buffer queries the remote file's modes, which
;; blocks Emacs whenever the TRAMP connection stalls.
(setopt remote-file-name-inhibit-auto-save t)

(use-package tramp
  :ensure nil
  :defer t
  :custom
  ;; ~/.ssh/config shares connections (nix/modules/shell/ssh.nix); TRAMP's
  ;; own options would override it with a master that dies with the
  ;; connection.
  (tramp-use-connection-share nil)
  :config
  ;; Start async processes (rg, git, language servers) with ssh directly,
  ;; skipping the remote shell setup TRAMP otherwise runs for each one.
  (connection-local-set-profile-variables
   'my/tramp-direct-async-process '((tramp-direct-async-process . t)))
  (connection-local-set-profiles
   '(:application tramp :protocol "ssh") 'my/tramp-direct-async-process))

(setq version-control t
      kept-new-versions 5
      kept-old-versions 1
      delete-old-versions t
      create-lockfiles nil)

(setopt auto-revert-avoid-polling t)
(setopt auto-revert-interval 5)
;; Periodic VC checks access TRAMP even when auto-revert-remote-files is nil.
(setopt auto-revert-check-vc-info nil)
(global-auto-revert-mode)

(savehist-mode)

(delete-selection-mode 1)

(electric-pair-mode 1)

(use-package recentf
  :ensure nil
  :custom
  (recentf-max-saved-items 200)
  (recentf-max-menu-items 20)
  :config
  (recentf-mode 1))

(windmove-default-keybindings 'control)

(provide 'my-core)

;;; my-core.el ends here
