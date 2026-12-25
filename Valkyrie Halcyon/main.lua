-- Valkyrie Halcyon | main.lua
-- Hlavní spouštěcí soubor frameworku: podporuje lokální loadfile i GitHub HttpGet

local LOCAL_ROOT = "Frameworks/Valkyrie Halcyon/"
local REMOTE_ROOT = "https://raw.githubusercontent.com/czmenz/Valkyrie/main/Valkyrie%20Halcyon/"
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

local Halcyon = {}

function Halcyon.Init(initOpts)
	initOpts = initOpts or {}

	-- Při opakovaném spuštění uklidí předchozí aktivní instanci UI
	local prev = _genv.__ValkyrieHalcyonInstance
	if prev and type(prev.Unload) == "function" then
		pcall(prev.Unload, prev)
	end

	local localRoot = initOpts.Root or LOCAL_ROOT
	local remoteRoot = initOpts.BaseUrl or REMOTE_ROOT
	local forceRemote = (type(initOpts.BaseUrl) == "string" and initOpts.BaseUrl ~= "") and (initOpts.Local ~= true)
	local cache = {}

	local function loadModule(relPath)
		if cache[relPath] ~= nil then
			return cache[relPath]
		end

		local chunk, err

		-- 1. Lokální loadfile (pokud není vynucený GitHub BaseUrl)
		if not forceRemote and type(loadfile) == "function" then
			local localPath = localRoot .. relPath
			local lfChunk, lfErr = loadfile(localPath)
			if type(lfChunk) == "function" then
				chunk = lfChunk
			else
				err = lfErr
			end
		end

		-- 2. Online stažení z GitHubu (HttpGet + loadstring)
		if not chunk then
			local url = remoteRoot .. urlEncodePath(relPath)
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

		assert(chunk, "[Valkyrie Halcyon] Chyba při načítání '" .. relPath .. "': " .. tostring(err))
		local mod = chunk()
		cache[relPath] = mod
		return mod
	end

	-- Core moduly
	local Utils = loadModule("core/utils.lua")
	local ThemeMod = loadModule("core/theme.lua")
	local InputMod = loadModule("core/input.lua")
	local ConfigMod = loadModule("core/config.lua")

	-- Komponenty
	local WindowMod = loadModule("components/window.lua")
	local TabMod = loadModule("components/tab.lua")
	local SectionMod = loadModule("components/section.lua")
	local NotificationsMod = loadModule("components/notifications.lua")
	local OverlaysMod = loadModule("components/overlays.lua")

	-- UI prvky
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
	local theme = ThemeMod.New(initOpts.Theme)
	local input = InputMod.New(Utils)
	local config = ConfigMod.New(Utils, input, initOpts.ConfigFolder or "ValkyrieHalcyon")

	local Library = {
		Version = "1.0.0",
		Root = localRoot,
		BaseUrl = remoteRoot,
		Utils = Utils,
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

	function Library:SetKeybindListVisible(state)
		if self.Overlays then
			self.Overlays:SetKeybindListVisible(state)
		end
	end

	function Library:SetAccent(color)
		self.Theme:Set("Accent", color)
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

	function Library:Unload()
		if self.Unloaded then
			return
		end
		self.Unloaded = true
		self.Maid:Cleanup()
		if _genv.__ValkyrieHalcyonInstance == self then
			_genv.__ValkyrieHalcyonInstance = nil
		end
	end

	_genv.__ValkyrieHalcyonInstance = Library
	return Library
end

return Halcyon
