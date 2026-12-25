local Config = {}
Config.__index = Config

Config.SchemaVersion = 2
Config.MaxPresets = 256
Config.MaxConsumed = 4096
Config.PurgeAgeSeconds = 7 * 86400
Config.AutosaveDebounce = 0.75

local B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64_REV = {}
for i = 1, #B64_CHARS do
	B64_REV[B64_CHARS:sub(i, i)] = i - 1
end

local function base64Encode(data)
	local out = {}
	local len = #data
	for i = 1, len, 3 do
		local b1 = data:byte(i) or 0
		local b2 = data:byte(i + 1) or 0
		local b3 = data:byte(i + 2) or 0
		local n = b1 * 65536 + b2 * 256 + b3
		local c1 = math.floor(n / 262144) % 64
		local c2 = math.floor(n / 4096) % 64
		local c3 = math.floor(n / 64) % 64
		local c4 = n % 64
		table.insert(out, B64_CHARS:sub(c1 + 1, c1 + 1))
		table.insert(out, B64_CHARS:sub(c2 + 1, c2 + 1))
		table.insert(out, (i + 1 <= len) and B64_CHARS:sub(c3 + 1, c3 + 1) or "=")
		table.insert(out, (i + 2 <= len) and B64_CHARS:sub(c4 + 1, c4 + 1) or "=")
	end
	return table.concat(out)
end

local function base64Decode(str)
	local cleaned = tostring(str or ""):gsub("%s+", "")
	if #cleaned == 0 or (#cleaned % 4) ~= 0 then
		return nil
	end
	local out = {}
	for i = 1, #cleaned, 4 do
		local s1 = cleaned:sub(i, i)
		local s2 = cleaned:sub(i + 1, i + 1)
		local s3 = cleaned:sub(i + 2, i + 2)
		local s4 = cleaned:sub(i + 3, i + 3)
		local v1 = B64_REV[s1]
		local v2 = B64_REV[s2]
		local v3 = (s3 == "=") and 0 or B64_REV[s3]
		local v4 = (s4 == "=") and 0 or B64_REV[s4]
		if not v1 or not v2 or (s3 ~= "=" and not v3) or (s4 ~= "=" and not v4) then
			return nil
		end
		local n = v1 * 262144 + v2 * 4096 + v3 * 64 + v4
		local b1 = math.floor(n / 65536) % 256
		local b2 = math.floor(n / 256) % 256
		local b3 = n % 256
		table.insert(out, string.char(b1))
		if s3 ~= "=" then
			table.insert(out, string.char(b2))
		end
		if s4 ~= "=" then
			table.insert(out, string.char(b3))
		end
	end
	return table.concat(out)
end

local function makePresetId(seq)
	return string.format(
		"%08x%08x%08x%08x",
		os.time(),
		math.random(0, 0x7FFFFFFF),
		(seq or 0) + math.random(1, 65535),
		math.random(0, 0x7FFFFFFF)
	)
end

local function isPresetId(s)
	return type(s) == "string" and #s == 32 and s:match("^[0-9a-f]+$") ~= nil
end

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
	local self = setmetatable({
		Utils = utils,
		Input = inputMgr,
		Http = utils.Services.HttpService,
		Folder = folderName or "ValkyrieNocturne",
		Flags = {},
		Theme = nil,
		Window = nil,
		Store = {
			meta = {
				version = "1",
				selected = "",
				automatic = false,
				sort = 0,
			},
			consumed = {},
			items = {},
		},
		_seq = 0,
		_storeLoaded = false,
		_presetCallbacks = {},
		_lastObservedHash = nil,
		_dirtySeconds = 0,
		_applying = false,
	}, Config)
	self:_loadStore()
	return self
end

function Config:AttachTheme(theme)
	self.Theme = theme
end

function Config:AttachWindow(window)
	self.Window = window
end

function Config:OnPresetsChanged(fn)
	table.insert(self._presetCallbacks, fn)
end

function Config:_firePresetsChanged()
	for _, fn in ipairs(self._presetCallbacks) do
		pcall(fn, self.Store)
	end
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
	local safeName = tostring(name or "default"):gsub("[^%w_%-%s%(%)]", "")
	safeName = safeName:gsub("^%s+", ""):gsub("%s+$", "")
	if safeName == "" then
		safeName = "default"
	end
	return safeName:sub(1, 128)
end

