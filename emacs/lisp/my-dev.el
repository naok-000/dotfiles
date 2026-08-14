;;; my-dev.el --- Programming: tree-sitter, eglot -*- lexical-binding: t -*-

(require 'my-core)

;;; Tree-sitter (built-in treesit)
;; Nix provisions grammars here; my/treesit-install-all uses the same location
;; on hosts without Nix, keeping generated libraries out of this repository.
(add-to-list 'treesit-extra-load-path
             (my/xdg-emacs-directory "XDG_DATA_HOME" "~/.local/share"
                                     "tree-sitter/"))

(setopt treesit-font-lock-level 4)

(use-package nix-ts-mode
  :ensure t
  :commands (nix-ts-mode))

(defun my/treesit-register-extra-file-modes ()
  "Register file names that need repository-specific tree-sitter handling."
  (when (treesit-ready-p 'dockerfile t)
    (add-to-list 'auto-mode-alist
                 '("\\.[Dd]ockerfile\\'" . dockerfile-ts-mode)))
  (unless (treesit-ready-p 'gomod t)
    (add-to-list 'auto-mode-alist
                 '("/go\\.mod\\'" . fundamental-mode))))

(use-package treesit-auto
  :ensure t
  :custom
  (treesit-auto-install nil)
  (treesit-auto-langs
   '(python c cpp bash json toml rust go gomod lua yaml dockerfile nix))
  :config
  (treesit-auto-add-to-auto-mode-alist)
  (my/treesit-register-extra-file-modes)
  (global-treesit-auto-mode 1))

(defun my/treesit-install-all ()
  "Install the configured tree-sitter grammars under the XDG data directory."
  (interactive)
  (unless (treesit-available-p)
    (user-error "This Emacs was built without tree-sitter support"))
  ;; treesit-auto delegates to `treesit-install-language-grammar', whose
  ;; default destination is relative to `user-emacs-directory'.  Rebinding it
  ;; prevents a ~/.emacs.d symlink from putting generated libraries in Git.
  (let ((user-emacs-directory
         (my/xdg-emacs-directory "XDG_DATA_HOME" "~/.local/share" "")))
    (treesit-auto-install-all))
  (treesit-auto-add-to-auto-mode-alist)
  (my/treesit-register-extra-file-modes))

;; Deliberate tiering: modes without an eglot hook below (c/c++, go, bash,
;; yaml, dockerfile) get tree-sitter highlighting only, because their
;; language servers are not provisioned in nix/home/packages.nix.
;;; LSP (built-in eglot); servers are provided by nix (see
;;; nix/home/packages.nix, languageToolPackages).
(use-package eglot
  :ensure nil
  :hook ((python-base-mode
          lua-ts-mode
          tex-mode
          html-mode
          css-base-mode
          js-json-mode
          json-ts-mode
          toml-ts-mode
          nix-ts-mode
          rust-ts-mode)
         . eglot-ensure)
  :bind (:map eglot-mode-map
              ("C-c l r" . eglot-rename)
              ("C-c l a" . eglot-code-actions)
              ("C-c l f" . eglot-format))
  :custom
  (eglot-autoshutdown t)
  :config
  (add-to-list 'eglot-server-programs '(nix-ts-mode . ("nil")))
  (add-to-list 'eglot-server-programs '(toml-ts-mode . ("taplo" "lsp" "stdio"))))

(add-hook 'prog-mode-hook #'electric-pair-local-mode)

(provide 'my-dev)

;;; my-dev.el ends here
