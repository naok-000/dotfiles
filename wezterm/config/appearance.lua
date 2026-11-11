local wezterm = require("wezterm")

local M = {}

function M.apply(config)
	config.use_ime = true
	-- Half-width glyphs exactly half the full-width ones, so Japanese sits in
	-- two cells without the gap a 3:5 font like UDEV Gothic leaves after every
	-- character; ambiguous-width symbols and Nerd Font icons in the one cell
	-- terminals give them; real italic faces; and strokes heavy enough to stay
	-- sharp on a 1x monitor, where thin ones like PlemolJP's turn grey. Meroit,
	-- which Emacs uses, has the one-cell symbols only in its TM variant, which
	-- also underlines full-width forms with no way to turn it off. HackGen has
	-- no italic, and WezTerm's synthesised bold italic shrank some kana and
	-- kanji to a dot; Sarasa's and UDEV Gothic's own italics do the same here.
	config.font = wezterm.font_with_fallback({
		"Explex Console",
		"Noto Color Emoji",
	})
	-- A point is 1/72 inch on macOS and 1/96 inch on Linux, so the same size
	-- draws a third larger there. On Linux the cells are whole pixels on a 1x
	-- monitor and Explex's advance is 525/1000 em, so the size is the one that
	-- makes it exactly 8 pixels; any other leaves a gap in every cell.
	config.font_size = wezterm.target_triple:find("darwin") and 16.0 or 8 * 1000 / 525 * 72 / 96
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
