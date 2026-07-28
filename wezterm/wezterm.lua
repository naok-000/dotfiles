local wezterm = require("wezterm")
local config = wezterm.config_builder()

local function load_module(name)
	return dofile(wezterm.config_dir .. "/config/" .. name .. ".lua")
end

-- Keep macOS's launchd ssh-agent. WezTerm otherwise points SSH_AUTH_SOCK at
-- ~/.local/share/wezterm/agent.<gui-pid>, a symlink it reaps when that GUI
-- process exits -- so any shell outliving the window it was opened from (tmux,
-- an emacs daemon) is left holding a dangling socket and every ssh-add, git
-- push, and agent-backed signature fails with "Error connecting to agent".
config.mux_enable_ssh_agent = false

local appearance = load_module("appearance")
local colors = load_module("colors")
local keys = load_module("keys")
local events = load_module("events")

appearance.apply(config)
colors.apply(config)
keys.apply(config)
events.apply(config, colors.palette)

return config
