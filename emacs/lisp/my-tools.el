;;; my-tools.el --- Tools and navigation -*- lexical-binding: t -*-

;; `download', not the default `ask': the compile option needs zig.  The module
;; sits outside package-user-dir so a MELPA upgrade cannot replace it while
;; loaded.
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

(defun my/markdown-completion-setup ()
  "Complete file paths, such as link targets, in Markdown buffers."
  (add-hook 'completion-at-point-functions #'cape-file nil t))

;; Emacs's image loader cannot open TRAMP file names, so markdown-mode's inline
;; images fail on remote files unless the contents are passed as data.
(defun my/create-image-read-remote (create file &optional type data-p &rest props)
  "Call CREATE with the contents of FILE when FILE is remote."
  (if (and (not data-p) (file-remote-p file))
      (apply create
             (with-temp-buffer
               (set-buffer-multibyte nil)
               (insert-file-contents-literally file)
               (buffer-string))
             type t props)
    (apply create file type data-p props)))

(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . markdown-mode)
  :hook ((markdown-mode . visual-line-mode)
         (markdown-mode . my/markdown-completion-setup))
  :config
  (advice-add 'create-image :around #'my/create-image-read-remote))

;; Display-only: wrapping the source would split rows for real renderers.
(use-package markdown-table-wrap
  :ensure t
  :after markdown-mode
  :hook (markdown-mode . markdown-table-wrap-pretty-mode)
  :bind (:map markdown-mode-map
         ("C-c C-x C-k" . markdown-table-wrap-pretty-toggle))
  :custom
  (markdown-table-wrap-pretty-default-on-major-modes '(markdown-mode)))

(use-package magit
  :ensure t
  :bind (("C-x g" . magit-status)))

;; git-commit has no autoload cookie upstream (autoloading it would pull in
;; magit-git, magit-mode and magit-process), so it loads only as a side effect
;; of loading magit.  With magit deferred to its :bind, a COMMIT_EDITMSG opened
;; by git via emacsclient ($EDITOR, nix/modules/shell/zsh.nix) stays in
;; fundamental-mode: no text-mode-hook, so no `my/skk-latin-mode'.  Demanding
;; it costs about a second, paid once at daemon start.
(use-package git-commit
  :ensure magit
  :demand t)

;; :demand because :hook alone defers loading until magit refreshes, leaving
;; global-diff-hl-mode in :config unrun.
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
  "Pick a ghq repository and open its root in Dired."
  (interactive)
  (let* ((repos (split-string
                 (shell-command-to-string "ghq list -p")
                 "\n"
                 t))
         (repo (completing-read "Repo: " repos nil t)))
    (dired repo)))

(global-set-key (kbd "C-c g") #'my/ghq-dired)

;; Only commands missing from the built-in C-x p map are added; a separate C-c p
;; prefix would duplicate it.  ghostel-project is bound here, not in ghostel's
;; :bind: a :map on a not-yet-defined keymap defers until the package loads.
(use-package project
  :ensure nil
  :bind (:map project-prefix-map
              ("a" . project-remember-projects-under)
              ("m" . ghostel-project))
  :config
  (add-to-list 'project-switch-commands '(ghostel-project "Ghostel") t))

(provide 'my-tools)

;;; my-tools.el ends here
