
;;; my-font.el --- Font and language settings -*- lexical-binding: t -*-

(use-package fontaine
  :ensure t
  :custom
  (fontaine-presets
   '((regular
      :default-height 160)
     (large
      :default-height 180)
     (prose
      :default-height 170
      :default-weight regular
      :variable-pitch-height 1.05
      :line-spacing 0.18)
     (t
      :default-family "Sarasa Mono J"
      :default-weight light
      :fixed-pitch-family "Sarasa Mono J"
      :fixed-pitch-height 1.0
      ;; The installed proportional fonts, Inter and Atkinson Hyperlegible, have
      ;; no Japanese coverage: mixed-pitch Org buffers would drop 日本語 onto
      ;; Sarasa Fixed CL, mixing Chinese glyph forms and monospace into a
      ;; proportional run.  Sarasa UI J is the proportional member of the same
      ;; superfamily as the fixed-pitch font above.
      :variable-pitch-family "Sarasa UI J"
      :variable-pitch-height 1.0
      :bold-weight regular
      :italic-slant italic
      ;; Fontaine falls back to this preset, so line spacing set here reaches
      ;; every preset.  Buffer-local values still win (my-org.el).
      :line-spacing 0.12)))
  :config
  (fontaine-set-preset 'regular))

(provide 'my-font)

;;; my-font.el ends here
