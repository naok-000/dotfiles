;;; my-font.el --- Font and language settings -*- lexical-binding: t -*-

;; The same face as the terminal: UDEV Gothic is WezTerm's first choice in
;; wezterm/config/appearance.lua, JetBrains Mono for Latin and BIZ UDGothic
;; for Japanese, with Nerd Font glyphs.  BIZ UDPGothic is the proportional
;; member of the same family, so mixed-pitch Org buffers keep one set of
;; Japanese glyph forms.
;;
;; A point is 1/72 inch on macOS and 1/96 inch (at the 96 DPI Emacs assumes
;; under X and Wayland) on Linux, so the same :height draws a third larger on
;; Linux.  Sizes below are chosen to render alike: 160 on a Mac and 120 on
;; Linux are both 16 pixels.  Same reasoning as font_size in appearance.lua.
(defconst my-font-height (if (eq system-type 'darwin) 160 120))

(use-package fontaine
  :ensure t
  :custom
  (fontaine-presets
   `((regular
      :default-height ,my-font-height)
     (large
      :default-height ,(+ my-font-height 20))
     (prose
      :default-height ,(+ my-font-height 10)
      :variable-pitch-height 1.05
      :line-spacing 0.18)
     (t
      :default-family "UDEV Gothic 35NFLG"
      ;; UDEV Gothic ships Regular and Bold only.
      :default-weight regular
      :fixed-pitch-family "UDEV Gothic 35NFLG"
      :fixed-pitch-height 1.0
      :variable-pitch-family "BIZ UDPGothic"
      :variable-pitch-height 1.0
      :bold-weight bold
      :italic-slant italic
      ;; Fontaine falls back to this preset, so line spacing set here reaches
      ;; every preset.  Buffer-local values still win (my-org.el).
      :line-spacing 0.12)))
  :config
  (fontaine-set-preset 'regular))

(provide 'my-font)

;;; my-font.el ends here
