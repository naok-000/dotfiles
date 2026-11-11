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
	-- draws a third larger there: 16.0 is 16 pixels on a Mac, 11.25 is 15 on
	-- Linux. 15 because the cells are whole pixels and UDEV Gothic's advance
	-- is 0.6 em: 15 makes it 9, where 16 made it 9.6 and every cell gained a
	-- gap, which on the 1x external monitor read as coarse next to Chrome.
	-- The Emacs heights in emacs/lisp/my-font.el follow the same reasoning.
	config.font_size = wezterm.target_triple:find("darwin") and 16.0 or 11.25
	config.line_height = 1.1

	config.window_background_opacity = 1.0
	config.macos_window_background_blur = 0
	config.window_padding = {
		bottom = 0,
	}
	-- Cell-size snapping rounds OmniWM's resize requests (1512 -> 1520), leaving
	-- the window stuck and unresizable after toggle-fullscreen.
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
		-- WezTerm only defaults the left Option to Meta; a composing right Option
		-- never delivers `M-x` to a terminal Emacs. Nothing needs composed input:
		-- Japanese is converted in-editor by ddskk and skkeleton.
		config.send_composed_key_when_left_alt_is_pressed = false
		config.send_composed_key_when_right_alt_is_pressed = false

		-- macos_forward_to_ime_modifier_mask stays at its default (SHIFT):
		-- adding CTRL sends every CTRL chord to an active IME and breaks C-b/C-s/C-n
		-- in Emacs. Cost: macSKK's own CTRL bindings (C-j) do not work in kana mode here.
	else
		-- Subpixel antialiasing with light hinting, as Chrome draws from
		-- fontconfig: WezTerm's own greyscale with full hinting looks blurred
		-- on the 1x external monitor.
		config.freetype_load_target = "Light"
		config.freetype_render_target = "HorizontalLcd"
	end
end

return M