function Config:_findById(id)
	if type(id) ~= "string" or id == "" then
		return nil
	end
	for _, p in ipairs(self.Store.items) do
		if p.id == id then
			return p
		end
	end
	return nil
end

function Config:_resolveIdByName(nameOrId)
	if type(nameOrId) ~= "string" or nameOrId == "" then
		return nil
	end
	if isPresetId(nameOrId) then
		local byId = self:_findById(nameOrId)
		if byId and (tonumber(byId.deleted) or 0) == 0 then
			return byId.id
		end
	end

	local selId = self.Store.meta.selected
	if selId and selId ~= "" then
		local selPreset = self:_findById(selId)
		if selPreset and (tonumber(selPreset.deleted) or 0) == 0 and selPreset.name == nameOrId then
			return selPreset.id
		end
	end

	local best = nil
	for _, p in ipairs(self.Store.items) do
		if (tonumber(p.deleted) or 0) == 0 and p.name == nameOrId then
			if not best
				or (p.modified > best.modified)
				or (p.modified == best.modified and p.id < best.id) then
				best = p
			end
		end
	end
	return best and best.id or nil
end

function Config:GetActivePreset()
	local sel = self.Store.meta.selected
	if sel and sel ~= "" then
		local p = self:_findById(sel)
		if p and (tonumber(p.deleted) or 0) == 0 then
			return p
		end
	end
	return nil
end

