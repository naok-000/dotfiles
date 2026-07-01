;;; my-font.el --- Font and language settings -*- lexical-binding: t -*-

(defconst my/japanese-variable-pitch-font "Sarasa UI J"
  "Japanese font used with the variable-pitch Latin font.")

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
      :variable-pitch-height 1.05
      :line-spacing 0.15)
     (t
      :default-family "更紗等幅ゴシック J"
      :default-weight light
      :fixed-pitch-family "更紗等幅ゴシック J"
      :fixed-pitch-height 1.0
;;      :variable-pitch-family "Sarasa UI J"
      :variable-pitch-family "更紗等幅ゴシック J"
      :variable-pitch-height 1.0
      :bold-weight regular
      :italic-slant italic)))
  :config
  (fontaine-set-preset 'regular))

(set-language-environment "Japanese")
(prefer-coding-system 'utf-8)

(provide 'my-font)

;;; my-font.el ends here
