;;; my-japanese.el --- Japanese input and shell environment -*- lexical-binding: t -*-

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

(defvar my/skk-global-dictionaries
  (mapcar
   (lambda (file) (cons (expand-file-name file my/skk-directory) 'euc-jp))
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
     "SKK-JISYO.fullname")))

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
          (append my/skk-rom-kana-rule-list skk-rom-kana-rule-list)))

(set-language-environment "Japanese")
(prefer-coding-system 'utf-8)

(provide 'my-japanese)

;;; my-japanese.el ends here
