;;; my-dev.el --- Programming: tree-sitter, eglot -*- lexical-binding: t -*-

(require 'my-core)

;;; Tree-sitter (built-in treesit)
;; Grammars are provisioned by nix (see nix/modules/dev/emacs.nix) into
;; ~/.local/share/emacs/tree-sitter/; no auto-install machinery here.
(add-to-list 'treesit-extra-load-path
             (my/xdg-emacs-directory "XDG_DATA_HOME" "~/.local/share"
                                     "tree-sitter/"))

(setopt treesit-font-lock-level 4)

;; Prefer built-in tree-sitter modes where a classic mode already owns
;; the file extension.
(setopt major-mode-remap-alist
        '((python-mode . python-ts-mode)
          (c-mode . c-ts-mode)
          (c++-mode . c++-ts-mode)
          (c-or-c++-mode . c-or-c++-ts-mode)
          (sh-mode . bash-ts-mode)
          (js-json-mode . json-ts-mode)
          (conf-toml-mode . toml-ts-mode)))

;; File associations Emacs does not provide out of the box.
;; Deliberate tiering: modes without an eglot hook below (c/c++, go, bash,
;; yaml, dockerfile) get tree-sitter highlighting only, because their
;; language servers are not provisioned in nix/home/packages.nix.
(dolist (assoc '(("\\.rs\\'" . rust-ts-mode)
                 ("\\.go\\'" . go-ts-mode)
                 ("/go\\.mod\\'" . go-mod-ts-mode)
                 ("\\.lua\\'" . lua-ts-mode)
                 ("\\.ya?ml\\'" . yaml-ts-mode)
                 ("\\(?:Dockerfile\\(?:\\..*\\)?\\|\\.[Dd]ockerfile\\)\\'"
                  . dockerfile-ts-mode)))
  (add-to-list 'auto-mode-alist assoc))

(use-package nix-ts-mode
  :ensure t
  :mode "\\.nix\\'")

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
  ;; Modes missing from the built-in `eglot-server-programs'.
  (add-to-list 'eglot-server-programs '(nix-ts-mode . ("nil")))
  (add-to-list 'eglot-server-programs '(toml-ts-mode . ("taplo" "lsp" "stdio"))))

(add-hook 'prog-mode-hook #'electric-pair-local-mode)

(provide 'my-dev)

;;; my-dev.el ends here
