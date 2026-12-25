local LOCAL_ROOT = "Frameworks/Valkyrie Nocturne/"
local REMOTE_ROOT = "https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@main/Valkyrie%20Nocturne/"
local _genv = (type(getgenv) == "function" and getgenv()) or _G

local function urlEncodePath(relPath)
	return tostring(relPath):gsub(" ", "%%20")
end

local function httpGet(url)
	if game and type(game.HttpGet) == "function" then
		local ok, res = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and type(res) == "string" and #res > 0 then
			return res
		end
	end

	local req = request or http_request or (syn and syn.request) or (http and http.request)
	if type(req) == "function" then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
			return res.Body
		end
	end

	return nil
end

local function resolveLatestCommitSha()
	local api = httpGet("https://api.github.com/repos/czmenz/Valkyrie/commits/main")
	if type(api) == "string" then
		local sha = api:match('"sha"%s*:%s*"([0-9a-f]+)"')
		if sha and #sha >= 7 then
			return sha
		end
	end
	local feed = httpGet("https://github.com/czmenz/Valkyrie/commits/main.atom")
	if type(feed) == "string" then
		local sha = feed:match("Commit/([0-9a-f]+)")
		if sha and #sha >= 7 then
			return sha
		end
	end
	return nil
end

local function resolveLatestRemoteRoot(fallbackRoot)
	local sha = resolveLatestCommitSha()
	if sha then
		return "https://cdn.jsdelivr.net/gh/czmenz/Valkyrie@" .. sha .. "/Valkyrie%20Nocturne/"
	end
	return fallbackRoot
end

local function createModuleLoader(localRoot, remoteRoot, forceRemote, autoResolveLatest)
	local cache = {}
	local resolvedRoot = remoteRoot
	local didResolve = not autoResolveLatest

	return function(relPath)
		if cache[relPath] ~= nil then
			return cache[relPath]
		end

		local chunk, err

		if not forceRemote and type(loadfile) == "function" then
			local localPath = localRoot .. relPath
			local lfChunk, lfErr = loadfile(localPath)
			if type(lfChunk) == "function" then
				chunk = lfChunk
			else
				err = lfErr
			end
		end

		if not chunk then
			if not didResolve then
				didResolve = true
				resolvedRoot = resolveLatestRemoteRoot(remoteRoot)
			end
			local url = resolvedRoot .. urlEncodePath(relPath)
			local source = httpGet(url)
			if source then
				local lsChunk, lsErr = loadstring(source, "@" .. relPath)
				if type(lsChunk) == "function" then
					chunk = lsChunk
				else
					err = lsErr
				end
			else
				err = "HttpGet failed for " .. url
			end
		end

		assert(chunk, "[Valkyrie Nocturne] Failed to load '" .. relPath .. "': " .. tostring(err))
		local mod = chunk()
		cache[relPath] = mod
		return mod
	end
end

local Nocturne = {}

function Nocturne.Loading(arg1, arg2)
	local opts = (arg1 == Nocturne) and (arg2 or {}) or (arg1 or {})
	local localRoot = opts.Root or LOCAL_ROOT
	local hasCustomBase = type(opts.BaseUrl) == "string" and opts.BaseUrl ~= ""
	local remoteRoot = hasCustomBase and opts.BaseUrl or REMOTE_ROOT
	local forceRemote = hasCustomBase and (opts.Local ~= true)
	local loadModule = createModuleLoader(localRoot, remoteRoot, forceRemote, not hasCustomBase)

	local Utils = loadModule("core/utils.lua")
	local ThemeMod = loadModule("core/theme.lua")
	local LoadingMod = loadModule("components/loading.lua")

	local themeOverrides = type(opts.Theme) == "table" and opts.Theme or {}
	if typeof(opts.Accent) == "Color3" then
		themeOverrides.Accent = opts.Accent
	end
	local theme = ThemeMod.New(themeOverrides, opts.ThemeMode or "Dark", opts.Badge, opts.Scale, opts.WindowsScale)

	local loader = LoadingMod.New(Utils, theme, opts)
	local steps = opts.Steps or opts.Texts
	if not opts.Manual and type(steps) == "table" and #steps > 0 then
		loader:RunSteps(steps, opts.Duration or 3.0)
		loader:Finish()
	end
	return loader
