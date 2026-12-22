-- Repository Music Player - WindUI edition
-- WindUI docs: https://footagesus.github.io/treehub-web/docs/windui
-- Audio files are downloaded from this repository and exposed as local assets by Madium.

-- Remove the legacy hand-built interface left by older versions.
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local localPlayer = Players.LocalPlayer

if localPlayer then
    local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
    if playerGui then
        local legacyGui = playerGui:FindFirstChild("RepositoryMusicPlayer")
        if legacyGui then
            legacyGui:Destroy()
        end
    end
end

local legacySound = SoundService:FindFirstChild("FuzzyGiggleRepositoryPlayer")
if legacySound then
    legacySound:Destroy()
end

-- Destroy the previous WindUI window if this script has already been run.
local sharedEnv = type(getgenv) == "function" and getgenv() or _G
if sharedEnv.__FuzzyGiggleWindUIWindow then
    pcall(function()
        sharedEnv.__FuzzyGiggleWindUIWindow:Destroy()
    end)
    sharedEnv.__FuzzyGiggleWindUIWindow = nil
end

local function fetchText(url)
    if type(httpget) == "function" then
        return httpget(url)
    end
    return game:HttpGet(url)
end

-- Load a pinned WindUI release for reproducible behavior.
local windUISource = fetchText(
    "https://github.com/Footagesus/WindUI/releases/download/1.6.66/main.lua"
)
assert(type(windUISource) == "string" and #windUISource > 0, "WindUI download was empty")

local windUIChunk, windUICompileError = loadstring(windUISource)
assert(windUIChunk, "WindUI compilation failed: " .. tostring(windUICompileError))

local WindUI = windUIChunk()
assert(WindUI, "WindUI failed to initialize")

local tracks = {
    {
        id = "loverboy",
        title = "Loverboy",
        artist = "From repository",
        url = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/Loverboy.mp3",
    },
    {
        id = "luo-lei-douyin-remix",
        title = "Luo Lei (Douyin Remix) - DJ XS",
        artist = "From repository",
        url = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/Luo%20Lei%20(Douyin%20Remix)%20-%20DJ%20XS%20How%20It%20Feels%20To%20Cook%20A%20Yummy%20Meal%20As%20A%20Boy(1).mp3",
    },
    {
        id = "pufferfish-harpoon",
        title = "Pufferfish Harpoon",
        artist = "TMZXZ",
        url = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/Pufferfish%20Harpoon%20by%20TMZXZ%20Fisch.mp3",
    },
    {
        id = "trndsttr-lucian-remix",
        title = "TRNDSTTR (Lucian Remix) [Best Part Only]",
        artist = "Black Coast",
        url = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/SEAN%20O%27PRY%20MEME%20Black%20Coast%20-%20TRNDSTTR%20(Lucian%20Remix)%20%5BBEST%20PART%20ONLY%5D(1).mp3",
    },
}

local Window = WindUI:CreateWindow({
    Title = "Fuzzy Giggle MP3",
    Icon = "music",
    Author = "WindUI Music Player",
    Folder = "FuzzyGiggleMusic",
    Size = UDim2.fromOffset(650, 520),
    MinSize = Vector2.new(520, 440),
    Theme = "Dark",
    Transparent = true,
    Resizable = true,
    NewElements = true,
    HideSearchBar = false,
    SideBarWidth = 190,
    ScrollBarEnabled = true,
    Topbar = {
        Height = 44,
        ButtonsType = "Mac",
    },
})

sharedEnv.__FuzzyGiggleWindUIWindow = Window

local PlayerTab = Window:Tab({
    Title = "Player",
    Icon = "music-2",
})

local LibraryTab = Window:Tab({
    Title = "Library",
    Icon = "list-music",
})

local currentTrackInfo = PlayerTab:Paragraph({
    Title = "Choose a track",
    Desc = "Your GitHub-hosted playlist",
    Image = "disc-3",
    ImageSize = 22,
})

local statusInfo = PlayerTab:Paragraph({
    Title = "Status",
    Desc = "Ready",
    Image = "radio",
    ImageSize = 20,
})

local SoundService = game:GetService("SoundService")
local sound = Instance.new("Sound")
sound.Name = "FuzzyGiggleRepositoryPlayer"
sound.Volume = 0.5
sound.Looped = false
sound.Parent = SoundService

local currentIndex = 1
local currentAssetTrackId = nil
local isPlaying = false
local isPaused = false
local cachedAssets = {}
local playButton

local function setStatus(message)
    statusInfo:SetDesc(tostring(message))
end

local function getCurrentTrack()
    return tracks[currentIndex]
end

local function updateTrackInfo()
    local track = getCurrentTrack()
    currentTrackInfo:SetTitle(track.title)
    currentTrackInfo:SetDesc(track.artist)
end

local function getTrackAsset(track)
    if cachedAssets[track.id] then
        return cachedAssets[track.id]
    end

    local filename = "FuzzyGiggle_" .. track.id .. ".mp3"

    -- Madium can expose an existing workspace file as an audio content URL.
    if type(isfile) == "function" and isfile(filename)
        and type(getcustomasset) == "function" then
        local cacheOK, cachedId = pcall(getcustomasset, filename)
        if cacheOK and type(cachedId) == "string" and cachedId ~= "" then
            cachedAssets[track.id] = cachedId
            return cachedId
        end
    end

    setStatus("Downloading " .. track.title .. " from GitHub...")

    local downloadOK, bytes = pcall(function()
        return fetchText(track.url)
    end)

    if not downloadOK then
        return nil, "Download failed: " .. tostring(bytes)
    end

    if type(bytes) ~= "string" or #bytes == 0 then
        return nil, "GitHub returned an empty MP3 file."
    end

    local assetOK, contentId = pcall(function()
        -- Madium's writecustomasset writes the bytes and returns a usable content ID.
        if type(writecustomasset) == "function" then
            return writecustomasset(filename, bytes)
        end

        -- Fallback for environments exposing the split filesystem functions.
        if type(writefile) == "function" and type(getcustomasset) == "function" then
            writefile(filename, bytes)
            return getcustomasset(filename)
        end

        error("This Madium build does not expose writecustomasset or writefile + getcustomasset.")
    end)

    if not assetOK then
        return nil, "Local audio asset creation failed: " .. tostring(contentId)
    end

    if type(contentId) ~= "string" or contentId == "" then
        return nil, "The local asset function did not return an audio content ID."
    end

    cachedAssets[track.id] = contentId
    return contentId
end

local function stopPlayback()
    pcall(function()
        sound:Stop()
    end)
    isPlaying = false
    isPaused = false
    currentAssetTrackId = nil
    if playButton then
        playButton:SetTitle("Play")
    end
end

local function playCurrent()
    local track = getCurrentTrack()

    if isPaused and currentAssetTrackId == track.id and sound.SoundId ~= "" then
        local resumeOK, resumeError = pcall(function()
            sound:Resume()
        end)

        if resumeOK then
            isPlaying = true
            isPaused = false
            playButton:SetTitle("Pause")
            setStatus("Playing • " .. track.title)
        else
            setStatus("Resume failed: " .. tostring(resumeError))
        end
        return
    end

    setStatus("Preparing " .. track.title .. "...")

    local assetId, assetError = getTrackAsset(track)
    if not assetId then
        isPlaying = false
        isPaused = false
        playButton:SetTitle("Play")
        setStatus(assetError or "Could not load this MP3.")
        warn("[FuzzyGiggleMusic] " .. tostring(assetError))
        return
    end

    local playOK, playError = pcall(function()
        sound:Stop()
        sound.SoundId = assetId
        sound.TimePosition = 0
        sound:Play()
    end)

    if not playOK then
        isPlaying = false
        isPaused = false
        playButton:SetTitle("Play")
        setStatus("Playback failed: " .. tostring(playError))
        warn("[FuzzyGiggleMusic] Playback failed: " .. tostring(playError))
        return
    end

    currentAssetTrackId = track.id
    isPlaying = true
    isPaused = false
    playButton:SetTitle("Pause")
    setStatus("Loading audio • " .. track.title)
end

local function selectTrack(index, shouldPlay)
    currentIndex = ((index - 1) % #tracks) + 1
    updateTrackInfo()

    if shouldPlay then
        playCurrent()
    else
        stopPlayback()
        setStatus("Selected • " .. getCurrentTrack().title)
    end
end

playButton = PlayerTab:Button({
    Title = "Play",
    Icon = "play",
    Callback = function()
        if isPlaying then
            local pauseOK, pauseError = pcall(function()
                sound:Pause()
            end)

            if pauseOK then
                isPlaying = false
                isPaused = true
                playButton:SetTitle("Play")
                setStatus("Paused • " .. getCurrentTrack().title)
            else
                setStatus("Pause failed: " .. tostring(pauseError))
            end
        else
            playCurrent()
        end
    end,
})

PlayerTab:Button({
    Title = "Previous track",
    Icon = "skip-back",
    Callback = function()
        selectTrack(currentIndex - 1, true)
    end,
})

PlayerTab:Button({
    Title = "Next track",
    Icon = "skip-forward",
    Callback = function()
        selectTrack(currentIndex + 1, true)
    end,
})

local trackNames = {}
local trackIndexByName = {}

for index, track in ipairs(tracks) do
    trackNames[index] = track.title
    trackIndexByName[track.title] = index
end

PlayerTab:Dropdown({
    Title = "Select track",
    Values = trackNames,
    Value = trackNames[1],
    SearchBarEnabled = true,
    Callback = function(selected)
        local index = trackIndexByName[selected]
        if index then
            selectTrack(index, false)
        end
    end,
})

PlayerTab:Slider({
    Title = "Volume",
    Desc = "Adjust playback volume",
    Value = {
        Min = 0,
        Max = 100,
        Default = 50,
    },
    Step = 5,
    Callback = function(value)
        sound.Volume = math.clamp(value / 100, 0, 1)
    end,
})

LibraryTab:Paragraph({
    Title = "GitHub playlist",
    Desc = "Select any track below to download and play it from the repository.",
    Image = "github",
    ImageSize = 22,
})

for index, track in ipairs(tracks) do
    LibraryTab:Button({
        Title = track.title,
        Desc = track.artist,
        Icon = "play",
        Callback = function()
            selectTrack(index, true)
        end,
    })
end

sound.Loaded:Connect(function()
    if isPlaying then
        setStatus("Playing • " .. getCurrentTrack().title)
    end
end)

sound.Ended:Connect(function()
    isPlaying = false
    isPaused = false
    if playButton then
        playButton:SetTitle("Play")
    end
    setStatus("Finished • " .. getCurrentTrack().title)
end)

updateTrackInfo()
setStatus("Ready • select a track and press Play")

WindUI:Notify({
    Title = "Repository Music",
    Content = "WindUI player loaded.",
    Duration = 3,
    Icon = "music",
})
