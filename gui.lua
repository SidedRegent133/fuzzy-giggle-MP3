--!strict
-- gui.lua
-- Standalone GUI LocalScript payload. Configure Roblox audio asset IDs below.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Loader = {
    Tracks = {
        { id = "loverboy", title = "Loverboy", artist = "From repository", assetId = "", url = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/Loverboy.mp3" },
        { id = "luo-lei-douyin-remix", title = "Luo Lei (Douyin Remix) - DJ XS", artist = "From repository", assetId = "", url = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/Luo%20Lei%20(Douyin%20Remix)%20-%20DJ%20XS%20How%20It%20Feels%20To%20Cook%20A%20Yummy%20Meal%20As%20A%20Boy(1).mp3" },
        { id = "pufferfish-harpoon", title = "Pufferfish Harpoon", artist = "TMZXZ", assetId = "", url = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/Pufferfish%20Harpoon%20by%20TMZXZ%20Fisch.mp3" },
        { id = "trndsttr-lucian-remix", title = "TRNDSTTR (Lucian Remix) [Best Part Only]", artist = "Black Coast", assetId = "", url = "https://raw.githubusercontent.com/SidedRegent133/fuzzy-giggle-MP3/main/SEAN%20O%27PRY%20MEME%20Black%20Coast%20-%20TRNDSTTR%20(Lucian%20Remix)%20%5BBEST%20PART%20ONLY%5D(1).mp3" },
    },
}
function Loader.GetTrack(index)
    return Loader.Tracks[index]
end


local oldGui = playerGui:FindFirstChild("RepositoryMusicPlayer")
if oldGui then
    oldGui:Destroy()
end

local COLORS = {
    background = Color3.fromRGB(18, 19, 23),
    panel = Color3.fromRGB(29, 31, 37),
    panel2 = Color3.fromRGB(39, 42, 49),
    text = Color3.fromRGB(245, 246, 248),
    muted = Color3.fromRGB(155, 160, 171),
    accent = Color3.fromRGB(180, 190, 255),
    border = Color3.fromRGB(58, 61, 70),
}

local function corner(parent, radius)
    local item = Instance.new("UICorner")
    item.CornerRadius = UDim.new(0, radius or 12)
    item.Parent = parent
    return item
end

local function stroke(parent, color, transparency)
    local item = Instance.new("UIStroke")
    item.Color = color or COLORS.border
    item.Transparency = transparency or 0
    item.Thickness = 1
    item.Parent = parent
    return item
end

local function makeLabel(parent, text, size, color, font)
    local item = Instance.new("TextLabel")
    item.BackgroundTransparency = 1
    item.Text = text
    item.TextColor3 = color or COLORS.text
    item.TextSize = size or 14
    item.Font = font or Enum.Font.Gotham
    item.TextXAlignment = Enum.TextXAlignment.Left
    item.Parent = parent
    return item
end

local function makeButton(parent, text, width, height)
    local item = Instance.new("TextButton")
    item.Size = UDim2.fromOffset(width, height)
    item.BackgroundColor3 = COLORS.panel2
    item.Text = text
    item.TextColor3 = COLORS.text
    item.TextSize = 15
    item.Font = Enum.Font.GothamMedium
    item.AutoButtonColor = false
    item.Parent = parent
    corner(item, 10)
    item.MouseEnter:Connect(function()
        TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.border}):Play()
    end)
    item.MouseLeave:Connect(function()
        TweenService:Create(item, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.panel2}):Play()
    end)
    return item
end

local screen = Instance.new("ScreenGui")
screen.Name = "RepositoryMusicPlayer"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = false
screen.Parent = playerGui

local root = Instance.new("Frame")
root.Name = "Window"
root.AnchorPoint = Vector2.new(0.5, 0.5)
root.Position = UDim2.fromScale(0.5, 0.5)
root.Size = UDim2.fromOffset(390, 500)
root.BackgroundColor3 = COLORS.background
root.Parent = screen

