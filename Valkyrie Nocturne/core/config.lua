local Config = {}
Config.__index = Config

Config.SchemaVersion = 2

local function serializeColor(col)
	if typeof(col) ~= "Color3" then
		return nil
	end
	return {
		__type = "Color3",
		r = math.round(col.R * 255),
		g = math.round(col.G * 255),
		b = math.round(col.B * 255),
	}
end

local function serializeValue(val)
	if typeof(val) == "Color3" then
		return serializeColor(val)
	elseif typeof(val) == "EnumItem" then
		return {
			__type = "EnumItem",
			full = tostring(val),
		}
	elseif type(val) == "table" then
		local copy = {}
		for k, v in pairs(val) do
			copy[tostring(k)] = serializeValue(v)
		end
		return copy
	end
	return val
end

local function deserializeValue(val)
	if type(val) == "table" then
		if val.__type == "Color3" then
			return Color3.fromRGB(tonumber(val.r) or 255, tonumber(val.g) or 255, tonumber(val.b) or 255)
		elseif val.__type == "EnumItem" and type(val.full) == "string" then
			local parts = val.full:split(".")
			if #parts == 3 and parts[1] == "Enum" then
				local enumType = Enum[parts[2]]
				if enumType then
					return enumType[parts[3]]
				end
			end
			return nil
		end
	end
	return val
end

function Config.New(utils, inputMgr, folderName)
	return setmetatable({
		Utils = utils,
		Input = inputMgr,
		Http = utils.Services.HttpService,
		Folder = folderName or "ValkyrieNocturne",
		Flags = {},
		Theme = nil,
	}, Config)
end

function Config:AttachTheme(theme)
	self.Theme = theme
end

function Config:_hasFS()
	return typeof(writefile) == "function"
		and typeof(readfile) == "function"
		and typeof(isfile) == "function"
		and typeof(isfolder) == "function"
		and typeof(makefolder) == "function"
end

function Config:_ensureFolder()
	if not self:_hasFS() then
		return false
	end
	if not isfolder(self.Folder) then
		pcall(makefolder, self.Folder)
	end
	local cfgDir = self.Folder .. "/configs"
	if not isfolder(cfgDir) then
		pcall(makefolder, cfgDir)
	end
	return isfolder(cfgDir)
end

function Config:Register(flag, entry)
	if type(flag) ~= "string" or flag == "" then
		return
	end
	self.Flags[flag] = entry
end

function Config:Get(flag)
	local entry = self.Flags[flag]
	if entry and entry.Get then
		return entry.Get()
	end
	return nil
end

function Config:Set(flag, value)
	local entry = self.Flags[flag]
	if entry and entry.Set then
		entry.Set(value)
		return true
	end
	return false
end

function Config:SanitizeName(name)
	local safeName = tostring(name or "default"):gsub("[^%w_%-%s]", "")
	safeName = safeName:gsub("^%s+", ""):gsub("%s+$", "")
	if safeName == "" then
		safeName = "default"
	end
	return safeName:sub(1, 64)
end

function Config:Save(name)
	if not self:_ensureFolder() or not self.Http then
		return false, "Filesystem unavailable"
	end
	local safeName = self:SanitizeName(name)

	local flagsPayload = {}
	for flag, entry in pairs(self.Flags) do
		if not entry.IgnoreConfig and entry.Get then
			flagsPayload[flag] = serializeValue(entry.Get())
		end
	end

	local themePayload = nil
	local badgePayload = nil
	if self.Theme then
		themePayload = {
			mode = self.Theme.Mode,
			scale = self.Theme:GetScale(),
			accent = serializeColor(self.Theme:Get("Accent")),
		}
		local rawBadge = self.Theme.Badge
		badgePayload = {
			visible = rawBadge.Visible == true,
			text = tostring(rawBadge.Text or "NC"),
			aboutText = tostring(rawBadge.AboutText or "Valkyrie Nocturne"),
			bgColor = serializeColor(rawBadge.BgColor),
			textColor = serializeColor(rawBadge.TextColor),
			accentColor = serializeColor(rawBadge.AccentColor),
		}
	end

	local payload = {
		__schemaVersion = Config.SchemaVersion,
		meta = {
			name = safeName,
			updated = os.time(),
		},
		theme = themePayload,
		badge = badgePayload,
		flags = flagsPayload,
	}

	local ok, encoded = pcall(function()
		return self.Http:JSONEncode(payload)
	end)
	if not ok then
		return false, "JSON encode failed"
	end

	local path = self.Folder .. "/configs/" .. safeName .. ".json"
	local wOk, wErr = pcall(writefile, path, encoded)
	if not wOk then
		return false, tostring(wErr)
	end
	return true, safeName
