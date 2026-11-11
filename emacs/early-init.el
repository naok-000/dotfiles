;;; early-init.el --- Basic settings for quick startup -*- lexical-binding: t -*-

(setq my/initial-gc-threshold gc-cons-threshold)
(setq gc-cons-threshold 10000000)
(setq load-prefer-newer t)
(setq package-enable-at-startup nil)

(when (fboundp 'startup-redirect-eln-cache)
  (startup-redirect-eln-cache
   (expand-file-name "emacs/eln-cache/"
                     (or (getenv "XDG_STATE_HOME") "~/.local/state/"))))

;; DDSKK emits unresolved-function warnings during async native compilation.
(add-to-list 'warning-suppress-types '(native-compiler))

;; Japanese comes from DDSKK, so the pgtk build stays off the system input
;; method: while fcitx5 is attached it takes C-SPC as its trigger key before
;; set-mark-command sees it.  Here because the initial frame's connection is
;; made before init.el loads.
(setq pgtk-use-im-context-on-new-connection nil)

(setq frame-resize-pixelwise t)
(menu-bar-mode -1)
(tool-bar-mode -1)
;; The frame parameters repeat the modes above: daemon-created GUI frames would
;; otherwise bring the toolkit bars back.
(setq default-frame-alist '((menu-bar-lines . 0)
                            (tool-bar-lines . 0)
                            (vertical-scroll-bars . nil)
                            (horizontal-scroll-bars . nil)

                            ;; Set before the theme activates to avoid a flash of
                            ;; color.  Must track modus-operandi-tinted.
                            (background-color . "#fbf7f0")
                            (foreground-color . "#000000")

                            (ns-transparent-titlebar . t)
                            ;; Otherwise the titlebar text follows the macOS
                            ;; appearance: white-on-cream in dark mode.
                            (ns-appearance . light)))
