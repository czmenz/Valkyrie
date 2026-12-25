local Icons = {
	_map = nil,
	_loading = false,
	_loaded = false,
	_bindings = {},
}

local SOURCES = {
	"https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua",
	"https://raw.githubusercontent.com/Footagesus/Icons/main/lucide/dist/Icons.lua",
	"https://cdn.jsdelivr.net/gh/Footagesus/Icons@main/lucide/dist/Icons.lua",
	"https://raw.githubusercontent.com/dawid-scripts/Fluent/master/src/Icons.lua",
}

local ALIASES = {
	sliders = "sliders-horizontal",
	close = "x",
	gear = "cog",
	options = "settings",
}

local CACHE_FILE = "ValkyrieSolace/lucide_cache.lua"

local function fetchUrl(url)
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

local function normalizeTable(raw)
	if type(raw) ~= "table" then
		return nil
	end
	if type(raw.assets) == "table" then
		local flat = {}
		for k, v in pairs(raw.assets) do
			local cleanKey = tostring(k):gsub("^lucide%-", "")
			flat[cleanKey] = v
		end
		return flat
	end
	return raw
end

local function flushBindings()
	for i = #Icons._bindings, 1, -1 do
		local entry = Icons._bindings[i]
		Icons._bindings[i] = nil
		if entry.Img and entry.Img.Parent then
			entry.Img.Image = Icons.Get(entry.Name)
		end
	end
end

function Icons.Load()
	if Icons._loaded and Icons._map then
		return Icons._map
	end
	if Icons._loading then
		while Icons._loading do
			task.wait(0.02)
		end
		return Icons._map or {}
	end

	Icons._loading = true

	local source = nil
	if typeof(isfile) == "function" and typeof(readfile) == "function" then
		local okExists, exists = pcall(isfile, CACHE_FILE)
		if okExists and exists then
			local okRead, cached = pcall(readfile, CACHE_FILE)
			if okRead and type(cached) == "string" and #cached > 1000 then
				source = cached
			end
		end
	end

	if source and type(loadstring) == "function" then
		local okC, fn = pcall(loadstring, source, "@LucideIconsCache")
		if okC and type(fn) == "function" then
			local okE, tbl = pcall(fn)
			local norm = okE and normalizeTable(tbl) or nil
			if norm and next(norm) ~= nil then
				Icons._map = norm
				Icons._loaded = true
				Icons._loading = false
				flushBindings()
				return norm
			end
		end
		source = nil
	end

	for _, url in ipairs(SOURCES) do
		local fetched = fetchUrl(url)
		if fetched and #fetched > 1000 and type(loadstring) == "function" then
			local okC, fn = pcall(loadstring, fetched, "@LucideIcons")
			if okC and type(fn) == "function" then
				local okE, tbl = pcall(fn)
				local norm = okE and normalizeTable(tbl) or nil
				if norm and next(norm) ~= nil then
					Icons._map = norm
					Icons._loaded = true
					Icons._loading = false
					if typeof(writefile) == "function" and typeof(makefolder) == "function" and typeof(isfolder) == "function" then
						pcall(function()
							if not isfolder("ValkyrieSolace") then
								makefolder("ValkyrieSolace")
							end
							writefile(CACHE_FILE, fetched)
						end)
					end
					flushBindings()
					return norm
				end
			end
		end
	end

	Icons._map = {}
	Icons._loaded = true
	Icons._loading = false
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
	local key = string.lower(name):gsub("^lucide:", "")
	key = ALIASES[key] or key

	return map[key] or map["layers"] or ""
end

function Icons.Bind(imageLabel, name)
	if not imageLabel then
		return
	end
	if Icons._loaded and Icons._map then
		imageLabel.Image = Icons.Get(name)
		return
	end
	table.insert(Icons._bindings, { Img = imageLabel, Name = name })
	task.spawn(function()
		Icons.Load()
	end)
end

function Icons.Preload()
	task.spawn(function()
		Icons.Load()
	end)
end

return Icons
