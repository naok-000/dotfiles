;;; my-tools.el --- Tools and navigation -*- lexical-binding: t -*-

;; `download', not the default `ask': the compile option needs zig.  The
;; module sits outside package-user-dir so a MELPA upgrade cannot replace it
;; while loaded.  C-x m follows ghostel's README and Prelude (C-x m -> eshell).
(use-package ghostel
  :ensure t
  :bind (("C-x m" . ghostel)
         :map ghostel-semi-char-mode-map
         ;; The shell would only get forward-i-search, unused under bindkey -e.
         ("C-s" . consult-line))
  :custom
  (ghostel-module-auto-install 'download)
  (ghostel-module-directory
   (expand-file-name "ghostel/" no-littering-var-directory)))

(use-package agent-shell
  :ensure t
  :bind (("C-c A" . agent-shell)
         ("C-c C-a" . agent-shell-openai-start-codex))
  :custom
  (agent-shell-openai-authentication
   (agent-shell-openai-make-authentication :login t)
   (agent-shell-session-strategy 'prompt)
   (agent-shell-session-restore-verbosity 'full))
  :config
  (setopt agent-shell-openai-codex-environment
          (agent-shell-make-environment-variables :inherit-env t)))

(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . markdown-mode)
  :hook ((markdown-mode . visual-line-mode)
         ;; mixed-pitch rather than variable-pitch: code spans, blocks and
         ;; tables have to stay monospaced to keep their alignment.
         (markdown-mode . mixed-pitch-mode)))

(use-package magit
  :ensure t
  :bind (("C-x g" . magit-status)))

;; git-commit carries no autoload cookie upstream, on purpose: autoloading it
;; would immediately pull in magit-git/magit-mode/magit-process, so the library
;; only ever loads because something else loaded magit. With magit deferred to
;; its :bind, nothing does -- and git spawning `emacsclient` as $EDITOR
;; (nix/modules/shell/zsh.nix) then leaves COMMIT_EDITMSG in fundamental-mode,
;; with no text-mode-hook and so no `my/skk-latin-mode'. Demanding it costs
;; about a second, paid once when the launchd daemon starts, and gives every
;; commit-message buffer text-mode plus C-c C-c / C-c C-k.
(use-package git-commit
  :ensure magit
  :demand t)

;; :demand because :hook alone defers the package until magit refreshes, which
;; would leave global-diff-hl-mode in :config unrun.
(use-package diff-hl
  :ensure t
  :demand t
  :hook ((magit-pre-refresh . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh))
  :custom
  (diff-hl-draw-borders nil)
  :config
  (global-diff-hl-mode 1))

(use-package pulsar
  :ensure t
  :config
  (pulsar-global-mode 1))

(use-package dired
  :ensure nil
  :hook ((dired-mode . dired-hide-details-mode)
         (dired-mode . hl-line-mode))
  :custom
  (dired-recursive-copies 'always)
  (dired-recursive-deletes 'always)
  (delete-by-moving-to-trash t)
  (dired-dwim-target t))

(use-package nerd-icons-dired
  :ensure t
  :after (dired nerd-icons)
  :hook (dired-mode . nerd-icons-dired-mode))

(defun my/ghq-dired ()
  "ghq のリポジトリを選んで，ルートを Dired で開く．"
  (interactive)
  (let* ((repos (split-string
                 (shell-command-to-string "ghq list -p")
                 "\n"
                 t))
         (repo (completing-read "Repo: " repos nil t)))
    (dired repo)))

(global-set-key (kbd "C-c g") #'my/ghq-dired)

;; The built-in project-prefix-map on C-x p already covers everything a C-c p
;; prefix would rebind, so only the commands missing from it are added here.
;; ghostel-project is bound here, not in ghostel's :bind: a :map on a keymap
;; not yet defined is deferred until that package loads, i.e. first use.
(use-package project
  :ensure nil
  :bind (:map project-prefix-map
              ("a" . project-remember-projects-under)
              ("m" . ghostel-project))
  :config
  (add-to-list 'project-switch-commands '(ghostel-project "Ghostel") t))

(provide 'my-tools)

;;; my-tools.el ends here