end

function Nocturne.Init(arg1, arg2)
	local initOpts = (arg1 == Nocturne) and (arg2 or {}) or (arg1 or {})

	local prev = _genv.__ValkyrieNocturneInstance
	if prev and type(prev.Unload) == "function" then
		pcall(prev.Unload, prev)
	end

	local localRoot = initOpts.Root or LOCAL_ROOT
	local hasCustomBase = type(initOpts.BaseUrl) == "string" and initOpts.BaseUrl ~= ""
	local remoteRoot = hasCustomBase and initOpts.BaseUrl or REMOTE_ROOT
	local forceRemote = hasCustomBase and (initOpts.Local ~= true)
	local loadModule = createModuleLoader(localRoot, remoteRoot, forceRemote, not hasCustomBase)

	local Utils = loadModule("core/utils.lua")
	local Icons = loadModule("core/icons.lua")
	local ThemeMod = loadModule("core/theme.lua")
	local InputMod = loadModule("core/input.lua")
	local ConfigMod = loadModule("core/config.lua")

	Icons.Load()

	local WindowMod = loadModule("components/window.lua")
	local TabMod = loadModule("components/tab.lua")
	local SectionMod = loadModule("components/section.lua")
	local NotificationsMod = loadModule("components/notifications.lua")
	local OverlaysMod = loadModule("components/overlays.lua")

	local Elements = {
		Toggle = loadModule("elements/toggle.lua"),
		Button = loadModule("elements/button.lua"),
		Slider = loadModule("elements/slider.lua"),
		Keybind = loadModule("elements/keybind.lua"),
		Dropdown = loadModule("elements/dropdown.lua"),
		TextBox = loadModule("elements/textbox.lua"),
		ColorPicker = loadModule("elements/colorpicker.lua"),
		Misc = loadModule("elements/misc.lua"),
	}

	local maid = Utils.NewMaid()
	local themeOverrides = type(initOpts.Theme) == "table" and initOpts.Theme or {}
	if typeof(initOpts.Accent) == "Color3" then
		themeOverrides.Accent = initOpts.Accent
	end
	local theme = ThemeMod.New(themeOverrides, initOpts.ThemeMode or "Dark", initOpts.Badge, initOpts.Scale, initOpts.WindowsScale)
	local input = InputMod.New(Utils)
	local config = ConfigMod.New(Utils, input, initOpts.ConfigFolder or "ValkyrieNocturne")
	config:AttachTheme(theme)

	local Library = {
		Version = "1.0.0",
		Root = localRoot,
		BaseUrl = remoteRoot,
		Utils = Utils,
		Icons = Icons,
		Theme = theme,
		Input = input,
		Config = config,
		Maid = maid,
		Toggles = {},
		Options = {},
		Window = nil,
		Notifications = nil,
		Overlays = nil,
		Unloaded = false,
	}

	local ctx = {
		Library = Library,
		Utils = Utils,
		Icons = Icons,
		Theme = theme,
		Input = input,
		Config = config,
		Maid = maid,
		IsBindingKey = false,
		Components = {
			Window = WindowMod,
			Tab = TabMod,
			Section = SectionMod,
			Notifications = NotificationsMod,
			Overlays = OverlaysMod,
		},
		Elements = Elements,
	}

	input:Init(maid)

	local function attachLibraryMethods(win)
		win.Library = Library
		win.Utils = Utils
		win.Icons = Icons
		win.Theme = theme
		win.Config = config
		win.Maid = maid
		win.Toggles = Library.Toggles
		win.Options = Library.Options

		function win:Notify(opts)
			return Library:Notify(opts)
		end
		function win:SetWatermarkVisible(state)
			return Library:SetWatermarkVisible(state)
		end
		function win:SetWatermarkText(text)
			return Library:SetWatermarkText(text)
		end
		function win:SetWatermarkDensity(density)
			return Library:SetWatermarkDensity(density)
		end
		function win:SetWatermarkPosition(pos)
			return Library:SetWatermarkPosition(pos)
		end
		function win:SetKeybindListVisible(state)
			return Library:SetKeybindListVisible(state)
		end
		function win:SetHotkeysStyle(style)
			return Library:SetHotkeysStyle(style)
		end
		function win:SetHotkeysRightAligned(enabled)
			return Library:SetHotkeysRightAligned(enabled)
		end
		function win:SetHotkeysDynamicHeader(enabled)
			return Library:SetHotkeysDynamicHeader(enabled)
		end
		function win:SetSpectatorsVisible(state)
			return Library:SetSpectatorsVisible(state)
		end
		function win:SetSpectators(names)
			return Library:SetSpectators(names)
		end
		function win:SetAccent(color)
			return Library:SetAccent(color)
		end
		function win:SetThemeMode(mode)
			return Library:SetThemeMode(mode)
		end
		function win:SetBadge(opts)
			return Library:SetBadge(opts)
		end
		function win:ResetBadge()
			return Library:ResetBadge()
		end
		function win:GetBadge()
			return Library:GetBadge()
		end
		function win:SetScale(scale)
			return Library:SetScale(scale)
		end
		function win:SetWindowsScale(scale)
			return Library:SetWindowsScale(scale)
		end
		function win:SetBlurEnabled(state)
			if self.SetMenuBlur then
				return self:SetMenuBlur(state)
			end
		end
		function win:SaveConfig(name)
			return Library:SaveConfig(name)
		end
		function win:LoadConfig(name)
			return Library:LoadConfig(name)
		end
		function win:DeleteConfig(name)
			return Library:DeleteConfig(name)
		end
		function win:ListConfigs()
			return Library:ListConfigs()
		end
		function win:SetAutoload(name)
			return Library:SetAutoload(name)
		end
		function win:LoadAutoload()
			return Library:LoadAutoload()
		end
		function win:ExportPreset(nameOrId, oneTime)
			return Library:ExportPreset(nameOrId, oneTime)
		end
		function win:ImportPreset(code)
			return Library:ImportPreset(code)
		end
		function win:DuplicateConfig(nameOrId)
			return Library:DuplicateConfig(nameOrId)
		end
		function win:RenameConfig(idOrName, newName)
			return Library:RenameConfig(idOrName, newName)
		end
		function win:SetAutosave(enabled)
			return Library:SetAutosave(enabled)
		end
		function win:SetSort(mode)
			return Library:SetSort(mode)
		end
		function win:Unload()
			return Library:Unload()
		end
	end

	function Library:CreateWindow(winOpts)
		local win = WindowMod.New(ctx, winOpts)
		ctx.Window = win
		self.Window = win

		local notifs = NotificationsMod.New(ctx, win)
		ctx.Notifications = notifs
		self.Notifications = notifs

		local overlays = OverlaysMod.New(ctx, win)
		ctx.Overlays = overlays
		self.Overlays = overlays

		attachLibraryMethods(win)
		return win
	end

	function Library:Notify(opts)
		if self.Notifications then
			self.Notifications:Notify(opts)
		end
	end

	function Library:SetWatermarkVisible(state)
		if self.Overlays then
			self.Overlays:SetWatermarkVisible(state)
		end
	end

	function Library:SetWatermarkText(text)
		if self.Overlays then
			self.Overlays:SetWatermarkText(text)
		end
	end

	function Library:SetWatermarkDensity(density)
		if self.Overlays then
			self.Overlays:SetWatermarkDensity(density)
		end
	end

	function Library:SetWatermarkPosition(pos)
		if self.Overlays then
			self.Overlays:SetWatermarkPosition(pos)
		end
	end

	function Library:SetKeybindListVisible(state)
		if self.Overlays then
			self.Overlays:SetKeybindListVisible(state)
		end
	end

	function Library:SetHotkeysStyle(style)
		if self.Overlays then
			self.Overlays:SetHotkeysStyle(style)
		end
	end

	function Library:SetHotkeysRightAligned(enabled)
		if self.Overlays then
			self.Overlays:SetHotkeysRightAligned(enabled)
		end
	end

	function Library:SetHotkeysDynamicHeader(enabled)
		if self.Overlays then
			self.Overlays:SetHotkeysDynamicHeader(enabled)
		end
	end

	function Library:SetSpectatorsVisible(state)
		if self.Overlays then
			self.Overlays:SetSpectatorsVisible(state)
		end
	end

	function Library:SetSpectators(names)
		if self.Overlays then
			self.Overlays:SetSpectators(names)
		end
	end

	function Library:SetAccent(color)
		self.Theme:Set("Accent", color)
	end

	function Library:SetThemeMode(mode)
		self.Theme:SetMode(mode)
	end

	function Library:SetBadge(opts)
		self.Theme:SetBadge(opts)
	end

	function Library:ResetBadge()
		self.Theme:ResetBadge()
	end

	function Library:GetBadge()
		return self.Theme:GetBadge()
	end

	function Library:SetScale(scale)
		self.Theme:SetScale(scale)
	end

	function Library:SetWindowsScale(scale)
		self.Theme:SetWindowsScale(scale)
	end

	function Library:SaveConfig(name)
		return self.Config:Save(name)
	end

	function Library:LoadConfig(name)
		return self.Config:Load(name)
	end

	function Library:DeleteConfig(name)
		return self.Config:Delete(name)
	end

	function Library:ListConfigs()
		return self.Config:List()
	end

	function Library:SetAutoload(name)
		return self.Config:SetAutoload(name)
	end

	function Library:LoadAutoload()
		return self.Config:LoadAutoload()
	end

	function Library:ExportPreset(nameOrId, oneTime)
		return self.Config:Share(nameOrId, oneTime)
	end

	function Library:ImportPreset(code)
		return self.Config:Import(code)
	end

	function Library:DuplicateConfig(nameOrId)
		return self.Config:Duplicate(nameOrId)
	end

	function Library:RenameConfig(idOrName, newName)
		return self.Config:Rename(idOrName, newName)
	end

	function Library:SetAutosave(enabled)
		return self.Config:SetAutomatic(enabled)
	end

	function Library:SetSort(mode)
		return self.Config:SetSort(mode)
	end

	function Library:Unload()
		if self.Unloaded then
			return
		end
		self.Unloaded = true
		self.Maid:Cleanup()
		if _genv.__ValkyrieNocturneInstance == self then
			_genv.__ValkyrieNocturneInstance = nil
		end
	end

	_genv.__ValkyrieNocturneInstance = Library
	Nocturne.Library = Library

	if initOpts.CreateWindow ~= false then
		local win = Library:CreateWindow({
			Title = initOpts.Title,
			Subtitle = initOpts.Subtitle,
			Username = initOpts.Username,
			UserSub = initOpts.UserSub,
			SubscriptionEnd = initOpts.SubscriptionEnd,
			LifetimeText = initOpts.LifetimeText,
			Branch = initOpts.Branch,
			Updated = initOpts.Updated,
			AboutFooter = initOpts.AboutFooter,
			Size = initOpts.Size,
			Position = initOpts.Position,
			ToggleKey = initOpts.ToggleKey,
			Visible = initOpts.Visible,
			AutoUnlockMouse = initOpts.AutoUnlockMouse,
			MenuBlur = initOpts.MenuBlur,
		})
		if initOpts.Watermark ~= nil then
			Library:SetWatermarkVisible(initOpts.Watermark)
		end
		if initOpts.KeybindList ~= nil then
			Library:SetKeybindListVisible(initOpts.KeybindList)
		end
		if initOpts.Spectators ~= nil then
			Library:SetSpectatorsVisible(initOpts.Spectators)
		end
		return win
	end

	return Library
end

return Nocturne

