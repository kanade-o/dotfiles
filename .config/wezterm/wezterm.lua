local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.automatically_reload_config = true
config.font_size = 21.0
config.font = wezterm.font("Moralerspace Argon HW", {
	stretch = "Normal",
	weight = "Regular",
	bold = false,
	italic = false,
})
config.use_ime = true

-- macOSの外観（ライト/ダーク）に合わせて配色を切り替える
-- 外観が変わるとWezTermが設定を自動で再読み込みするので、切り替えは追従する
-- wezterm.gui は mux サーバーでは nil なのでダーク扱いにする
local appearance = wezterm.gui and wezterm.gui.get_appearance() or "Dark"
local is_dark = appearance:find("Dark") ~= nil
local scheme_name = is_dark and "Tokyo Night Moon" or "Tokyo Night Day"
local scheme = wezterm.color.get_builtin_schemes()[scheme_name]

-- starship のプロンプトと揃えるアクセント色
local palette = {
	accent = "#769ff0", -- パス部分の水色
	soft = "#a3aed2", -- 先頭の淡い青
	navy = "#394260", -- git部分の紺
	ink = "#1d2230", -- 最も暗い色（アクセント上の文字色）
}

-- 照明の映り込み対策で透過・ぼかしはやめる
config.window_background_opacity = 1.0

config.color_scheme = scheme_name

-- カーソルは starship のパスと同じ水色にする（反転表示だと Day の濃い青になる）
config.force_reverse_video_cursor = false

config.default_cwd = "/Users/ohnumasota/code"

----------------------------------------------------
-- Tab
----------------------------------------------------

-- タイトルバーを非表示
config.window_decorations = "RESIZE"
-- タブバーの表示
config.show_tabs_in_tab_bar = true
-- タブが一つの時は非表示
config.hide_tab_bar_if_only_one_tab = true

-- タブバーの透過, フォントサイズ
config.window_frame = {
	font_size = config.font_size - 4,
	inactive_titlebar_bg = "none",
	active_titlebar_bg = "none",
}

-- タブバーを背景色に合わせる
config.window_background_gradient = {
	colors = { scheme.background },
}

-- タブの追加ボタンを非表示
config.show_new_tab_button_in_tab_bar = false
-- nightlyのみ使用可能
-- タブの閉じるボタンを非表示
config.show_close_tab_button_in_tabs = false

-- タブ同士の境界線を非表示
-- IME変換中の文字はカーソル色で描かれる（compose_bg はこの版では未対応）。
-- ライトでは水色地だと読みにくいので淡い青にし、枠線を水色にしてカーソル位置は見失わないようにする
local cursor_bg = is_dark and palette.accent or "#a4bbf2"
config.colors = {
	cursor_bg = cursor_bg,
	cursor_border = palette.accent,
	cursor_fg = palette.ink,
	compose_cursor = cursor_bg,
	tab_bar = {
		inactive_tab_edge = "none",
	},
}

-- タブの形をカスタマイズ
-- タブの左側の装飾
local SOLID_LEFT_ARROW = wezterm.nerdfonts.ple_left_half_circle_thick
-- タブの右側の装飾
local SOLID_RIGHT_ARROW = wezterm.nerdfonts.ple_right_half_circle_thick

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
	-- 非アクティブ: ダークは紺地に淡い青、ライトは淡い青地に濃紺
	local background = is_dark and palette.navy or palette.soft
	local foreground = is_dark and palette.soft or palette.ink
	local intensity = "Normal"
	local edge_background = "none"
	if tab.is_active then
		-- アクティブ: どちらのモードでも水色地に濃紺の太字
		background = palette.accent
		foreground = palette.ink
		intensity = "Bold"
	end
	local edge_foreground = background
	local title = "   " .. wezterm.truncate_right(tab.active_pane.title, max_width - 1) .. "   "
	return {
		{ Background = { Color = edge_background } },
		{ Foreground = { Color = edge_foreground } },
		{ Text = SOLID_LEFT_ARROW },
		{ Background = { Color = background } },
		{ Foreground = { Color = foreground } },
		{ Attribute = { Intensity = intensity } },
		{ Text = title },
		{ Attribute = { Intensity = "Normal" } },
		{ Background = { Color = edge_background } },
		{ Foreground = { Color = edge_foreground } },
		{ Text = SOLID_RIGHT_ARROW },
	}
end)

----------------------------------------------------
-- keybinds
----------------------------------------------------
config.disable_default_key_bindings = true
config.keys = require("keybinds").keys
config.key_tables = require("keybinds").key_tables
config.leader = { key = "q", mods = "CTRL", timeout_milliseconds = 2000 }

return config
