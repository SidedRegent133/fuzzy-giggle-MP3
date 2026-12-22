-- Repository Music Player launcher
-- Downloads and executes gui.lua from the repository.

local GUI_URL = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/gui.lua"

local function fetchText(url)
    if type(httpget) == "function" then
        return httpget(url)
    end
    return game:HttpGet(url)
end

local ok, err = pcall(function()
    local source = fetchText(GUI_URL)
    assert(type(source) == "string" and #source > 0, "gui.lua download was empty")

    local chunk, compileError = loadstring(source)
    assert(chunk, "gui.lua compilation failed: " .. tostring(compileError))

    chunk()
end)

if not ok then
    warn("[RepositoryMusic] Loader failed: " .. tostring(err))
end
