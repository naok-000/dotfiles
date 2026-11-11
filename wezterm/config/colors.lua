-- WezTerm's built-in scheme sets selection_bg to the background, and its
-- ANSI white is the foreground, so the tab bar and the selection take their
-- colours from https://rosepinetheme.com/palette by role instead.
local M = {
	color_scheme = "rose-pine-dawn",
	palette = {
		bg = "#faf4ed",
		tab_bar = "#faf4ed",
		surface = "#f2e9e1",
		surface_hover = "#dfdad9",
		active_tab = "#dfdad9",
		active_tab_text = "#575279",
		text = "#575279",
		subtext = "#797593",
		accent = "#286983",
		warning = "#b4637a",
		success = "#56949f",
	},
}

local function apply_tab_bar_colors(config, palette)
	config.colors = config.colors or {}
	config.colors.tab_bar = {
		background = palette.tab_bar,
		active_tab = {
			bg_color = palette.active_tab,
			fg_color = palette.active_tab_text,
			intensity = "Bold",
		},
		inactive_tab = {
			bg_color = palette.surface,
			fg_color = palette.subtext,
		},
		inactive_tab_hover = {
			bg_color = palette.surface_hover,
			fg_color = palette.text,
		},
		new_tab = {
			bg_color = palette.tab_bar,
			fg_color = palette.subtext,
		},
		new_tab_hover = {
			bg_color = palette.surface_hover,
			fg_color = palette.text,
		},
	}
end

function M.apply(config)
	config.color_scheme = M.color_scheme
	apply_tab_bar_colors(config, M.palette)
	config.colors.selection_bg = M.palette.surface_hover
end

return M
