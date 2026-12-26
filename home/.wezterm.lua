local wezterm = require("wezterm")
local config = {}
local action = wezterm.action

if wezterm.config_builder then
	config = wezterm.config_builder()
end

local is_mac = wezterm.target_triple:find("darwin") ~= nil

-- zsh stays the login shell; fish is the interactive shell.
-- GUI apps may not have Homebrew on PATH, so look for fish by full path first.
local function find_fish()
	for _, path in ipairs({
		"/opt/homebrew/bin/fish",
		"/usr/bin/fish",
		"/home/linuxbrew/.linuxbrew/bin/fish",
	}) do
		local f = io.open(path, "r")
		if f then
			f:close()
			return path
		end
	end
	return "fish"
end
config.default_prog = { find_fish(), "-l" }

-- CMD is SUPER on Linux, which the window manager owns, so use CTRL|SHIFT there
local mods = is_mac and { main = "CMD", alt = "CMD|SHIFT", pane = "CMD|ALT", zoom = "CMD|SHIFT" }
	or { main = "CTRL|SHIFT", alt = "CTRL|SHIFT|ALT", pane = "CTRL|SHIFT", zoom = "CTRL|SHIFT" }

config.keys = {
	-- Splitting and closing panes
	{ key = "d", mods = mods.main, action = action.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
	{ key = "d", mods = mods.alt, action = action.SplitVertical({ domain = "CurrentPaneDomain" }) },
	{ key = "w", mods = mods.main, action = action.CloseCurrentPane({ confirm = false }) },
	-- Selecting active pane
	{ key = "LeftArrow", mods = mods.pane, action = action.ActivatePaneDirection("Left") },
	{ key = "RightArrow", mods = mods.pane, action = action.ActivatePaneDirection("Right") },
	{ key = "DownArrow", mods = mods.pane, action = action.ActivatePaneDirection("Down") },
	{ key = "UpArrow", mods = mods.pane, action = action.ActivatePaneDirection("Up") },
	-- Maximise pane
	{ key = "Enter", mods = mods.zoom, action = action.TogglePaneZoomState },
	-- Natural text editing
	{ mods = "OPT", key = "LeftArrow", action = action.SendKey({ mods = "ALT", key = "b" }) },
	{ mods = "OPT", key = "RightArrow", action = action.SendKey({ mods = "ALT", key = "f" }) },
}

if is_mac then
	for key, send in pairs({ LeftArrow = "a", RightArrow = "e", Backspace = "u" }) do
		table.insert(config.keys, { mods = "CMD", key = key, action = action.SendKey({ mods = "CTRL", key = send }) })
	end
end

config.color_scheme = "Gruvbox dark, hard (base16)"

config.colors = {
	foreground = "bdbbb4",
	background = "282727",
	selection_fg = "ebdbb2",
	selection_bg = "504945",
	ansi = {
		"3c3836", -- black
		"cb231d", -- red
		"98961a", -- green
		"d69821", -- yellow
		"458487", -- blue
		"918b86", -- magenta
		"689c69", -- cyan
		"a89883", -- white
	},
	brights = {
		"665c54", -- black
		"fa4834", -- red
		"b8ba26", -- green
		"f9bc2f", -- yellow
		"918b86", -- blue
		"fb4833", -- magenta
		"918b86", -- cyan
		"bdbbb4", -- white
	},
}

config.bold_brightens_ansi_colors = true
config.inactive_pane_hsb = {
	saturation = 1,
	brightness = 0.7,
}
config.hide_tab_bar_if_only_one_tab = true
-- Keep the title bar but leave it empty
wezterm.on("format-window-title", function()
	return ""
end)

-- Hyprland draws the borders, so drop the title bar there
if os.getenv("XDG_CURRENT_DESKTOP") == "Hyprland" then
	config.window_decorations = "NONE"
	config.window_padding = { left = 14, right = 14, top = 12, bottom = 12 }
end

config.font = wezterm.font("FiraCode Nerd Font Mono")
config.font_size = os.getenv("XDG_CURRENT_DESKTOP") == "Hyprland" and 11 or 13
config.harfbuzz_features = { "calt=0", "clig=0", "liga=0" }
config.default_cursor_style = 'SteadyBlock'

return config
