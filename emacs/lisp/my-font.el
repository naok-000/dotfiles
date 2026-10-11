;;; my-font.el --- Font and language settings -*- lexical-binding: t -*-

(defconst my/font-family "Meroit HB"
  "Font family for every face, monospaced text and prose alike.")

(use-package fontaine
  :ensure t
  :custom
  (fontaine-presets
   `((regular
      :default-height 160)
     (large
      :default-height 180)
     (prose
      :default-height 170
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
