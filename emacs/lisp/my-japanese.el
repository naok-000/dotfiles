;;; my-japanese.el --- Japanese input and shell environment -*- lexical-binding: t -*-

;; Language setup resets default-input-method, so it must precede DDSKK.
(set-language-environment "Japanese")
(prefer-coding-system 'utf-8)

(use-package exec-path-from-shell
  :ensure t
  ;; window-system is nil at daemon init, so the old guard skipped
  ;; exec-path-from-shell-initialize entirely and the daemon would keep
  ;; launchd's bare /usr/bin:/bin:/usr/sbin:/sbin PATH, breaking every
  ;; external tool (LSP servers, rg).
  :if (or (daemonp) (memq window-system '(mac ns x pgtk)))
  :config
  (exec-path-from-shell-initialize))

(defvar my/skk-directory
  (expand-file-name "~/.local/skk/"))

(defvar my/skk-user-dictionary
  (expand-file-name "skk-jisyo.utf8" my/skk-directory))

;; skkeleton's user dictionary, which DDSKK reads but never writes. Both
;; editors rewrite their user dictionary wholesale on every registration, so
;; they get a file each -- see nix/modules/dev/skk.nix for why sharing one
;; loses words. Reading it back is what keeps words registered in Neovim
;; reachable from Emacs; they appear on the next dictionary load, so a running
;; daemon picks them up when it is restarted.
(defvar my/skk-skkeleton-dictionary
  (cons (expand-file-name "skk-jisyo.skkeleton.utf8" my/skk-directory) 'utf-8))

;; UTF-8, not the EUC upstream ships: nix/modules/dev/skk.nix converts every
;; dictionary at build time, because the JIS X 0213 files (JIS3_4 and friends,
;; which hold ① ❶ ㋐ and the rest) are euc-jis-2004 rather than euc-jp and
;; skkeleton cannot decode that at all.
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

  ;; Search skkeleton's user dictionary as well, so words registered in Neovim
  ;; can be converted here. Read-only -- DDSKK never writes it.
  ;;
  ;; LIMIT 0 means linear search. skk-extra-jisyo-file-list would have been the
  ;; obvious home for this, but skk-search-extra-jisyo-files hardcodes LIMIT
  ;; 10000, i.e. binary search, and skkeleton sorts its output with
  ;; JavaScript's localeCompare rather than the codepoint order DDSKK's binary
  ;; search assumes. Where the two collations disagree the search lands in the
  ;; wrong window and silently finds nothing. DDSKK documents the way out --
  ;; "if the dictionary is not sorted, LIMIT must be 0" -- and the file is tens
  ;; of kilobytes, so scanning all of it costs nothing.
  ;;
  ;; Inserted right after the personal dictionary so these candidates rank
  ;; alongside the user's own words instead of behind SKK-JISYO.L.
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
                  ;; Upstream changed the default; fall back to the end rather
                  ;; than dropping the dictionary.
                  (append progs (list entry))))))))

;; DDSKK's autoloads register (when window-system (ccc-setup)) on
;; after-init-hook (skk.el:5336). window-system is nil in a daemon, so ccc
;; never initialises: ccc-default-cursor-color stays nil and both
;; skk-cursor-set-1 and skk-cursor-off-1 are wrapped in
;; (when ccc-default-cursor-color ...), making every input-mode cursor colour
;; change a no-op.
;;
;; after-make-frame-functions rather than server-after-make-frame-hook, because
;; it has to run before any buffer turns skk-mode on. server creates the client
;; frame (server.el:1429) and only then calls server-execute (:1456), which
;; visits the client's files -- running their major-mode hooks, so
;; my/skk-latin-mode and in turn skk-cursor-set -- as the first thing it does
;; (:1487); server-after-make-frame-hook is not reached until :1528. Hooking
;; frame creation instead means ccc is ready first, so `emacsclient -c FILE'
;; buffers get their colour on the spot and no replay over buffer-list is
;; needed. It also covers frames made outside the server.
;;
;; ccc-setup is idempotent (add-hook dedups; the three colour defaults are set
;; with or) and installs ccc-setup-new-frame on this same hook, which is safe:
;; add-hook rebinds the symbol while run-hook-with-args walks the old list, and
;; ccc-setup has already handled the frame in hand. The skk-use-color-cursor
;; setq is insurance: DDSKK only ever disables it (skk-adjust-user-option,
;; skk-cursor-set) and has no re-enable path, so a tty emacsclient -t frame
;; loading skk first would otherwise break colours for the daemon's lifetime.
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