-- Drag the player using its top header area.
-- A dedicated handle avoids relying on clicks bubbling from child GUI objects.
local dragHandle = Instance.new("TextButton")
dragHandle.Name = "DragHandle"
dragHandle.BackgroundTransparency = 1
dragHandle.BorderSizePixel = 0
dragHandle.Text = ""
dragHandle.AutoButtonColor = false
dragHandle.Active = true
dragHandle.Position = UDim2.fromOffset(0, 0)
dragHandle.Size = UDim2.new(1, 0, 0, 84)
dragHandle.ZIndex = 20
dragHandle.Parent = root

local dragging = false
local dragStart = nil
local startPosition = nil

dragHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = root.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        root.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

corner(root, 18)
stroke(root, COLORS.border)

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 18)
padding.PaddingBottom = UDim.new(0, 16)
padding.PaddingLeft = UDim.new(0, 18)
padding.PaddingRight = UDim.new(0, 18)
padding.Parent = root

local header = makeLabel(root, "NOW PLAYING", 11, COLORS.muted, Enum.Font.GothamBold)
header.Size = UDim2.new(1, 0, 0, 18)

local title = makeLabel(root, "Choose a track", 21, COLORS.text, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(0, 27)
title.Size = UDim2.new(1, 0, 0, 30)
title.TextTruncate = Enum.TextTruncate.AtEnd

local artist = makeLabel(root, "Repository music player", 13, COLORS.muted)
artist.Position = UDim2.fromOffset(0, 59)
artist.Size = UDim2.new(1, 0, 0, 20)

local art = Instance.new("Frame")
art.Position = UDim2.fromOffset(0, 91)
art.Size = UDim2.new(1, 0, 0, 112)
art.BackgroundColor3 = COLORS.panel
art.Parent = root
corner(art, 14)
local artIcon = makeLabel(art, "♫", 48, COLORS.accent, Enum.Font.GothamBold)
artIcon.Size = UDim2.fromScale(1, 1)
artIcon.TextXAlignment = Enum.TextXAlignment.Center

local status = makeLabel(root, "Ready • configure audio IDs in loader.lua", 11, COLORS.muted)
status.Position = UDim2.fromOffset(0, 211)
status.Size = UDim2.new(1, 0, 0, 18)
status.TextTruncate = Enum.TextTruncate.AtEnd

local controls = Instance.new("Frame")
controls.BackgroundTransparency = 1
controls.Position = UDim2.fromOffset(0, 237)
controls.Size = UDim2.new(1, 0, 0, 42)
controls.Parent = root

local controlLayout = Instance.new("UIListLayout")
controlLayout.FillDirection = Enum.FillDirection.Horizontal
controlLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
controlLayout.VerticalAlignment = Enum.VerticalAlignment.Center
controlLayout.Padding = UDim.new(0, 12)
controlLayout.Parent = controls

local previousButton = makeButton(controls, "PREV", 70, 38)
local playButton = makeButton(controls, "PLAY", 104, 42)
playButton.BackgroundColor3 = COLORS.accent
playButton.TextColor3 = Color3.fromRGB(24, 26, 34)
local nextButton = makeButton(controls, "NEXT", 70, 38)

local playlistTitle = makeLabel(root, "PLAYLIST", 11, COLORS.muted, Enum.Font.GothamBold)
playlistTitle.Position = UDim2.fromOffset(0, 294)
playlistTitle.Size = UDim2.new(1, 0, 0, 18)

local list = Instance.new("ScrollingFrame")
list.Name = "TrackList"
list.Position = UDim2.fromOffset(0, 319)
list.Size = UDim2.new(1, 0, 1, -319)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 3
list.ScrollBarImageColor3 = COLORS.muted
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = root

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 7)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = list

local sound = Instance.new("Sound")
sound.Name = "RepositoryMusicSound"
sound.Volume = 0.5
sound.Looped = false
sound.Parent = screen

local currentIndex = 1
local isPlaying = false
local trackButtons = {}

local function formatTime(seconds)
    seconds = math.max(0, math.floor(seconds or 0))
    return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function updateSelection()
    for index, button in ipairs(trackButtons) do
        button.BackgroundColor3 = (index == currentIndex) and COLORS.panel2 or COLORS.panel
    end
end

