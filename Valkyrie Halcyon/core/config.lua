local Config = {}
Config.__index = Config

function Config.New(utils, inputMgr, folderName)
	return setmetatable({
		Utils = utils,
		Input = inputMgr,
		Http = utils.Services.HttpService,
		Folder = folderName or "ValkyrieHalcyon",
		Flags = {},
	}, Config)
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
	local normalized = tostring(self.Folder):gsub("\\", "/")
	local acc = ""
	for part in normalized:gmatch("[^/]+") do
		acc = (acc == "") and part or (acc .. "/" .. part)
		if not isfolder(acc) then
			pcall(makefolder, acc)
		end
	end
	local cfgDir = normalized .. "/configs"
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

function Config:_encodeValue(entry, val)
	if entry.Type == "ColorPicker" and typeof(val) == "Color3" then
		return {
			__type = "Color3",
			r = math.floor(val.R * 255 + 0.5),
			g = math.floor(val.G * 255 + 0.5),
			b = math.floor(val.B * 255 + 0.5),
		}
	elseif entry.Type == "Keybind" then
		if type(val) == "table" then
			return {
				__type = "Keybind",
				key = self.Input.SerializeKey(val.Key),
				mode = val.Mode or "Toggle",
			}
		end
		return self.Input.SerializeKey(val)
	end
	return val
end

function Config:_decodeValue(entry, raw)
	if type(raw) == "table" and raw.__type == "Color3" then
		return Color3.fromRGB(raw.r or 255, raw.g or 255, raw.b or 255)
	elseif entry.Type == "Keybind" then
		if type(raw) == "table" and raw.__type == "Keybind" then
			return {
				Key = self.Input.DeserializeKey(raw.key),
				Mode = raw.mode or "Toggle",
			}
		end
		return self.Input.DeserializeKey(raw)
	end
	return raw
end

function Config:List()
	if not self:_ensureFolder() or typeof(listfiles) ~= "function" then
		return {}
	end
	local out = {}
	local ok, files = pcall(listfiles, self.Folder .. "/configs")
	if not ok or type(files) ~= "table" then
		return out
	end
	for _, fullPath in ipairs(files) do
		local name = tostring(fullPath):match("([^/\\]+)%.json$")
		if name then
			table.insert(out, name)
		end
	end
	table.sort(out)
	return out
end

function Config:Save(name)
	if type(name) ~= "string" or name == "" then
		return false, "Invalid config name"
	end
	if not self:_ensureFolder() or not self.Http then
		return false, "Filesystem not available"
	end

	local payload = {}
	for flag, entry in pairs(self.Flags) do
		if not entry.IgnoreConfig then
			local ok, val = pcall(entry.Get)
			if ok then
				payload[flag] = self:_encodeValue(entry, val)
			end
		end
	end

	local okJson, encoded = pcall(function()
		return self.Http:JSONEncode(payload)
	end)
	if not okJson then
		return false, "JSON encode failed"
	end

	local path = self.Folder .. "/configs/" .. name .. ".json"
	local okWrite, err = pcall(writefile, path, encoded)
	if not okWrite then
		return false, tostring(err)
	end
	return true
end

function Config:Load(name)
	if type(name) ~= "string" or name == "" then
		return false, "Invalid config name"
	end
	if not self:_ensureFolder() or not self.Http then
		return false, "Filesystem not available"
	end

	local path = self.Folder .. "/configs/" .. name .. ".json"
	if not isfile(path) then
		return false, "Config does not exist"
	end

	local okRead, raw = pcall(readfile, path)
	if not okRead or type(raw) ~= "string" then
		return false, "Failed to read config"
	end

	local okDec, decoded = pcall(function()
		return self.Http:JSONDecode(raw)
	end)
	if not okDec or type(decoded) ~= "table" then
		return false, "Corrupted config JSON"
	end

	for flag, rawVal in pairs(decoded) do
		local entry = self.Flags[flag]
		if entry and entry.Set then
			local val = self:_decodeValue(entry, rawVal)
			pcall(entry.Set, val)
		end
	end
	return true
end

function Config:Delete(name)
	if type(name) ~= "string" or name == "" then
		return false, "Invalid config name"
	end
	if not self:_hasFS() or typeof(delfile) ~= "function" then
		return false, "delfile not available"
	end
	local path = self.Folder .. "/configs/" .. name .. ".json"
	if isfile(path) then
		local ok, err = pcall(delfile, path)
		return ok, err
	end
	return false, "Config not found"
end

function Config:SetAutoload(name)
	if not self:_ensureFolder() then
		return false, "Filesystem not available"
	end
	local path = tostring(self.Folder):gsub("\\", "/") .. "/autoload.txt"
	local ok, err = pcall(writefile, path, tostring(name or ""))
	if not ok then
		return false, tostring(err)
	end
	return true
end

function Config:GetAutoload()
	if not self:_ensureFolder() then
		return nil
	end
	local path = tostring(self.Folder):gsub("\\", "/") .. "/autoload.txt"
	if isfile(path) then
		local ok, txt = pcall(readfile, path)
		if ok and type(txt) == "string" and txt ~= "" then
			return txt:gsub("^%s+", ""):gsub("%s+$", "")
		end
	end
	return nil
end

function Config:LoadAutoload()
	local name = self:GetAutoload()
	if name and name ~= "" then
		return self:Load(name), name
	end
	return false, nil
end

return Config

