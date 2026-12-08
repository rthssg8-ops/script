-- Run this right after Coco_Anti_VC.lua opens its GUI
local NEW_TITLE = "Coco Anti VC"
local TOKENS = {
	"hyperion", "xhy_perion", "discord.gg/hyp3", "hyp3",
	"antivcb", "anti-vcb", "anti vcb", "anti_vcb",
	"antivc", "anti-vc", "anti vc", "anti_vc",
	"vc bypass", "vc-bypass", "vc unban", "voice chat bypass",
}
local STATUS = { "status", "enabled", "disabled", "toggle", "active", "inactive", ": on", ": off" }

local function renameText(raw)
	if type(raw) ~= "string" or raw == "" then return nil end
	local plain = raw:gsub("<[^>]+>", ""):lower()
	if plain:find("coco anti vc", 1, true) then return nil end

	local hit = nil
	for _, tok in ipairs(TOKENS) do
		if plain:find(tok, 1, true) then
			hit = tok
			break
		end
	end
	if not hit then return nil end

	for _, w in ipairs(STATUS) do
		if plain:find(w, 1, true) then
			local a, b = raw:lower():find(hit, 1, true)
			if a then
				return raw:sub(1, a - 1) .. NEW_TITLE .. raw:sub(b + 1)
			end
			return nil
		end
	end

	local openTag, inner, closeTag = raw:match("^(%b<>)(.-)(</[^>]+>)$")
	if openTag and inner and closeTag then
		return openTag .. NEW_TITLE .. closeTag
	end
	return NEW_TITLE
end

local function processObj(obj)
	local ok, isText = pcall(function()
		return obj:IsA("TextLabel") or obj:IsA("TextButton")
	end)
	if not (ok and isText) then return end

	local function apply()
		local okT, cur = pcall(function() return obj.Text end)
		if not okT then return end
		local rep = renameText(cur)
		if rep and rep ~= cur then
			pcall(function() obj.Text = rep end)
		end
	end

	apply()
	pcall(function()
		obj:GetPropertyChangedSignal("Text"):Connect(apply)
	end)
end

local containers = {}
if type(gethui) == "function" then
	local ok, h = pcall(gethui)
	if ok and typeof(h) == "Instance" then table.insert(containers, h) end
end
do
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and typeof(cg) == "Instance" then table.insert(containers, cg) end
end
do
	local ok, pg = pcall(function()
		local lp = game:GetService("Players").LocalPlayer
		return lp and lp:FindFirstChildOfClass("PlayerGui")
	end)
	if ok and typeof(pg) == "Instance" then table.insert(containers, pg) end
end

for _, c in ipairs(containers) do
	pcall(function()
		for _, d in ipairs(c:GetDescendants()) do
			processObj(d)
		end
		c.DescendantAdded:Connect(processObj)
	end)
end
