-- Fuzzy Giggle MP3 • WindUI launcher
-- Cache-busted so older GUI source isn't reused by the executor.

local BUILD = "windui-refresh-20261222-2"
local GUI_URL = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/gui.lua?build=" .. BUILD

local function fetchText(url)
    if type(httpget) == "function" then
        return httpget(url)
    end
    return game:HttpGet(url)
end

local ok, err = pcall(function()
    local source = fetchText(GUI_URL)
    assert(type(source) == "string" and #source > 0, "WindUI gui.lua download was empty")

    local chunk, compileError = loadstring(source)
    assert(chunk, "WindUI gui.lua compilation failed: " .. tostring(compileError))

    chunk()
end)

if not ok then
    warn("[FuzzyGiggle WindUI] Launcher failed: " .. tostring(err))
else
    print("[FuzzyGiggle WindUI] Loaded build " .. BUILD)
end
