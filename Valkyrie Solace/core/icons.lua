local Icons = {}

local MAP = {
	["check"] = "rbxassetid://93898873302694",
	["chevron-down"] = "rbxassetid://134243273101015",
	["chevron-right"] = "rbxassetid://92473583511724",
	["x"] = "rbxassetid://110786993356448",
	["refresh"] = "rbxassetid://138133190015277",
	["search"] = "rbxassetid://121018724060431",
	["info"] = "rbxassetid://120620848266512",
	["bell"] = "rbxassetid://97392696311902",
	["shield"] = "rbxassetid://110987169760162",
	["sparkles"] = "rbxassetid://138635884129147",
	["zap"] = "rbxassetid://130551565616516",
	["terminal"] = "rbxassetid://106783148545356",
	["code"] = "rbxassetid://107380207681249",
	["alert"] = "rbxassetid://119020096067894",
	["sliders"] = "rbxassetid://101965541238242",
	["layers"] = "rbxassetid://81973586053257",
	["palette"] = "rbxassetid://86350350950064",
	["cog"] = "rbxassetid://106205298246017",
	["settings"] = "rbxassetid://109485777305919",
	["eye"] = "rbxassetid://100033680381365",
	["folder"] = "rbxassetid://80846616596607",
	["activity"] = "rbxassetid://94212016861936",
	["list"] = "rbxassetid://113179976918783",
	["user"] = "rbxassetid://81589895647169",
	["globe"] = "rbxassetid://112945472486319",
	["boxes"] = "rbxassetid://95055252135506",
	["wrench"] = "rbxassetid://112148279212860",
}

function Icons.Get(name)
	if type(name) ~= "string" then
		return MAP["layers"]
	end
	if name:match("^rbxassetid://") then
		return name
	end
	return MAP[string.lower(name)] or MAP["layers"]
end

function Icons.Preload(utils)
	local cp = utils and utils.Services and utils.Services.ContentProvider
	if not cp then
		return
	end
	local list = {}
	for _, id in pairs(MAP) do
		table.insert(list, id)
	end
	task.spawn(function()
		pcall(function()
			cp:PreloadAsync(list)
		end)
	end)
end

return Icons