function Config:CaptureSnapshot()
	local flagsPayload = {}
	for flag, entry in pairs(self.Flags) do
		if not entry.IgnoreConfig and entry.Get then
			flagsPayload[flag] = serializeValue(entry.Get())
		end
	end

	local themePayload = nil
	local badgePayload = nil
	if self.Theme then
		local customAccent = self.Theme._customOverrides and self.Theme._customOverrides.Accent ~= nil
		themePayload = {
			mode = self.Theme.Mode,
			scale = self.Theme:GetScale(),
			menuScaleIndex = self.Theme:GetMenuScaleIndex(),
			windowsScale = self.Theme:GetWindowsScale(),
			windowsScaleIndex = self.Theme:GetWindowsScaleIndex(),
			menuBlur = self.Window and self.Window.MenuBlur ~= false or true,
			customAccent = customAccent,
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

	return {
		__schemaVersion = Config.SchemaVersion,
		theme = themePayload,
		badge = badgePayload,
		flags = flagsPayload,
	}
end

function Config:ApplySnapshot(decoded)
	if type(decoded) ~= "table" then
		return
	end
	self._applying = true
	local flagsMap = decoded
	if tonumber(decoded.__schemaVersion) and type(decoded.flags) == "table" then
		flagsMap = decoded.flags

		if self.Theme and type(decoded.theme) == "table" then
			local t = decoded.theme
			if type(t.mode) == "string" then
				self.Theme:SetMode(t.mode)
			end
			if tonumber(t.menuScaleIndex) then
				self.Theme:SetMenuScaleIndex(tonumber(t.menuScaleIndex))
			elseif tonumber(t.scale) then
				self.Theme:SetScale(tonumber(t.scale))
			end
			if tonumber(t.windowsScaleIndex) then
				self.Theme:SetWindowsScaleIndex(tonumber(t.windowsScaleIndex))
			elseif tonumber(t.windowsScale) then
				self.Theme:SetWindowsScale(tonumber(t.windowsScale))
			end
			if self.Window and self.Window.SetMenuBlur and t.menuBlur ~= nil then
				self.Window:SetMenuBlur(t.menuBlur == true)
			end
			local accentCol = deserializeValue(t.accent)
			if typeof(accentCol) == "Color3" and (t.customAccent ~= false) then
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
	self._applying = false
	self._lastObservedHash = self:_snapshotHash()
	self._dirtySeconds = 0
end

function Config:_snapshotHash()
	if not self.Http then
		return nil
	end
	local snap = self:CaptureSnapshot()
	local ok, encoded = pcall(function()
		return self.Http:JSONEncode(snap)
	end)
	return ok and encoded or nil
end

function Config:PurgeDeleted(nowTs)
	local now = nowTs or os.time()
	local changed = false
	for i = #self.Store.items, 1, -1 do
		local p = self.Store.items[i]
		local del = tonumber(p.deleted) or 0
		if del > 0 and now >= del and (now - del) >= Config.PurgeAgeSeconds then
			table.remove(self.Store.items, i)
			changed = true
		end
	end
	if changed then
		self:_flushStore()
		self:_firePresetsChanged()
	end
end

function Config:_flushStore()
	if not self:_ensureFolder() or not self.Http then
		return false
	end
	local payload = {
		meta = {
			version = "1",
			selected = tostring(self.Store.meta.selected or ""),
			automatic = self.Store.meta.automatic == true and "1" or "0",
			sort = tostring(math.clamp(tonumber(self.Store.meta.sort) or 0, 0, 2)),
		},
		consumed = self.Store.consumed or {},
		presets = {},
	}
	for _, p in ipairs(self.Store.items) do
		table.insert(payload.presets, {
			id = p.id,
			name = p.name,
			author = p.author or "User",
			created = tonumber(p.created) or os.time(),
			modified = tonumber(p.modified) or os.time(),
			deleted = tonumber(p.deleted) or 0,
			values = p.values,
		})
	end
	local ok, encoded = pcall(function()
		return self.Http:JSONEncode(payload)
	end)
	if not ok then
		return false
	end
	return pcall(writefile, self.Folder .. "/presets.json", encoded)
end

function Config:_loadStore()
	if self._storeLoaded then
		return
	end
	self._storeLoaded = true
	if not self:_hasFS() or not self.Http then
		return
	end
	local path = self.Folder .. "/presets.json"
	if not isfile(path) then
		return
	end
	local rOk, raw = pcall(readfile, path)
	if not rOk or type(raw) ~= "string" then
		return
	end
	local dOk, decoded = pcall(function()
		return self.Http:JSONDecode(raw)
	end)
	if not dOk or type(decoded) ~= "table" or type(decoded.meta) ~= "table" then
		return
	end
	if tostring(decoded.meta.version) ~= "1" then
		return
	end

	self.Store.meta.selected = tostring(decoded.meta.selected or "")
	self.Store.meta.automatic = (decoded.meta.automatic == "1" or decoded.meta.automatic == true)
	self.Store.meta.sort = math.clamp(tonumber(decoded.meta.sort) or 0, 0, 2)
	self.Store.consumed = type(decoded.consumed) == "table" and decoded.consumed or {}
	self.Store.items = {}

	local listSrc = type(decoded.presets) == "table" and decoded.presets or {}
	for _, item in ipairs(listSrc) do
		if type(item) == "table" and #self.Store.items < Config.MaxPresets and isPresetId(item.id) then
			table.insert(self.Store.items, {
				id = item.id,
				name = tostring(item.name or "Unnamed"):sub(1, 128),
				author = tostring(item.author or "User"):sub(1, 128),
				created = tonumber(item.created) or os.time(),
				modified = tonumber(item.modified) or os.time(),
				deleted = tonumber(item.deleted) or 0,
				values = type(item.values) == "table" and item.values or {},
			})
		end
	end

	local selPreset = self:_findById(self.Store.meta.selected)
	if not selPreset or (tonumber(selPreset.deleted) or 0) > 0 then
		self.Store.meta.selected = ""
	end
	self:PurgeDeleted(os.time())
end

function Config:_writeLegacyFile(safeName, snap)
	if not self:_ensureFolder() or not self.Http then
		return false, "Filesystem unavailable"
	end
	local payload = {
		__schemaVersion = Config.SchemaVersion,
		meta = {
			name = safeName,
			updated = os.time(),
		},
		theme = snap.theme,
		badge = snap.badge,
		flags = snap.flags,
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

function Config:Create(name)
	if #self.Store.items >= Config.MaxPresets then
		return false, "Local preset limit: 256"
	end
	self._seq += 1
	local cleanName = tostring(name or "Unnamed"):gsub("^%s+", ""):gsub("%s+$", "")
	if cleanName == "" then
		cleanName = "Unnamed"
	end
	cleanName = cleanName:sub(1, 128)
	local now = os.time()
	local author = (self.Window and self.Window.UserLabel and self.Window.UserLabel.Text) or "User"
	local snap = self:CaptureSnapshot()
	local entry = {
		id = makePresetId(self._seq),
		name = cleanName,
		author = tostring(author):sub(1, 128),
		created = now,
		modified = now,
		deleted = 0,
		values = snap,
	}
	table.insert(self.Store.items, entry)
	self.Store.meta.selected = entry.id
	self:_flushStore()
	self:_writeLegacyFile(self:SanitizeName(cleanName), snap)
	self._lastObservedHash = self:_snapshotHash()
	self._dirtySeconds = 0
	self:_firePresetsChanged()
	return true, entry
end

function Config:Save(nameOrId)
	local snap = self:CaptureSnapshot()
	local now = os.time()
	local targetId = self:_resolveIdByName(nameOrId)
	local entry = targetId and self:_findById(targetId) or nil

	if entry then
		entry.values = snap
		entry.modified = now
		self.Store.meta.selected = entry.id
		self:_flushStore()
		self:_writeLegacyFile(self:SanitizeName(entry.name), snap)
		self._lastObservedHash = self:_snapshotHash()
		self._dirtySeconds = 0
		self:_firePresetsChanged()
		return true, entry.name
	end

	local safeName = self:SanitizeName(nameOrId)
	self._seq += 1
	local author = (self.Window and self.Window.UserLabel and self.Window.UserLabel.Text) or "User"
	local newEntry = {
		id = makePresetId(self._seq),
		name = safeName,
		author = tostring(author):sub(1, 128),
		created = now,
		modified = now,
		deleted = 0,
		values = snap,
	}
	if #self.Store.items < Config.MaxPresets then
		table.insert(self.Store.items, newEntry)
		self.Store.meta.selected = newEntry.id
		self:_flushStore()
	end
	local wOk, wRes = self:_writeLegacyFile(safeName, snap)
	self._lastObservedHash = self:_snapshotHash()
	self._dirtySeconds = 0
	self:_firePresetsChanged()
	if self:_hasFS() and not wOk then
		return false, wRes
	end
	return true, safeName
end

function Config:Load(nameOrId)
	local targetId = self:_resolveIdByName(nameOrId)
	local entry = targetId and self:_findById(targetId) or nil
	if entry and (tonumber(entry.deleted) or 0) == 0 and type(entry.values) == "table" then
		self:ApplySnapshot(entry.values)
		self.Store.meta.selected = entry.id
		self:_flushStore()
		self:_firePresetsChanged()
		return true, entry.name
	end

	if not self:_hasFS() or not self.Http then
		return false, "Config not found"
	end
	local safeName = self:SanitizeName(nameOrId)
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
	self:ApplySnapshot(decoded)
	self:_firePresetsChanged()
	return true, safeName
end

function Config:Reload(nameOrId)
	local targetId = self:_resolveIdByName(nameOrId) or self.Store.meta.selected
	local entry = self:_findById(targetId)
	if entry and (tonumber(entry.deleted) or 0) == 0 then
		self:ApplySnapshot(entry.values)
		self:_firePresetsChanged()
		return true, entry.name
	end
	if type(nameOrId) == "string" and nameOrId ~= "" then
		return self:Load(nameOrId)
	end
	return false, "Preset not found"
end

function Config:Rename(idOrName, newName)
	local targetId = self:_resolveIdByName(idOrName)
	local entry = targetId and self:_findById(targetId) or nil
	if not entry or (tonumber(entry.deleted) or 0) > 0 then
		return false, "Preset not found"
	end
	local clean = tostring(newName or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if clean == "" then
		return false, "Name cannot be empty"
	end
	clean = clean:sub(1, 128)
	entry.name = clean
	entry.modified = os.time()
	self:_flushStore()
	self:_firePresetsChanged()
	return true, entry.name
end

function Config:Duplicate(idOrName)
	if #self.Store.items >= Config.MaxPresets then
		return false, "Local preset limit: 256"
	end
	local targetId = self:_resolveIdByName(idOrName)
	local src = targetId and self:_findById(targetId) or nil
	if not src or (tonumber(src.deleted) or 0) > 0 then
		return false, "Preset not found"
	end
	self._seq += 1
	local now = os.time()
	local baseName = tostring(src.name):sub(1, 121)
	local copyName = baseName .. " (copy)"
	local copyValues = self.Http and self.Http:JSONDecode(self.Http:JSONEncode(src.values)) or src.values
	local copyEntry = {
		id = makePresetId(self._seq),
		name = copyName,
		author = src.author,
		created = now,
		modified = now,
		deleted = 0,
		values = copyValues,
	}
	table.insert(self.Store.items, copyEntry)
	self:_flushStore()
	self:_firePresetsChanged()
	return true, copyEntry
end

function Config:Delete(nameOrId)
	local now = os.time()
	local targetId = self:_resolveIdByName(nameOrId)
	local entry = targetId and self:_findById(targetId) or nil
	local deletedAny = false
	local labelOut = tostring(nameOrId)

	if entry and (tonumber(entry.deleted) or 0) == 0 then
		entry.deleted = now
		labelOut = entry.name
		if self.Store.meta.selected == entry.id then
			self.Store.meta.selected = ""
		end
		self:_flushStore()
		deletedAny = true
	end

	if typeof(delfile) == "function" and typeof(isfile) == "function" then
		local safeName = self:SanitizeName(entry and entry.name or nameOrId)
		local path = self.Folder .. "/configs/" .. safeName .. ".json"
		if isfile(path) then
			pcall(delfile, path)
			deletedAny = true
		end
	end

	if deletedAny then
		self:_firePresetsChanged()
		return true, labelOut
	end
	return false, "Not found"
end

function Config:Restore(id)
	local entry = self:_findById(id)
	if not entry or (tonumber(entry.deleted) or 0) == 0 then
		return false, "Deleted preset not found"
	end
	entry.deleted = 0
	self:_flushStore()
	self:_firePresetsChanged()
	return true, entry
end

function Config:Erase(id)
	for i = #self.Store.items, 1, -1 do
		local p = self.Store.items[i]
		if p.id == id and (tonumber(p.deleted) or 0) > 0 then
			table.remove(self.Store.items, i)
			self:_flushStore()
			self:_firePresetsChanged()
			return true
		end
	end
	return false
end

function Config:SetAutomatic(enabled)
	self.Store.meta.automatic = (enabled == true)
	self:_flushStore()
	self:_firePresetsChanged()
	return self.Store.meta.automatic
end

function Config:GetAutomatic()
	return self.Store.meta.automatic == true
end

function Config:SetSort(mode)
	local s = tonumber(mode)
	if s == nil then
		local low = string.lower(tostring(mode or ""))
		if low:find("modified") then
			s = 1
		elseif low:find("alpha") then
			s = 2
		else
			s = 0
		end
	end
	self.Store.meta.sort = math.clamp(math.floor(s), 0, 2)
	self:_flushStore()
	self:_firePresetsChanged()
	return self.Store.meta.sort
end

function Config:GetSort()
	return self.Store.meta.sort or 0
end

function Config:GetVisible(query, showDeleted)
	local q = string.lower(tostring(query or ""))
	local out = {}
	for _, p in ipairs(self.Store.items) do
		local isDel = (tonumber(p.deleted) or 0) > 0
		if (showDeleted and isDel) or (not showDeleted and not isDel) then
			if q == "" or string.find(string.lower(p.name), q, 1, true) then
				table.insert(out, p)
			end
		end
	end
	local sortMode = self:GetSort()
	table.sort(out, function(a, b)
		if sortMode == 2 then
			local la, lb = string.lower(a.name), string.lower(b.name)
			if la ~= lb then
				return la < lb
			end
		elseif sortMode == 1 then
			if a.modified ~= b.modified then
				return a.modified > b.modified
			end
		else
			if a.created ~= b.created then
				return a.created > b.created
			end
		end
		return a.id < b.id
	end)
	return out
end

function Config:GetDeleted()
	return self:GetVisible("", true)
end

function Config:Share(idOrName, oneTime)
	if not self.Http then
		return nil, "HttpService unavailable"
	end
	local targetId = self:_resolveIdByName(idOrName) or self.Store.meta.selected
	local entry = targetId and self:_findById(targetId) or nil
	local name, author, values
	if entry and (tonumber(entry.deleted) or 0) == 0 then
		name = entry.name
		author = entry.author or "User"
		values = entry.values
	else
		name = self:SanitizeName(idOrName or "default")
		author = "User"
		values = self:CaptureSnapshot()
	end

	self._seq += 1
	local payload = {
		meta = {
			version = "1",
			name = name,
			author = author,
			token = oneTime and makePresetId(self._seq) or "",
		},
		values = values,
	}
	local ok, encoded = pcall(function()
		return self.Http:JSONEncode(payload)
	end)
	if not ok then
		return nil, "Encode failed"
	end
	return "MSCFG1:" .. base64Encode(encoded)
end

function Config:Import(code)
	if not self.Http then
		return false, "HttpService unavailable"
	end
	local raw = tostring(code or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if raw:sub(1, 7) ~= "MSCFG1:" or #raw > 262151 then
		return false, "Invalid local preset code"
	end
	if #self.Store.items >= Config.MaxPresets then
		return false, "Local preset limit: 256"
	end
	local jsonText = base64Decode(raw:sub(8))
	if not jsonText then
		return false, "Invalid Base64 preset code"
	end
	local ok, decoded = pcall(function()
		return self.Http:JSONDecode(jsonText)
	end)
	if not ok or type(decoded) ~= "table" or type(decoded.meta) ~= "table" or type(decoded.values) ~= "table" then
		return false, "Invalid preset payload"
	end
	if tostring(decoded.meta.version) ~= "1" then
		return false, "Unsupported local preset code"
	end
	local token = tostring(decoded.meta.token or "")
	if token ~= "" then
		local consumedCount = 0
		for _ in pairs(self.Store.consumed) do
			consumedCount += 1
		end
		if not isPresetId(token) or self.Store.consumed[token] or consumedCount >= Config.MaxConsumed then
			return false, "One-time code already used or invalid"
		end
		self.Store.consumed[token] = "1"
	end

	self._seq += 1
	local now = os.time()
	local entry = {
		id = makePresetId(self._seq),
		name = tostring(decoded.meta.name or "Imported"):sub(1, 128),
		author = tostring(decoded.meta.author or "User"):sub(1, 128),
		created = now,
		modified = now,
		deleted = 0,
		values = decoded.values,
	}
	table.insert(self.Store.items, entry)
	self.Store.meta.selected = entry.id
	self:ApplySnapshot(entry.values)
	self:_flushStore()
	self:_firePresetsChanged()
	return true, entry
end

function Config:List()
	local visible = self:GetVisible("", false)
	if #visible > 0 then
		local names = {}
		local seen = {}
		for _, p in ipairs(visible) do
			if not seen[p.name] then
				seen[p.name] = true
				table.insert(names, p.name)
			end
		end
		return names
	end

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
	local active = self:GetActivePreset()
	if active then
		return active.name
	end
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
	if not name or tostring(name) == "" then
		self.Store.meta.selected = ""
		self:_flushStore()
		if self:_hasFS() then
			local path = self.Folder .. "/autoload.txt"
			if typeof(delfile) == "function" and isfile(path) then
				pcall(delfile, path)
			end
		end
		self:_firePresetsChanged()
		return true
	end

	local targetId = self:_resolveIdByName(name)
	if targetId then
		self.Store.meta.selected = targetId
		self:_flushStore()
	end
	self:_firePresetsChanged()
	if not self:_ensureFolder() then
		return targetId ~= nil
	end
	local safeName = self:SanitizeName(name)
	return pcall(writefile, self.Folder .. "/autoload.txt", safeName)
end

function Config:LoadAutoload()
	local active = self:GetActivePreset()
	if active then
		return self:Load(active.id)
	end

	local newest = nil
	for _, p in ipairs(self.Store.items) do
		if (tonumber(p.deleted) or 0) == 0 then
			if not newest or (p.modified > newest.modified) or (p.modified == newest.modified and p.id < newest.id) then
				newest = p
			end
		end
	end
	if newest then
		self.Store.meta.selected = newest.id
		self:_flushStore()
		return self:Load(newest.id)
	end

	if self:_hasFS() then
		local path = self.Folder .. "/autoload.txt"
		if isfile(path) then
			local ok, cfgName = pcall(readfile, path)
			if ok and type(cfgName) == "string" and cfgName ~= "" then
				return self:Load(cfgName)
			end
		end
	end
	return false
end

function Config:StartAutosave(maid)
	local runService = self.Utils and self.Utils.Services and self.Utils.Services.RunService
	if not runService then
		return
	end
	self._lastObservedHash = self:_snapshotHash()
	local checkAccum = 0
	maid:Connect(runService.RenderStepped, function(dt)
		if self._applying then
			return
		end
		local delta = math.max(0, tonumber(dt) or 0)
		checkAccum += delta
		if self._dirtySeconds > 0 then
			self._dirtySeconds = math.max(0, self._dirtySeconds - delta)
			if self._dirtySeconds == 0 and self:GetAutomatic() then
				local active = self:GetActivePreset()
				if active then
					self:Save(active.id)
				end
			end
		end
		if checkAccum >= 0.25 then
			checkAccum = 0
			local h = self:_snapshotHash()
			if h and self._lastObservedHash and h ~= self._lastObservedHash then
				self._lastObservedHash = h
				self._dirtySeconds = Config.AutosaveDebounce
			elseif h and not self._lastObservedHash then
				self._lastObservedHash = h
			end
		end
	end)
end

return Config