end

function Config:Load(name)
	if not self:_hasFS() or not self.Http then
		return false, "Filesystem unavailable"
	end
	local safeName = self:SanitizeName(name)
	local path = self.Folder .. "/configs/" .. safeName .. ".json"
	if not isfile(path) then
		return false, "Config not found"
	end

	local rOk, content = pcall(readfile, path)
	if not rOk then
		return false, tostring(content)
	end

	local dOk, decoded = pcall(function()
		return self.Http:JSONDecode(content)
	end)
	if not dOk or type(decoded) ~= "table" then
		return false, "Invalid JSON"
	end

	local flagsMap = decoded
	if tonumber(decoded.__schemaVersion) and type(decoded.flags) == "table" then
		flagsMap = decoded.flags

		if self.Theme and type(decoded.theme) == "table" then
			if type(decoded.theme.mode) == "string" then
				self.Theme:SetMode(decoded.theme.mode)
			end
			if tonumber(decoded.theme.scale) then
				self.Theme:SetScale(tonumber(decoded.theme.scale))
			end
			local accentCol = deserializeValue(decoded.theme.accent)
			if typeof(accentCol) == "Color3" then
				self.Theme:Set("Accent", accentCol)
			end
		end

		if self.Theme and type(decoded.badge) == "table" then
			local b = decoded.badge
			self.Theme:SetBadge({
				Visible = b.visible ~= false,
				Text = b.text,
				AboutText = b.aboutText,
				BgColor = deserializeValue(b.bgColor) or false,
				TextColor = deserializeValue(b.textColor) or false,
				AccentColor = deserializeValue(b.accentColor) or false,
			})
		end
	end

	for flag, rawVal in pairs(flagsMap) do
		local entry = self.Flags[flag]
		if entry and entry.Set then
			pcall(entry.Set, deserializeValue(rawVal))
		end
	end
	return true, safeName
end

function Config:Delete(name)
	if typeof(delfile) ~= "function" or typeof(isfile) ~= "function" then
		return false, "delfile unavailable"
	end
	local safeName = self:SanitizeName(name)
	local path = self.Folder .. "/configs/" .. safeName .. ".json"
	if isfile(path) then
		pcall(delfile, path)
		return true, safeName
	end
	return false, "Not found"
end

function Config:List()
	if not self:_ensureFolder() or typeof(listfiles) ~= "function" then
		return {}
	end
	local out = {}
	local ok, files = pcall(listfiles, self.Folder .. "/configs")
	if ok and type(files) == "table" then
		for _, fullPath in ipairs(files) do
			local fname = tostring(fullPath):match("([^/\\]+)%.json$")
			if fname then
				table.insert(out, fname)
			end
		end
	end
	table.sort(out)
	return out
end

function Config:GetAutoload()
	if not self:_hasFS() then
		return nil
	end
	local path = self.Folder .. "/autoload.txt"
	if not isfile(path) then
		return nil
	end
	local ok, cfgName = pcall(readfile, path)
	if ok and type(cfgName) == "string" and cfgName ~= "" then
		return cfgName
	end
	return nil
end

function Config:SetAutoload(name)
	if not self:_ensureFolder() then
		return false
	end
	local path = self.Folder .. "/autoload.txt"
	if not name or tostring(name) == "" then
		if typeof(delfile) == "function" and isfile(path) then
			pcall(delfile, path)
		end
		return true
	end
	local safeName = self:SanitizeName(name)
	return pcall(writefile, path, safeName)
end

function Config:LoadAutoload()
	local cfgName = self:GetAutoload()
	if cfgName then
		return self:Load(cfgName)
	end
	return false
end

return Config
