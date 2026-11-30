local base = "https://raw.githubusercontent.com/iamherefordiscordonblycauseynotheheh/war-shenanigans-hacks/refs/heads/main/"

for i = 1, 6 do
	local name = "hack" .. i .. ".luau"
	local ok, src = pcall(function() return game:HttpGet(base .. name) end)
	if not ok then
		warn(name .. " download failed: " .. tostring(src))
		break
	end
	local fn, err = loadstring(src)
	if not fn then
		warn(name .. " won't compile: " .. tostring(err))
		warn("file starts with: " .. src:sub(1, 80))
		break
	end
	local ran, res = pcall(fn)
	if not ran then
		warn(name .. " errored: " .. tostring(res))
		break
	end
	task.wait(0.5)
end
