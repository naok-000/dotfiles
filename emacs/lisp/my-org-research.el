;;; my-org-research.el --- Org notes and citation workflow -*- lexical-binding: t -*-

(require 'my-org)

(defun my/org-notes-buffer-p ()
  "Return non-nil when the current buffer visits a note under `my/org-notes-directory'."
  (and buffer-file-name
       (file-in-directory-p (expand-file-name buffer-file-name)
                            (file-name-as-directory
                             (expand-file-name my/org-notes-directory)))))

(defun my/org-notes-ensure-metadata ()
  "Ensure manually created notes have an Org-roam ID and title."
  (when (my/org-notes-buffer-p)
    (require 'org-id)
    (save-excursion
      (save-restriction
        (widen)
        (let ((case-fold-search t))
          (unless (save-excursion
                    (goto-char (point-min))
                    (re-search-forward "^:ID:" nil t))
            (goto-char (point-min))
            (insert ":PROPERTIES:\n"
                    ":ID:       " (org-id-new) "\n"
                    ":END:\n\n"))
          (unless (save-excursion
                    (goto-char (point-min))
                    (re-search-forward "^#\\+title:" nil t))
            (goto-char (point-min))
            (when (and (looking-at-p ":PROPERTIES:")
                       (re-search-forward "^:END:[ \t]*$" nil t))
              (forward-line 1))
            (insert "#+title: " (file-name-base buffer-file-name) "\n\n")))))))

(defun my/org-notes-mode-setup ()
  "Add note metadata maintenance for buffers under `my/org-notes-directory'."
  (add-hook 'before-save-hook #'my/org-notes-ensure-metadata nil t))

(add-hook 'org-mode-hook #'my/org-notes-mode-setup)

(defun my/org-load-citar-org-roam ()
  "Load Citar, Org-roam, and their bridge for note commands."
  (require 'citar)
  (require 'org-roam)
  (require 'citar-org-roam)
  (citar-org-roam-mode 1))

(defun my/org-cite-insert ()
  "Insert an Org citation after loading the Citar processor."
  (interactive)
  (require 'org)
  (require 'citar)
  (require 'oc-citar nil t)
  (call-interactively #'org-cite-insert))

(defun my/citar-open-notes ()
  "Open notes for a citation after loading the research workflow."
  (interactive)
  (my/org-ensure-directories)
  (my/org-load-citar-org-roam)
  (call-interactively #'citar-open-notes))

(defun my/org-roam-node-find ()
  "Find or create an Org-roam note after loading Org-roam."
  (interactive)
  (my/org-ensure-directories)
  (require 'org-roam)
  (call-interactively #'org-roam-node-find))

(defun my/org-roam-node-insert ()
  "Insert an Org-roam note link after loading Org-roam."
  (interactive)
  (my/org-ensure-directories)
  (require 'org-roam)
  (call-interactively #'org-roam-node-insert))

;; Prefer binding package commands directly; keep my/ helpers for local workflow policy.
(keymap-set global-map "C-c b" #'my/org-cite-insert)
(keymap-set global-map "C-c n p" #'my/citar-open-notes)
(keymap-set global-map "C-c n f" #'my/org-roam-node-find)
(keymap-set global-map "C-c n i" #'my/org-roam-node-insert)
(keymap-set global-map "C-c n j" #'org-roam-dailies-capture-today)
(keymap-set global-map "C-c n u" #'org-roam-ui-mode)

(use-package citar
  :ensure t
  :commands (citar-open-notes citar-insert-preset)
  :bind (:map minibuffer-local-map
              ("M-b" . citar-insert-preset))
  :custom
  (citar-bibliography (list my/org-bibliography-file))
  (citar-file-open-functions '(("html" . citar-file-open-external)
                               (t . find-file)))
  :config
  (require 'oc-citar nil t))

(use-package org-roam
  :ensure t
  :commands (org-roam-node-find org-roam-node-insert)
  :custom
  (org-roam-directory (file-name-as-directory
                       (expand-file-name my/org-notes-directory)))
  (org-roam-completion-everywhere t)
  (org-roam-dailies-directory "Daily/")
  (org-roam-dailies-capture-templates
   '(("d" "daily" plain
      "%?"
      :target
      (file+head "%<%Y-%m-%d>.org"
                 "#+title: %<%Y-%m-%d>\n\n* 計画\n- 利用可能時間: \n- バッファ: \n\n* 時間割\n| 時間帯 | タスク | 見積 | 実績 | 結果 |\n|--------+--------+------+------+------|\n|        |        |      |      |      |\n\n* メモ\n\n* 振り返り\n- 計画との差: \n- 原因: \n- 次回の修正: \n")
      :unnarrowed t)))
  (org-roam-capture-templates
   `(("d" "default" plain "%?"
      :target (file+head "Inbox/%<%Y%m%d%H%M%S>-${slug}.org"
                         "#+title: ${title}\n")
      :unnarrowed t)
     ("p" "paper" plain
      ,(concat "* Pass 1: Screening\n"
               "** Category: \n"
               "** Context: \n"
               "** Correctness: \n"
               "** Contributions: \n"
               "** Clarity: \n"
               "** Decision: read / skip / later\n"
               "** Why: \n\n"
               "* Pass 2: Understanding\n"
               "** One-sentence summary: \n"
               "** Problem: \n"
               "** Method: \n"
               "** Evidence: \n"
               "** Limitations: \n"
               "** Questions: \n"
               "** Important figures/tables: \n"
               "** References to follow: \n\n"
               "* Pass 3: Deep Reading\n"
               "** Reconstructed argument: \n"
               "** Assumptions: \n"
               "** Hidden assumptions: \n"
               "** Weaknesses: \n"
               "** Missing references: \n"
               "** Ideas for my work: \n")
      :target (file+head "Paper/${citar-citekey}.org"
                         "#+title: ${note-title}\n#+filetags: :paper:\n")
      :unnarrowed t)))
  :config
  (org-roam-db-autosync-mode 1))

(use-package org-roam-ui
  :ensure t
  :commands (org-roam-ui-mode)
  :custom
  (org-roam-ui-sync-theme t)
  (org-roam-ui-follow t)
  (org-roam-ui-update-on-save t)
  (org-roam-ui-open-on-start t))

(use-package citar-org-roam
  :ensure t
  :after (citar org-roam)
  :custom
  (citar-org-roam-subdir "Paper")
  (citar-org-roam-capture-template-key "p")
  (citar-org-roam-note-title-template "${author editor} - ${title}")
  :config
  (citar-org-roam-mode 1))

(use-package orgo
  :vc (:url "https://github.com/naok-000/orgo" :rev :newest)
  :custom
  (orgo-directory my/org-notes-directory))

(provide 'my-org-research)

;;; my-org-research.el ends here
