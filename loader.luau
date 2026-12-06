local BASE_URL = "https://raw.githubusercontent.com/RandomUsername161/--x7q9-zm4k-ffff--/main/"

local LOBBY_PLACE_ID = 9035888777
local GAME_PLACE_ID = 9181976110

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local genv = (typeof(getgenv) == "function" and getgenv()) or _G
if game.PlaceId ~= LOBBY_PLACE_ID and game.PlaceId ~= GAME_PLACE_ID then
	warn("[Monster TD Hub] Этот скрипт работает в Monster TD (Лобби / Матч).")
	return
end

pcall(function()
	if typeof(isfolder) == "function" and typeof(makefolder) == "function" and not isfolder("MonsterTD_AFK") then
		makefolder("MonsterTD_AFK")
	end
	if typeof(writefile) == "function" then
		writefile("MonsterTD_AFK/loader_url.txt", BASE_URL .. "loader.luau")
	end
end)

local function fetchAndCache(remoteFile: string, localPath: string): string?
	local ok, src = pcall(function()
		return game:HttpGet(BASE_URL .. remoteFile)
	end)
	if ok and type(src) == "string" and #src > 200 then
		pcall(function()
			if typeof(writefile) == "function" then
				writefile(localPath, src)
			end
		end)
		return src
	end
	if typeof(isfile) == "function" and typeof(readfile) == "function" and isfile(localPath) then
		local okR, cached = pcall(readfile, localPath)
		if okR and type(cached) == "string" and #cached > 200 then
			return cached
		end
	end
	return nil
end

local qfn = (typeof(queue_on_teleport) == "function" and queue_on_teleport)
	or (typeof(queueonteleport) == "function" and queueonteleport)
	or (type(syn) == "table" and typeof(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
	or (type(fluxus) == "table" and typeof(fluxus.queue_on_teleport) == "function" and fluxus.queue_on_teleport)
if qfn and not genv.__mtdPublicQueueBound then
	genv.__mtdPublicQueueBound = true
	pcall(qfn, string.format('loadstring(game:HttpGet(%q))()', BASE_URL .. "loader.luau"))
end

local isMatch = (game.PlaceId == GAME_PLACE_ID)
local curRemote = if isMatch then "match.luau" else "lobby.luau"
local curLocal = if isMatch then "MonsterTD_AFK/mtd_match.luau" else "MonsterTD_AFK/monster_td_lobby_hub.luau"
local otherRemote = if isMatch then "lobby.luau" else "match.luau"
local otherLocal = if isMatch then "MonsterTD_AFK/monster_td_lobby_hub.luau" else "MonsterTD_AFK/mtd_match.luau"

task.spawn(function()
	fetchAndCache(otherRemote, otherLocal)
end)

local src = fetchAndCache(curRemote, curLocal)
if not src then
	warn("[Monster TD Hub] Не удалось загрузить " .. curRemote)
	return
end

local fn, err = loadstring(src)
if not fn then
	warn("[Monster TD Hub] Ошибка компиляции: " .. tostring(err))
	return
end
fn()
