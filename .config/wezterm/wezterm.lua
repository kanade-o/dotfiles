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

-- 透過させつつ文字を読みやすくするため、ぼかしを強めにする
config.window_background_opacity = 0.55
config.macos_window_background_blur = 40

config.color_scheme = scheme_name

-- カーソルは starship のパスと同じ水色にする（反転表示だと Day の濃い青になる）
config.force_reverse_video_cursor = false

config.default_cwd = "/Users/ohnumasota/code"

----------------------------------------------------
-- Tab
----------------------------------------------------

-- タブバーの描き方（比較用の切り替え）
--   false: retro 表示。ターミナルと同じ大きさの文字。今のタブは全部表示できる
--   true : fancy 表示。小さい文字。ただし1タブの幅は「ウィンドウ幅 ÷ (タブ数+1)」まで
local FANCY_TAB_BAR = false
config.use_fancy_tab_bar = FANCY_TAB_BAR
-- タブバーの背景は透明にして、後ろの半透明なウィンドウ背景をそのまま見せる
-- （ターミナル部分と同じ透け方になる）
local TAB_BG = FANCY_TAB_BAR and "none" or "rgba(0,0,0,0)"

-- タブバーとターミナルの間を少し空ける（top 以外は WezTerm の標準値）
config.window_padding = { left = 8, right = 8, top = "1cell", bottom = 8 }

-- タイトルバーを非表示
config.window_decorations = "RESIZE"
-- タブバーの表示
config.show_tabs_in_tab_bar = true
-- タブが一つの時は非表示
config.hide_tab_bar_if_only_one_tab = true

