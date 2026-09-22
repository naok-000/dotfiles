local wezterm = require("wezterm")

local M = {}

function M.apply(config)
	config.use_ime = true
	config.font = wezterm.font_with_fallback({
		"UDEV Gothic 35NFLG",
		"HackGen Console NF",
		"PlemolJP35 Console NF",
		"JetBrainsMono Nerd Font Mono",
		"Noto Color Emoji",
		"Symbols Nerd Font Mono",
	})
	-- A point is 1/72 inch on macOS and 1/96 inch on Linux, so the same size
	-- draws a third larger there; these two both come out at 16 pixels. The
	-- Emacs heights in emacs/lisp/my-font.el follow the same split.
	config.font_size = wezterm.target_triple:find("darwin") and 16.0 or 12.0
	config.line_height = 1.1

	config.window_background_opacity = 1.0
	config.macos_window_background_blur = 0
	config.window_padding = {
		-- 	left = 1,
		-- 	right = 1,
		-- top = 0.5cell,
		bottom = 0,
	}
	-- Cell-size snapping rounds OmniWM's resize requests (1512 -> 1520), which
	-- leaves the window stuck and unresizable after toggle-fullscreen.
	config.use_resize_increments = false
	config.default_cursor_style = "SteadyBar"
	config.inactive_pane_hsb = {
		saturation = 0.92,
		brightness = 0.75,
	}

	config.use_fancy_tab_bar = false
	config.hide_tab_bar_if_only_one_tab = true
	config.tab_bar_at_bottom = true
	config.window_decorations = "RESIZE"
	config.show_new_tab_button_in_tab_bar = false
	config.status_update_interval = 100

	if wezterm.target_triple:find("darwin") then
		-- Both Option keys are Meta. WezTerm only defaults the left one to Meta;
		-- the right one composes characters instead, so `M-x` from the right
		-- Option never reaches a terminal Emacs. Nothing here needs composed
		-- input: Japanese goes through macSKK, which stays in direct-input mode
		-- inside WezTerm, with ddskk (Emacs) and skkeleton (Neovim) doing the
		-- conversion in-editor.
		config.send_composed_key_when_left_alt_is_pressed = false
		config.send_composed_key_when_right_alt_is_pressed = false

		-- macos_forward_to_ime_modifier_mask is deliberately left at its default
		-- (SHIFT). It used to be "SHIFT|CTRL", which routes every CTRL chord to
		-- the macOS IME while one is active -- upstream warns this "may interfere
		-- with commonly used terminal key bindings", and it does: C-b/C-s/C-n in
		-- Emacs. Trade-off: if macSKK is ever switched into kana mode inside
		-- WezTerm, its own CTRL bindings (C-j and friends) no longer reach it.
		-- Restoring the mask is a one-line change if that ever matters.
	end
end

return M
