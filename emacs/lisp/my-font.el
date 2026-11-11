;;; my-font.el --- Font and language settings -*- lexical-binding: t -*-

(defconst my/font-family "Explex Console"
  "Font family for every face, monospaced text and prose alike.")

;; A point is 1/72 inch on macOS and 1/96 inch (at the 96 DPI Emacs assumes
;; under Wayland) on Linux, so the same :height draws a third larger on Linux.
;; 160 on a Mac is 16 pixels and 110 on Linux is 15, the whole pixel size
;; Emacs rounds it to: Explex's advance of 525/1000 em is then 7.9 pixels in
;; an 8-pixel cell, the cell wezterm/config/appearance.lua sizes its font to.
;; 105 rounds to 14, whose 7.4-pixel advance crowds a 7-pixel cell.
(defconst my/font-height (if (eq system-type 'darwin) 160 110))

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