local function showTrack(index)
    currentIndex = math.clamp(index, 1, #Loader.Tracks)
    local track = Loader.GetTrack(currentIndex)
    title.Text = track.title
    artist.Text = track.artist or "Unknown artist"
    updateSelection()
end

local function resolveTrackAsset(track)
    if track.assetId and track.assetId ~= "" then
        if string.find(track.assetId, "rbxassetid://", 1, true) then
            return track.assetId
        end
        return "rbxassetid://" .. track.assetId
    end

    -- Optional executor-local asset bridge. GitHub MP3s cannot be used as SoundId URLs.
    local canWrite = type(writefile) == "function"
    local canLoad = type(getcustomasset) == "function" or type(getsynasset) == "function"
    if not (canWrite and canLoad and type(game.HttpGet) == "function") then
        return nil, "This environment has no local-asset bridge (writefile + getcustomasset/getsynasset)."
    end

    local filename = "repository_music_" .. track.id .. ".mp3"
    local ok, result = pcall(function()
        if type(isfile) ~= "function" or not isfile(filename) then
            local bytes = game:HttpGet(track.url)
            assert(type(bytes) == "string" and #bytes > 0, "MP3 download was empty")
            writefile(filename, bytes)
        end
        if type(getcustomasset) == "function" then
            return getcustomasset(filename)
        end
        return getsynasset(filename)
    end)
    if not ok then
        return nil, "MP3 download/local asset failed: " .. tostring(result)
    end
    return result
end

local function playCurrent()
    local track = Loader.GetTrack(currentIndex)
    local assetId, assetError = resolveTrackAsset(track)

    if not assetId then
        isPlaying = false
        playButton.Text = "PLAY"
        status.Text = tostring(assetError or "Track asset unavailable")
        return
    end

    if sound.SoundId ~= assetId then
        sound:Stop()
        sound.SoundId = assetId
    end

    local success, message = pcall(function()
        sound:Play()
    end)

    if success then
        isPlaying = true
        playButton.Text = "PAUSE"
        status.Text = "Playing • " .. track.title
    else
        isPlaying = false
        playButton.Text = "PLAY"
        status.Text = "Could not play this asset. Check its permissions."
        warn("[MusicPlayer] Playback failed:", message)
    end
end

local function selectAndPlay(index)
    showTrack(index)
    playCurrent()
end

for index, track in ipairs(Loader.Tracks) do
    local button = Instance.new("TextButton")
    button.Name = "Track_" .. track.id
    button.Size = UDim2.new(1, 0, 0, 42)
    button.BackgroundColor3 = COLORS.panel
    button.Text = ""
    button.AutoButtonColor = false
    button.LayoutOrder = index
    button.Parent = list
    corner(button, 10)

    local trackName = makeLabel(button, track.title, 12, COLORS.text, Enum.Font.GothamMedium)
    trackName.Position = UDim2.fromOffset(12, 0)
    trackName.Size = UDim2.new(1, -24, 1, 0)
    trackName.TextTruncate = Enum.TextTruncate.AtEnd

    button.Activated:Connect(function()
        selectAndPlay(index)
    end)
    table.insert(trackButtons, button)
end

playButton.Activated:Connect(function()
    if isPlaying then
        sound:Pause()
        isPlaying = false
        playButton.Text = "PLAY"
        status.Text = "Paused"
    else
        if sound.SoundId ~= "" and sound.TimePosition > 0 then
            sound:Resume()
            isPlaying = true
            playButton.Text = "PAUSE"
            status.Text = "Playing • " .. Loader.GetTrack(currentIndex).title
        else
            playCurrent()
        end
    end
end)

previousButton.Activated:Connect(function()
    local index = currentIndex - 1
    if index < 1 then index = #Loader.Tracks end
    selectAndPlay(index)
end)

nextButton.Activated:Connect(function()
    local index = currentIndex + 1
    if index > #Loader.Tracks then index = 1 end
    selectAndPlay(index)
end)

sound.Ended:Connect(function()
    isPlaying = false
    playButton.Text = "PLAY"
    status.Text = "Finished • " .. Loader.GetTrack(currentIndex).title
end)

showTrack(currentIndex)
