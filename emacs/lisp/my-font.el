;;; my-font.el --- Font and language settings -*- lexical-binding: t -*-

(defconst my/font-family "Meroit HB"
  "Font family for every face, monospaced text and prose alike.")

;; A point is 1/72 inch on macOS and 1/96 inch (at the 96 DPI Emacs assumes
;; under Wayland) on Linux, so the same :height draws a third larger on Linux.
;; 160 on a Mac is 16 pixels and 105 on Linux is 14: Meroit's advance is half
;; an em, and 14 keeps it a whole 7 pixels where 15 would leave a gap after
;; every character.  Same reasoning as font_size in
;; wezterm/config/appearance.lua.
(defconst my/font-height (if (eq system-type 'darwin) 160 105))

(use-package fontaine
  :ensure t
  :custom
  (fontaine-presets
   `((regular
      :default-height ,my/font-height)
     (large
      :default-height ,(+ my/font-height 20))
     (prose
      :default-height ,(+ my/font-height 10)
      :line-spacing 0.18)
     (t
      :default-family ,my/font-family
      :default-weight regular
      :fixed-pitch-family ,my/font-family
      :fixed-pitch-height 1.0
      ;; Fontaine falls back to "Sans" without a family here.
      :variable-pitch-family ,my/font-family
      :variable-pitch-height 1.0
      :bold-weight bold
      :italic-slant italic
      :line-spacing 0.12)))
  :config
  (fontaine-set-preset 'regular))

(provide 'my-font)

;;; my-font.el ends here
