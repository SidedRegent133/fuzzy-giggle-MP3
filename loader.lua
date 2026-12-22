--!strict
-- loader.lua
-- LocalScript launcher for gui.lua.
-- NOTE: This remote loadstring pattern requires an executor environment.
-- It is NOT supported by ordinary Roblox Studio LocalScripts.

local GUI_URL = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/gui.lua"

local function launch()
    local response = game:HttpGet(GUI_URL)
    local chunk, compileError = loadstring(response)
    assert(chunk, "Could not compile gui.lua: " .. tostring(compileError))
    chunk()
end

local ok, err = pcall(launch)
if not ok then
    warn("[MusicPlayer] GUI failed to load: " .. tostring(err))
end