-- タブバーの透過, フォントサイズ
config.window_frame = {
	-- 等幅フォントにしてアイコンが文字に重ならないようにする
	font = wezterm.font("Moralerspace Argon HW", { weight = "Regular" }),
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
-- ライト時に濃くする ANSI 色（Tokyo Night Day の標準値を上書き）
local ansi, brights
if not is_dark then
	ansi = { table.unpack(scheme.ansi) }
	brights = { table.unpack(scheme.brights) }
	ansi[8] = "#4a5791" -- 灰色（標準 #6172b0）
	brights[1] = "#5f6690" -- 薄い灰色（標準 #a1a6c5）。補足の文字などに使われる
	brights[8] = "#1f3a85" -- 明るい白（標準 #3760bf）
end

config.colors = {
	ansi = ansi,
	brights = brights,
	cursor_bg = cursor_bg,
	cursor_border = palette.accent,
	cursor_fg = palette.ink,
	compose_cursor = cursor_bg,
	-- ライトでは透けた背景の上で文字が薄く見えるので、よく使う色を濃くする
	foreground = (not is_dark) and "#1f3a85" or nil, -- 通常の文字（標準 #3760bf）
	tab_bar = {
		background = TAB_BG,
		inactive_tab_edge = "none",
	},
}

-- タブ1つあたりの上限。実際の幅は format-tab-title 内で画面幅から決める
config.tab_max_width = 60

-- nerdfont のアイコン名が無い版でもエラーにしない
local function icon(name)
	local ok, glyph = pcall(function()
		return wezterm.nerdfonts[name]
	end)
	return ok and glyph or ""
end

-- 動いているプログラム名 → 表示するアイコンと名前
local TOOLS = {
	claude = { icon = icon("md_robot"), name = "Claude" },
	codex = { icon = icon("md_code_braces"), name = "Codex" },
	agy = { icon = icon("md_rocket_launch"), name = "Antigravity" },
	nvim = { icon = icon("custom_vim"), name = "nvim" },
	vim = { icon = icon("custom_vim"), name = "vim" },
	python = { icon = icon("dev_python"), name = "Python" },
}
local SHELL = { icon = icon("dev_terminal"), name = "shell" }

-- タイトル先頭の記号（Claude Code の ✳ やスピナー ◑ ⠐ など U+2000〜U+2FFF）を取り除く
local function clean_title(title)
	local prev
	repeat
		prev = title
		title = title:gsub("^\226[\128-\191][\128-\191]%s*", "")
	until title == prev
	return title
end

local function basename(path)
	return (path or ""):gsub("/+$", ""):match("([^/]+)$") or ""
end

local function detect_tool(pane)
	local proc = basename(pane.foreground_process_name):lower()
	if TOOLS[proc] then
		return TOOLS[proc]
	end
	-- プロセス名が取れない場合も、Claude Code はタイトル先頭の記号で判断する
	if clean_title(pane.title) ~= pane.title then
		return TOOLS.claude
	end
	return SHELL
end

-- 今いるフォルダのパスからプロジェクト名を決める
local function project_name(pane)
	local cwd = pane.current_working_dir
	if not cwd then
		return ""
	end
	local path = type(cwd) == "userdata" and cwd.file_path or tostring(cwd):gsub("^file://[^/]*", "")
	path = path:gsub("%%(%x%x)", function(h)
		return string.char(tonumber(h, 16))
	end)
	local home = wezterm.home_dir
	return path:match("^" .. home .. "/code/([^/]+)")
		or (path:find("^" .. home .. "/%.dotfiles") and "dotfiles")
		or path:match("iCloud~md~obsidian/Documents/([^/]+)")
		or ((path:gsub("/+$", "") == home) and "~")
		or basename(path)
end

-- タブの文字（切り詰める前）
-- 幅を超えたら末尾を「…」にして切る
local function ellipsize(text, width)
	if width < 1 then
		return ""
	end
	if wezterm.column_width(text) <= width then
		return text
	end
	return wezterm.truncate_right(text, width - 1) .. "…"
end

-- 文字数の上限（割り当て計算はせず、固定で切る）
local PROJECT_MAX = 10 -- ほかのタブのプロジェクト名
local ACTIVE_MAX = 50 -- 今のタブ全体

-- タブ番号。普通の数字はアイコンより上に浮いて見えるので、
-- 1〜9 はアイコンと同じフォントの丸付き数字にして高さを揃える
local function tab_number(index)
	if index >= 1 and index <= 9 then
		local glyph = icon("md_numeric_" .. index .. "_circle_outline")
		if glyph ~= "" then
			return glyph
		end
	end
	return tostring(index)
end

local function tab_label(tab)
	local pane = tab.active_pane
	local tool = detect_tool(pane)
	-- アイコンは1文字分より広く描かれるので後ろに空白を2つ入れる
	local text = tab_number(tab.tab_index + 1) .. " " .. tool.icon .. "  "
	if not tab.is_active then
		return text .. ellipsize(project_name(pane), PROJECT_MAX)
	end
	text = text .. tool.name .. " · " .. project_name(pane)
	-- Claude / Codex などは作業タイトルも付ける
	local task = clean_title(pane.title)
	if tool ~= SHELL and task ~= "" and task:lower() ~= basename(pane.foreground_process_name):lower() then
		text = text .. "  " .. task
	end
	return text
end

wezterm.on("format-tab-title", function(tab, tabs, panes, config, hover, max_width)
	-- 前後の空白2つと、今のタブは楕円の両端2つ分を引いた幅に収める
	local limit = max_width - 2
	if tab.is_active then
		-- 合計がウィンドウ幅を超えると WezTerm が全タブを同じ幅に縮めてしまうので、
		-- ほかのタブが使う幅を引いた残りを今のタブの上限にする
		local used = 0
		for _, t in ipairs(tabs) do
			if not t.is_active then
				used = used + wezterm.column_width(tab_label(t)) + 2
			end
		end
		local cols = tab.active_pane.width or 120
		limit = math.min(ACTIVE_MAX, max_width - 4, cols - used - 4 - 1)
	end
	local text = " " .. ellipsize(tab_label(tab), limit) .. " "

	if tab.is_active then
		-- 今のタブ: 淡い青の楕円に太字（ライトはカーソルと同じ淡い青、ダークは紺）
		local pill = is_dark and palette.navy or "#a4bbf2"
		local fg = is_dark and "#c8d3f5" or palette.ink
		return {
			{ Background = { Color = TAB_BG } },
			{ Foreground = { Color = pill } },
			{ Text = wezterm.nerdfonts.ple_left_half_circle_thick },
			{ Background = { Color = pill } },
			{ Foreground = { Color = fg } },
			{ Attribute = { Intensity = "Bold" } },
			{ Text = text },
			{ Attribute = { Intensity = "Normal" } },
			{ Background = { Color = TAB_BG } },
			{ Foreground = { Color = pill } },
			{ Text = wezterm.nerdfonts.ple_right_half_circle_thick },
		}
	end

	-- ほかのタブ: 薄い文字だけ。マウスを乗せたときは少し濃くする
	local muted = is_dark and palette.soft or "#5a6590"
	local strong = is_dark and "#c8d3f5" or palette.ink
	return {
		{ Background = { Color = TAB_BG } },
		{ Foreground = { Color = hover and strong or muted } },
		{ Text = text },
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
