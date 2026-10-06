;;; my-japanese.el --- Japanese input and shell environment -*- lexical-binding: t -*-

;; Language setup resets default-input-method, so it must precede DDSKK.
(set-language-environment "Japanese")
(prefer-coding-system 'utf-8)

(use-package exec-path-from-shell
  :ensure t
  ;; window-system is nil at daemon init; without the `daemonp' branch the
  ;; daemon keeps launchd's bare PATH and cannot find LSP servers or rg.
  :if (or (daemonp) (memq window-system '(mac ns x pgtk)))
  :config
  (exec-path-from-shell-initialize))

(defvar my/skk-directory
  (expand-file-name "~/.local/skk/"))

(defvar my/skk-user-dictionary
  (expand-file-name "skk-jisyo.utf8" my/skk-directory))

;; skkeleton's user dictionary, read but never written by DDSKK: each editor
;; rewrites its own dictionary wholesale, so sharing one file loses words (see
;; nix/modules/dev/skk.nix).  Words registered in Neovim appear here on the
;; next dictionary load, i.e. after a daemon restart.
(defvar my/skk-skkeleton-dictionary
  (cons (expand-file-name "skk-jisyo.skkeleton.utf8" my/skk-directory) 'utf-8))

;; UTF-8, not upstream's EUC: nix/modules/dev/skk.nix converts every dictionary
;; at build time because the JIS X 0213 files are euc-jis-2004, which
;; skkeleton cannot decode.
(defvar my/skk-global-dictionaries
  (mapcar
   (lambda (file) (cons (expand-file-name file my/skk-directory) 'utf-8))
   '("SKK-JISYO.L"
     "SKK-JISYO.itaiji"
     "SKK-JISYO.itaiji.JIS3_4"
     "SKK-JISYO.JIS2"
     "SKK-JISYO.JIS2004"
     "SKK-JISYO.JIS3_4"
     "SKK-JISYO.law"
     "SKK-JISYO.mazegaki"
     "SKK-JISYO.geo"
     "SKK-JISYO.station"
     "SKK-JISYO.zipcode"
     "SKK-JISYO.office.zipcode"
     "SKK-JISYO.china_taiwan"
     "SKK-JISYO.okinawa"
     "SKK-JISYO.edict"
     "SKK-JISYO.propernoun"
     "SKK-JISYO.jinmei"
     "SKK-JISYO.fullname"
     "SKK-JISYO.assoc")))

(defconst my/skk-rom-kana-rule-list
  '(("," nil "，")
    ("." nil "．")
    ("!" nil "！")
    ("?" nil "？")
    (":" nil "：")
    ("(" nil "（")
    (")" nil "）")
    ("[" nil "「")
    ("]" nil "」")
    ("{" nil "｛")
    ("}" nil "｝")
    ("<" nil "＜")
    (">" nil "＞")
    ("=" nil "＝")
    ("+" nil "＋")
    ("*" nil "＊")
    ("/" nil "／")
    ("\\" nil "＼")
    ("|" nil "｜")
    ("@" nil "＠")
    ("#" nil "＃")
    ("$" nil "＄")
    ("%" nil "％")
    ("&" nil "＆")
    ("~" nil "～"))
  "Additional DDSKK romanization rules for Japanese punctuation and symbols.")

(declare-function skk-latin-mode-on "skk")
(declare-function skk-mode "skk" (&optional arg))

(defun my/skk-latin-mode ()
  "Enable DDSKK in Latin mode for Japanese-friendly text buffers."
  (unless (or (minibufferp) buffer-read-only)
    (skk-mode 1)
    (skk-latin-mode-on)))

(use-package ddskk
  :ensure t
  :commands (skk-mode)
  :bind (("C-x C-j" . skk-mode))
  :hook ((text-mode . my/skk-latin-mode)
         (org-mode . my/skk-latin-mode))
  :custom
  (default-input-method "japanese-skk")
  (skk-user-directory my/skk-directory)
  (skk-jisyo my/skk-user-dictionary)
  (skk-backup-jisyo (concat my/skk-user-dictionary ".BAK"))
  (skk-jisyo-code 'utf-8)
  (skk-large-jisyo (car my/skk-global-dictionaries))
  (skk-extra-jisyo-file-list (cdr my/skk-global-dictionaries))
  (skk-kutouten-type 'en)
  (skk-save-jisyo-instantly t)
  (skk-sticky-key ";"))

(with-eval-after-load 'skk
  (setq-default skk-kutouten-type 'en)
  (setopt skk-rom-kana-rule-list
          (append my/skk-rom-kana-rule-list skk-rom-kana-rule-list))

  ;; LIMIT 0 means linear search.  skk-extra-jisyo-file-list is not used
  ;; because skk-search-extra-jisyo-files hardcodes LIMIT 10000 (binary
  ;; search), and skkeleton sorts with JavaScript's localeCompare rather than
  ;; the codepoint order binary search assumes; where the two disagree the
  ;; search silently finds nothing.  The file is tens of kilobytes, so a linear
  ;; scan is free.
  ;;
  ;; Placed right after the personal dictionary so these candidates rank with
  ;; the user's own words instead of behind SKK-JISYO.L.
  (let* ((entry '(skk-search-jisyo-file my/skk-skkeleton-dictionary 0 t))
         (personal '(skk-search-jisyo-file skk-jisyo 0 t)))
    (unless (member entry skk-search-prog-list)
      (let ((progs (mapcan (lambda (prog)
                             (if (equal prog personal)
                                 (list prog entry)
                               (list prog)))
                           skk-search-prog-list)))
        (setopt skk-search-prog-list
                (if (member entry progs)
                    progs
                  ;; Personal-dictionary entry missing from the default list:
                  ;; append rather than drop the dictionary.
                  (append progs (list entry))))))))

;; DDSKK's autoloads run (ccc-setup) on after-init-hook only when
;; window-system is set, which it is not in a daemon.  ccc then never
;; initialises, ccc-default-cursor-color stays nil, and every input-mode cursor
;; colour change is a no-op.
;;
;; after-make-frame-functions rather than server-after-make-frame-hook: the
;; latter runs after server-execute has visited the client's files, whose
;; major-mode hooks (my/skk-latin-mode, hence skk-cursor-set) need ccc already
;; set up.  It also covers frames made outside the server.
;;
;; ccc-setup is idempotent, and its own hook entry added while this hook runs
;; is harmless.  The skk-use-color-cursor setq is insurance: DDSKK only ever
;; disables it and never re-enables, so a tty `emacsclient -t' frame loading
;; skk first would break colours for the daemon's lifetime.
(declare-function ccc-setup "ccc")

(defun my/skk-setup-color-cursor (&optional frame)
  "Run the ccc setup a daemon start skips, once FRAME can show colours."
  (when (display-graphic-p frame)
    (setq skk-use-color-cursor t)
    (with-selected-frame (or frame (selected-frame))
      (ccc-setup))))

(when (daemonp)
  (add-hook 'after-make-frame-functions #'my/skk-setup-color-cursor))

;; Ghostty, WezTerm, and Herdr render ambiguous-width characters as one cell.
(setopt cjk-ambiguous-chars-are-wide nil)

(provide 'my-japanese)

;;; my-japanese.el ends here
