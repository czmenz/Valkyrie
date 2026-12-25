local Icons = {
	_map = nil,
	_loading = false,
	_loaded = false,
	_warned = false,
	_silent = false,
	_bindings = {},
}

local function logMsg(msg)
	if not Icons._silent then
		print("[Valkyrie Solace] " .. tostring(msg))
	end
end

local SOURCES = {
	"https://cdn.jsdelivr.net/gh/dawid-scripts/Fluent@master/src/Icons.lua",
	"https://raw.githubusercontent.com/dawid-scripts/Fluent/master/src/Icons.lua",
	"https://cdn.jsdelivr.net/gh/Footagesus/Icons@main/lucide/dist/Icons.lua",
	"https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua",
	"https://raw.githubusercontent.com/Footagesus/Icons/main/lucide/dist/Icons.lua",
}

local ALIASES = {
	["panel-left"] = "sidebar",
	sparkles = "wand",
	sliders = "sliders-horizontal",
	close = "x",
	gear = "cog",
	options = "settings",
	sidebar = "sidebar",
}

local CACHE_FILE = "ValkyrieSolace/lucide_cache.txt"

local function fetchUrl(url)
	local lastErr = "unavailable"

	if game and type(game.HttpGet) == "function" then
		local ok, res = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and type(res) == "string" and #res > 100 then
			return res, nil
		end
		if not ok then
			lastErr = tostring(res)
		else
			lastErr = "empty HttpGet response"
		end
	end

	if game and type(game.HttpGetAsync) == "function" then
		local ok, res = pcall(function()
			return game:HttpGetAsync(url)
		end)
		if ok and type(res) == "string" and #res > 100 then
			return res, nil
		end
		if not ok then
			lastErr = tostring(res)
		end
	end

	local req = request or http_request or (syn and syn.request) or (http and http.request)
	if type(req) == "function" then
		local ok, res = pcall(req, { Url = url, Method = "GET" })
		if ok and type(res) == "table" and type(res.Body) == "string" and #res.Body > 100 then
			return res.Body, nil
		end
		if not ok then
			lastErr = tostring(res)
		elseif type(res) == "table" then
			lastErr = "HTTP " .. tostring(res.StatusCode or "?")
		end
	end

	return nil, lastErr
end

local function cleanIconKey(rawKey)
	local key = string.lower(tostring(rawKey))
	key = key:gsub("^lucide:", "")
	key = key:gsub("^lucide%-", "")
	return key
end

local function normalizeTable(raw)
	if type(raw) ~= "table" then
		return nil, 0
	end
	local src = type(raw.assets) == "table" and raw.assets or raw
	local flat = {}
	local count = 0
	for k, v in pairs(src) do
		if type(v) == "string" and (v:match("^rbxassetid://") or v:match("^rbxthumb://")) then
			flat[cleanIconKey(k)] = v
			count += 1
		end
	end
	if count > 0 then
		return flat, count
	end
	return nil, 0
end

local function parseIconsLua(text)
	if type(text) ~= "string" or #text < 100 then
		return nil, 0
	end

	local map = {}
	local count = 0
	for k, v in text:gmatch('%["([^"]+)"%]%s*=%s*"(rbx[a-z]+://[^"]+)"') do
		map[cleanIconKey(k)] = v
		count += 1
	end
	if count == 0 then
		for k, v in text:gmatch("%['([^']+)'%]%s*=%s*'(rbx[a-z]+://[^']+)'") do
			map[cleanIconKey(k)] = v
			count += 1
		end
	end
	if count >= 50 then
		return map, count
	end

	if type(loadstring) == "function" then
		local okC, fn = pcall(loadstring, text, "@LucideIcons")
		if okC and type(fn) == "function" then
			local okE, tbl = pcall(fn)
			if okE then
				local norm, nCount = normalizeTable(tbl)
				if norm and nCount >= 50 then
					return norm, nCount
				end
			end
		end
	end

	return nil, 0
end

local function resolveFromMap(map, name)
	if type(name) ~= "string" or name == "" then
		return ""
	end
	if name:match("^rbxassetid://") or name:match("^rbxthumb://") then
		return name
	end
	if type(map) ~= "table" then
		return ""
	end

	local rawClean = cleanIconKey(name)
	local aliased = ALIASES[rawClean] or rawClean
	return map[rawClean] or map[aliased] or map["layers"] or ""
end

local function flushBindings()
	local map = Icons._map
	for i = #Icons._bindings, 1, -1 do
		local entry = Icons._bindings[i]
		Icons._bindings[i] = nil
		if entry.Img and entry.Img.Parent then
			entry.Img.Image = resolveFromMap(map, entry.Name)
		end
	end
end

function Icons.Load()
	if Icons._loaded and Icons._map and next(Icons._map) ~= nil then
		return Icons._map
	end
	if Icons._loading then
		while Icons._loading do
			task.wait(0.02)
		end
		return Icons._map or {}
	end

	Icons._loading = true

	if type(isfile) == "function" and type(readfile) == "function" then
		local okExists, exists = pcall(isfile, CACHE_FILE)
		if okExists and exists then
			local okRead, cached = pcall(readfile, CACHE_FILE)
			if okRead and type(cached) == "string" then
				local norm, nCount = parseIconsLua(cached)
				if norm then
					Icons._map = norm
					Icons._loaded = true
					Icons._loading = false
					logMsg("Icons loaded from cache (" .. tostring(nCount) .. " icons)")
					flushBindings()
					return norm
				end
			end
		end
	end

	local lastErr = "no source succeeded"
	for _, url in ipairs(SOURCES) do
		local fetched, err = fetchUrl(url)
		if fetched then
			local norm, nCount = parseIconsLua(fetched)
			if norm then
				Icons._map = norm
				Icons._loaded = true
				Icons._loading = false
				if type(writefile) == "function" and type(makefolder) == "function" and type(isfolder) == "function" then
					local okWrite, writeErr = pcall(function()
						if not isfolder("ValkyrieSolace") then
							makefolder("ValkyrieSolace")
						end
						writefile(CACHE_FILE, fetched)
					end)
					if not okWrite then
						warn("[Valkyrie Solace] Icon cache write failed: " .. tostring(writeErr))
					end
				end
				logMsg("Icons loaded (" .. tostring(nCount) .. " icons) from " .. url)
				flushBindings()
				return norm
			else
				lastErr = "parse failed for " .. url
			end
		else
			lastErr = tostring(err) .. " (" .. url .. ")"
		end
	end

	Icons._map = Icons._map or {}
	Icons._loading = false
	if not Icons._warned then
		Icons._warned = true
		warn("[Valkyrie Solace] Unable to load dynamic Lucide icons: " .. tostring(lastErr))
	end
	flushBindings()
	return Icons._map
end

function Icons.Get(name)
	if type(name) ~= "string" or name == "" then
		return ""
	end
	if name:match("^rbxassetid://") or name:match("^rbxthumb://") then
		return name
	end

	local map = Icons.Load()
	return resolveFromMap(map, name)
end

function Icons.Bind(imageLabel, name)
	if not imageLabel then
		return
	end
	imageLabel.ScaleType = Enum.ScaleType.Fit
	if Icons._loaded and Icons._map and next(Icons._map) ~= nil then
		imageLabel.Image = resolveFromMap(Icons._map, name)
		return
	end
	table.insert(Icons._bindings, { Img = imageLabel, Name = name })
	if not Icons._loading then
		task.spawn(function()
			Icons.Load()
		end)
	end
end

function Icons.Preload()
	task.spawn(function()
		Icons.Load()
	end)
end

return Icons
