-- Empire Hub - Universal loader
-- Roblox exposes the current UniverseId through game.GameId.
-- To add a universe, insert one entry in UniverseLoaders.

local UniverseLoaders = {
    [7671049560] = {
        Name = "The Forge",
        Url = "https://vampauth.com/v1/loaders/f8163c7ebf826f5604d42ed602f386e3.lua",
    },
    [10773487349] = {
        Name = "Ant Evolution",
        Url = "https://vampauth.com/v1/loaders/69ab449b27e989451321ecbbcccdcfcf.lua",
    },
}

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local universeId = game.GameId
local universe = UniverseLoaders[universeId]
assert(universe, "Empire Hub: unsupported universe (UniverseId " .. tostring(universeId) .. ")")

local compiler = loadstring or load
assert(type(compiler) == "function", "Empire Hub: your executor does not support loadstring")

local source
local downloadError

for attempt = 1, 3 do
    local success, result = pcall(function()
        return game:HttpGet(universe.Url, true)
    end)

    if success and type(result) == "string" and result:find("%S") then
        source = result
        break
    end

    downloadError = result
    if attempt < 3 then
        task.wait(attempt)
    end
end

assert(
    source,
    "Empire Hub: unable to download the loader for " .. universe.Name .. ": " .. tostring(downloadError)
)

local chunk, compileError = compiler(source, "EmpireHub_" .. universe.Name:gsub("%s+", ""))
assert(chunk, "Empire Hub: unable to compile the loader for " .. universe.Name .. ": " .. tostring(compileError))

return chunk()
