local Icons = {
	_map = nil,
	_loaded = false,
}

local SOURCES = {
	"https://raw.githubusercontent.com/Footagesus/Icons/main/lucide/dist/Icons.lua",
	"https://cdn.jsdelivr.net/gh/Footagesus/Icons@main/lucide/dist/Icons.lua",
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

function Icons.Load()
	if Icons._loaded then
		return Icons._map or {}
	end
	Icons._loaded = true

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

	if not source then
		for _, url in ipairs(SOURCES) do
			source = fetchUrl(url)
			if source and #source > 1000 then
				if typeof(writefile) == "function" and typeof(makefolder) == "function" and typeof(isfolder) == "function" then
					pcall(function()
						if not isfolder("ValkyrieSolace") then
							makefolder("ValkyrieSolace")
						end
						writefile(CACHE_FILE, source)
					end)
				end
				break
			end
		end
	end

	if source and type(loadstring) == "function" then
		local okCompile, fn = pcall(loadstring, source, "@LucideIcons")
		if okCompile and type(fn) == "function" then
			local okExec, tbl = pcall(fn)
			if okExec and type(tbl) == "table" then
				Icons._map = tbl
				return tbl
			end
		end
	end

	Icons._map = {}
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

function Icons.Preload()
	task.spawn(function()
		Icons.Load()
	end)
end

return Icons
