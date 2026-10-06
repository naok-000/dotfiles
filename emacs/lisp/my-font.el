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
      ;; Inter and Atkinson Hyperlegible have no Japanese coverage, so mixed-pitch
      ;; Org buffers would fall back to Sarasa Fixed CL: Chinese glyph forms and
      ;; monospace inside a proportional run.  Sarasa UI J is the proportional
      ;; sibling of the fixed-pitch font.
      :variable-pitch-family "Sarasa UI J"
      :variable-pitch-height 1.0
      :bold-weight regular
      :italic-slant italic
      ;; This `t' preset is the fallback for every preset, so the spacing reaches
      ;; all of them.  Buffer-local values still win (my-org.el).
      :line-spacing 0.12)))
  :config
  (fontaine-set-preset 'regular))

(provide 'my-font)

;;; my-font.el ends here
