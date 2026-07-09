local wezterm = require("wezterm")
local config = wezterm.config_builder()
local smart_splits = wezterm.plugin.require("https://github.com/mrjones2014/smart-splits.nvim")

config.term = "wezterm"

config.keys = {
	{
		mods = "CMD",
		key = "w",
		action = wezterm.action.CloseCurrentPane({ confirm = true }),
	},
	{
		mods = "CMD|SHIFT",
		key = "t",
		action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
	},
	{
		mods = "CMD",
		key = "\\",
		action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "Return",
		mods = "ALT",
		action = wezterm.action.DisableDefaultAssignment,
	},
	{
		key = "F11",
		mods = "NONE",
		action = wezterm.action.DisableDefaultAssignment,
	},
}

smart_splits.apply_to_config(config, {
	-- directional keys to use in order of: left, down, up, right
	direction_keys = { "h", "j", "k", "l" },
	modifiers = {
		move = "CTRL", -- modifier to use for pane movement, e.g. CTRL+h to move left
		-- resize = "META", -- modifier to use for pane resize, e.g. META+h to resize to the left
	},
})

-- Aesthetics
config.use_fancy_tab_bar = true
config.window_decorations = "RESIZE"
config.hide_tab_bar_if_only_one_tab = true
-- Build a theme whose tab bar and title bar use the terminal background color,
-- so the whole window blends together seamlessly. Active vs. inactive tabs are
-- distinguished by text color only (inactive tabs use the dimmed foreground).
local function make_theme(color_scheme, bg, fg, dim_fg, cursor, extra_colors)
	local colors = {
		background = bg,
		foreground = fg, -- Text color
		tab_bar = {
			active_tab = { bg_color = bg, fg_color = fg },
			inactive_tab = { bg_color = bg, fg_color = dim_fg },
			inactive_tab_hover = { bg_color = bg, fg_color = fg },
			new_tab = { bg_color = bg, fg_color = dim_fg },
			new_tab_hover = { bg_color = bg, fg_color = fg },
		},
	}
	-- Optional cursor override. `cursor_fg` is set to the background so the glyph
	-- under a block cursor stays readable.
	if cursor then
		colors.cursor_bg = cursor
		colors.cursor_border = cursor
		colors.cursor_fg = bg
	end
	-- Optional palette overrides (e.g. ansi/brights arrays) merged over the
	-- scheme's defaults.
	if extra_colors then
		for k, v in pairs(extra_colors) do
			colors[k] = v
		end
	end
	return {
		color_scheme = color_scheme,
		colors = colors,
		window_frame = {
			active_titlebar_bg = bg,
			inactive_titlebar_bg = bg,
		},
	}
end

-- Theme definitions. The dark theme is the startup default; the light theme is
-- swapped in live when Neovim emits the `theme` user var (see <leader>ut in nvim).
--
-- The `background` values below are matched EXACTLY to each Neovim colorscheme's
-- `Normal` background so the WezTerm tab bar / title bar blend seamlessly with the
-- Neovim window. If you change a Neovim colorscheme, re-check its Normal bg with:
--   :lua =vim.api.nvim_get_hl(0, { name = 'Normal' }).bg
local themes = {
	--                     color scheme            background  foreground  dimmed fg   cursor
	dark = make_theme("Monokai Pro (Gogh)", "#2D2A2E", "#BBBBBB", "#727072"),
	-- "Github Light (Gogh)" ships an almost-white yellow (#f8eec7 normal / #f1d007
	-- bright) that is unreadable on a light background. Keep the rest of the
	-- scheme but swap in darker, GitHub-style amber yellows. `ansi`/`brights`
	-- must be full 8-color arrays, so the other entries mirror the scheme.
	light = make_theme("Github Light (Gogh)", "#FFFFFF", "#3E3E3E", "#57606A", "#000000", {
		ansi = { "#3e3e3e", "#970b16", "#07962a", "#b08800", "#003e8a", "#e94691", "#89d1ec", "#ffffff" },
		brights = { "#666666", "#de0000", "#87d5a2", "#bf8700", "#2e6cba", "#ffa29f", "#1cfafe", "#ffffff" },
	}),
}

-- Apply a theme onto a config (or config-overrides) table.
local function apply_theme(target, mode)
	local t = themes[mode] or themes.dark
	target.color_scheme = t.color_scheme
	target.colors = t.colors
	target.window_frame = t.window_frame
end

-- Startup default: dark.
apply_theme(config, "dark")

-- Tab title = the last component of the pane's current working directory.
wezterm.on("format-tab-title", function(tab, _tabs, _panes, _config, _hover, _max_width)
	local pane = tab.active_pane
	local title = pane.title
	local cwd = pane.current_working_dir
	if cwd then
		-- `current_working_dir` is a Url object; `file_path` is the decoded path.
		local path = cwd.file_path or tostring(cwd)
		-- Strip a trailing slash, then grab the final path component.
		path = path:gsub("/$", "")
		local basename = path:match("([^/]+)$")
		if basename and basename ~= "" then
			title = basename
		end
	end
	return " " .. title .. " "
end)

-- Neovim emits a `theme` user var ("light"/"dark") when toggling with <leader>ut.
wezterm.on("user-var-changed", function(window, _pane, name, value)
	if name ~= "theme" then
		return
	end
	local overrides = window:get_config_overrides() or {}
	apply_theme(overrides, value)
	window:set_config_overrides(overrides)
end)

return config
