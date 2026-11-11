-- The built-in scheme's bright white is the background, so the tab bar takes
-- its colours from https://stephango.com/flexoki by role instead.
local M = {
	color_scheme = "flexoki-light",
	palette = {
		bg = "#fffcf0",
		tab_bar = "#fffcf0",
		surface = "#f2f0e5",
		surface_hover = "#e6e4d9",
		active_tab = "#dad8ce",
		active_tab_text = "#100f0f",
		text = "#100f0f",
		subtext = "#6f6e69",
		accent = "#205ea6",
		warning = "#af3029",
		success = "#66800b",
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
end

return M
