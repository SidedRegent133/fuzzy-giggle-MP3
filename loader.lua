--!strict
-- loader.lua
-- Create this file as a ModuleScript named "loader" beside gui.lua.
-- Replace each empty assetId with an audio asset ID that is available to your experience.
-- GitHub MP3/raw URLs are catalogue sources only; Roblox Sound requires Roblox audio assets.

local Loader = {}

Loader.Tracks = {
    {
        id = "loverboy",
        title = "Loverboy",
        artist = "From repository",
        assetId = "", -- Example format: "rbxassetid://1234567890"
        source = "https://github.com/SidedRegent133/fuzzy-giggle-MP3/blob/main/Loverboy.mp3",
    },
    {
        id = "luo-lei-douyin-remix",
        title = "Luo Lei (Douyin Remix) - DJ XS",
        artist = "From repository",
        assetId = "",
        source = "https://github.com/SidedRegent133/fuzzy-giggle-MP3/blob/main/Luo%20Lei%20(Douyin%20Remix)%20-%20DJ%20XS%20How%20It%20Feels%20To%20Cook%20A%20Yummy%20Meal%20As%20A%20Boy(1).mp3",
    },
    {
        id = "pufferfish-harpoon",
        title = "Pufferfish Harpoon",
        artist = "TMZXZ",
        assetId = "",
        source = "https://github.com/SidedRegent133/fuzzy-giggle-MP3/blob/main/Pufferfish%20Harpoon%20by%20TMZXZ%20Fisch.mp3",
    },
    {
        id = "trndsttr-lucian-remix",
        title = "TRNDSTTR (Lucian Remix) [Best Part Only]",
        artist = "Black Coast",
        assetId = "",
        source = "https://github.com/SidedRegent133/fuzzy-giggle-MP3/blob/main/SEAN%20O%27PRY%20MEME%20Black%20Coast%20-%20TRNDSTTR%20(Lucian%20Remix)%20%5BBEST%20PART%20ONLY%5D(1).mp3",
    },
}

function Loader.GetTrack(index)
    return Loader.Tracks[index]
end

function Loader.GetRandomIndex(excludedIndex)
    local count = #Loader.Tracks
    if count <= 1 then
        return 1
    end

    local index = math.random(1, count - 1)
    if index >= excludedIndex then
        index += 1
    end
    return index
end

return Loader
