;;; my-tools.el --- Tools and navigation -*- lexical-binding: t -*-

(use-package vterm
  :ensure t
  :commands (vterm)
  :bind (("C-c v" . my/vterm-project)))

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
  :mode ("\\.md\\'" . markdown-mode))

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

(defun my/vterm-project ()
  "Open vterm in the current project root."
  (interactive)
  (let* ((project (project-current nil))
         (default-directory (if project
                                (project-root project)
                              default-directory)))
    (vterm)))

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

(use-package project
  :ensure nil
  :bind
  (("C-c p p" . project-switch-project)
   ("C-c p a" . project-remember-projects-under)
   ("C-c p f" . project-find-file)
   ("C-c p s" . project-find-regexp)
   ("C-c p d" . project-dired)
   ("C-c p b" . project-switch-to-buffer)
   ("C-c p e" . project-eshell)
   ("C-c p c" . project-compile)
   ("C-c p k" . project-kill-buffers)
   ("C-c p g" . my/ghq-dired))
  :custom
  (project-switch-commands
   '((project-find-file "Find file")
     (project-find-regexp "Search")
     (project-dired "Dired")
     (project-eshell "Eshell")
     (project-compile "Compile")
     (project-switch-to-buffer "Buffer")
     (project-kill-buffers "Kill buffers"))))

(provide 'my-tools)

;;; my-tools.el ends here
