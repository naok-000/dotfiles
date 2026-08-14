;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;   Basic settings for quick startup and convenience
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Startup speed, annoyance suppression
(setq my/initial-gc-threshold gc-cons-threshold)
(setq gc-cons-threshold 10000000)
(setq load-prefer-newer t)
(setq package-enable-at-startup nil)

(when (fboundp 'startup-redirect-eln-cache)
  (startup-redirect-eln-cache
   (expand-file-name "emacs/eln-cache/"
                     (or (getenv "XDG_STATE_HOME") "~/.local/state/"))))

;; DDSKK emits noisy unresolved-function warnings during async native compilation.
(add-to-list 'warning-suppress-types '(native-compiler))

(setq frame-resize-pixelwise t)
(menu-bar-mode -1)
(tool-bar-mode -1)
;; Keep the mode state and frame parameters aligned so daemon-created GUI
;; frames cannot restore toolkit-provided bars.
(setq default-frame-alist '((menu-bar-lines . 0)
                            (tool-bar-lines . 0)
                            (vertical-scroll-bars . nil)
                            (horizontal-scroll-bars . nil)

                            ;; Set here rather than left to the theme so there is
                            ;; no flash of color before it activates.  Must track
                            ;; nix/theme/modus-operandi-tinted.nix.
                            (background-color . "#fbf7f0")
                            (foreground-color . "#000000")

                            (ns-transparent-titlebar . t)
                            ;; Without this the titlebar text follows the macOS
                            ;; system appearance, giving white-on-cream when that
                            ;; is dark.
                            (ns-appearance . light)))
