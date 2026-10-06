;;; my-org.el --- Org editing and task workflow -*- lexical-binding: t -*-

(require 'no-littering)

(defconst my/org-directory
  (expand-file-name "workspace/ghq/github.com/naok-000/life/org/" (getenv "HOME"))
  "Root directory for personal Org files.")

(defun my/org-file (path)
  "Return PATH expanded under `my/org-directory'."
  (expand-file-name path my/org-directory))

(defconst my/org-notes-directory
  (my/org-file "Notes/")
  "Root directory for personal Org notes.")

(defconst my/org-paper-notes-directory
  (my/org-file "Notes/Paper/")
  "Directory for paper notes.")

(defconst my/org-bibliography-file
  (my/org-file "Bibliography/references.bib")
  "BibTeX bibliography exported from Zotero Better BibTeX.")

(defun my/org-ensure-directories ()
  "Create the personal Org directory layout when needed."
  (dolist (dir (list my/org-directory
                     my/org-notes-directory
                     (my/org-file "Notes/Inbox/")
                     my/org-paper-notes-directory
                     (file-name-directory my/org-bibliography-file)))
    (make-directory dir t)))

(defun my/org-mode-setup ()
  "Set buffer-local Org editing preferences."
  (visual-line-mode 1)
  (org-indent-mode 1)
  (setq-local truncate-lines nil)
  (setq-local line-spacing 0.2)
  (setq-local word-wrap-by-category t)
  (face-remap-add-relative 'default :weight 'regular)
  ;; default is remapped a step up, so bold has to move too or the two land on
  ;; the same weight and emphasis disappears.
  (face-remap-add-relative 'bold :weight 'semibold))

(use-package olivetti
  :ensure t
  :hook
  (org-mode . olivetti-mode)
  :custom
  ;; Columns rather than a fraction of the window: prose wants a fixed measure,
  ;; and a fraction stretches the line past readability on a wide frame while
  ;; wasting a fifth of a narrow split.
  (olivetti-body-width 120))

;; :demand t loads org at daemon init instead of on first org-mode. That moves
;; org (0.32s measured) and ox-latex (0.18s, pulled in immediately by its own
;; :after org) off the first org-mode. It also makes org-persist's
;; (add-hook 'after-init-hook #'org-persist-load-all) actually fire, so the
;; 2.0 MB index under ~/.local/state/emacs/var/org/persist is read at startup
;; rather than lazily on first use -- deferred, org loads long after that hook
;; has run. Note that org.el itself does not require org-element at top level;
;; the registration arrives via ox-latex -> ox -> org-element -> org-persist,
;; so dropping the ox-latex block below would quietly take this with it.
(use-package org
  :ensure nil
  :demand t
  :bind
  (("C-c a" . org-agenda)
   ("C-c c" . org-capture)
   ("C-c l" . org-store-link))
  :hook (org-mode . my/org-mode-setup)
  :custom
  (org-directory my/org-directory)
  (org-agenda-files (list (my/org-file "inbox.org")
                          (my/org-file "tasks.org")
                          (my/org-file "projects.org")
                          (my/org-file "goals.org")))
  (org-agenda-span 'day)
  (org-agenda-start-on-weekday nil)
  (org-agenda-use-time-grid t)
  (org-agenda-time-grid '((daily today require-timed)
                          (800 1000 1200 1400 1600 1800 2000 2200)
                          "......"
                          "----------------"))
  (org-agenda-current-time-string "now ----------------")
  (org-todo-keywords '((sequence "TODO(t)" "NEXT(n)" "DOING(g)" "WAITING(w@/!)" "|"
                                 "DONE(d!)" "CANCELED(c@)")
                       (sequence "PROJECT(p)" "|" "DONE(d!)" "CANCELED(c@)")))
  (org-log-done 'time)
  (org-log-into-drawer t)
  (org-global-properties
   '(("Effort_ALL" . "0:05 0:10 0:15 0:25 0:30 0:45 1:00 1:30 2:00 3:00")))
  (org-columns-default-format
   "%50ITEM(Task) %TODO %3PRIORITY %10Effort(Effort){:} %10CLOCKSUM(Clock) %TAGS")
  (org-clock-into-drawer t)
  (org-clock-out-remove-zero-time-clocks t)
  (org-clock-persist t)
  (org-clock-persist-file (no-littering-expand-var-file-name "org-clock-save.el"))
  (org-auto-align-tags nil)
  (org-tags-column 0)
  (org-catch-invisible-edits 'show-and-error)
  (org-special-ctrl-a/e t)
  (org-insert-heading-respect-content t)
  (org-hide-emphasis-markers t)
  (org-pretty-entities-include-sub-superscripts nil)
  (org-use-sub-superscripts '{})
  (org-pretty-entities t)
  (org-agenda-tags-column 0)
  (org-ellipsis "...")
  (org-src-tab-acts-natively t)
  (org-src-fontify-natively t)
  (org-src-preserve-indentation t)
  (org-edit-src-content-indentation 0)
  (org-preview-latex-default-process 'dvisvgm)
  (org-cite-global-bibliography (list my/org-bibliography-file))
  (org-cite-insert-processor 'citar)
  (org-cite-follow-processor 'citar)
  (org-cite-activate-processor 'citar)
  :custom-face
  (org-document-title ((t (:height 1.35 :weight semibold))))
  (org-level-1 ((t (:weight semibold))))
  (org-level-2 ((t (:weight semibold))))
  (org-level-3 ((t (:weight semibold))))
  (org-block ((t (:inherit fixed-pitch))))
  (org-code ((t (:inherit fixed-pitch))))
  (org-verbatim ((t (:inherit fixed-pitch))))
  (org-table ((t (:inherit fixed-pitch))))
  :config
  (require 'org-clock)
  (require 'org-id)
  (org-clock-persistence-insinuate)
  (let* ((process (alist-get 'dvisvgm org-preview-latex-process-alist))
         (process (plist-put process :programs '("dvilualatex" "dvisvgm")))
         (process (plist-put process :message
                             "you need to install the programs: dvilualatex and dvisvgm."))
         (process (plist-put process :latex-compiler
                             '("dvilualatex -interaction nonstopmode -output-directory %o %f"))))
    (setf (alist-get 'dvisvgm org-preview-latex-process-alist) process))
  (setq org-format-latex-options
        (plist-put org-format-latex-options :scale 1.5))
  (setq org-capture-templates
        `(("i" "Inbox" entry
           (file ,(my/org-file "inbox.org"))
           "* TODO %?\n:PROPERTIES:\n:CREATED: %U\n:EFFORT: 0:30\n:END:\n")
          ("t" "Task" entry
           (file ,(my/org-file "tasks.org"))
           "* TODO %?\n:PROPERTIES:\n:CREATED: %U\n:EFFORT: 0:30\n:END:\n")
          ("p" "Project" entry
           (file ,(my/org-file "projects.org"))
           "* PROJECT %?\n:PROPERTIES:\n:CREATED: %U\n:AREA: \n:END:\n\n** NEXT \n:PROPERTIES:\n:EFFORT: 0:30\n:END:\n")))
  (setq org-agenda-custom-commands
        '(("d" "Daily agenda"
           ((agenda "" ((org-agenda-span 1)
                        (org-agenda-start-day nil)))
            (todo "NEXT")
            (todo "DOING")
            (todo "WAITING")))
          ("w" "Weekly review"
           ((todo "TODO")
            (todo "NEXT")
            (todo "DOING")
            (todo "WAITING")
            (todo "PROJECT")))))
  (setq org-refile-targets
        `((,(my/org-file "tasks.org") :maxlevel . 3)
          (,(my/org-file "projects.org") :maxlevel . 3)
          (,(my/org-file "goals.org") :maxlevel . 3))))

(use-package org-appear
  :ensure t
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-autoemphasis t)
  (org-appear-autolinks t)
  (org-appear-autosubmarkers t))

(use-package org-fragtog
  :ensure t
  :hook (org-mode . org-fragtog-mode))

(use-package mixed-pitch
  :ensure t
  :hook (org-mode . mixed-pitch-mode))

;; org-modern-hide-stars and org-modern-block-fringe are left unset because
;; org-modern disables both while org-indent-mode is on (org-modern.el:87,234),
;; and my/org-mode-setup enables it.
(use-package org-modern
  :ensure t
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda))
  :custom
  ;; Neither the fold indicators nor replacement bullets: the headline level is
  ;; already carried by org-level-N and org-indent-mode, so a glyph in front of
  ;; it is decoration competing with the text.
  (org-modern-star nil)
  ;; org-modern rules tables with pixel-width :box, which drifts against
  ;; mixed-pitch and the mixed-width glyphs of a Japanese table.
  (org-modern-table nil))

(use-package ox-latex
  :ensure nil
  :after org
  :custom
  (org-latex-compiler "lualatex")
  (org-latex-src-block-backend 'listings)
  (org-latex-listings-options
   '(("basicstyle" "\\ttfamily\\small")
     ("backgroundcolor" "\\color{gray!8}")
     ("breaklines" "true")
     ("frame" "single")
     ("rulecolor" "\\color{gray!40}")
     ("numbers" "left")
     ("numberstyle" "\\tiny\\color{gray}")
     ("tabsize" "2")
     ("showstringspaces" "false")
     ("columns" "fullflexible")
     ("keepspaces" "true")
     ("keywordstyle" "\\color{blue}\\bfseries")
     ("commentstyle" "\\color{gray}")
     ("stringstyle" "\\color{teal}")))
  (org-latex-pdf-process
   '("latexmk -f -pdf -%latex -interaction=nonstopmode -output-directory=%o %f"))
  :config
  (add-to-list
   'org-latex-classes
   '("ltjsarticle"
     "\\documentclass[11pt,a4paper]{ltjsarticle}"
     ("\\section{%s}" . "\\section*{%s}")
     ("\\subsection{%s}" . "\\subsection*{%s}")
     ("\\subsubsection{%s}" . "\\subsubsection*{%s}")))
  (add-to-list
   'org-latex-classes
   '("jlreq"
     "\\documentclass[lualatex,ja=standard,11pt,a4paper]{jlreq}"
     ("\\section{%s}" . "\\section*{%s}")
     ("\\subsection{%s}" . "\\subsection*{%s}")
     ("\\subsubsection{%s}" . "\\subsubsection*{%s}"))))

(provide 'my-org)

;;; my-org.el ends here
