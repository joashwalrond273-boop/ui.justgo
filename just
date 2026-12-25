
--UI library designed and developed by Barlas discord: 5nqs


local Icons = {
    crosshairs = "rbxassetid://96677288280405",
    ghost      = "rbxassetid://95400397758754",
    mouse      = "rbxassetid://74350468513068",
    user       = "rbxassetid://97066657594742",
    pallet     = "rbxassetid://83365140694071",
    hammer     = "rbxassetid://118512898552101",
    code       = "rbxassetid://100793810819046",
    save       = "rbxassetid://136566823798983",
    feather    = "rbxassetid://130188814728078",
    crown      = "rbxassetid://73317911385704",
    dagger     = "rbxassetid://133081986539088",
    baby       = "rbxassetid://127135446273067",
    ad         = "rbxassetid://134916447199398",
    axe_battle = "rbxassetid://91285868461583",
    avatar     = "rbxassetid://0",
}

local FontURLs = {
    FontAwesome = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/FontAwesome.ttf",
    Museo500    = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/Museo500.ttf",
    Museo900    = "https://raw.githubusercontent.com/B5RLAS/Neverlose/main/Font/Museo900.ttf",
}

local function LoadFont(name)
    local ok, result = pcall(function()
        local folder = "NeverloseUI"
        if isfolder and not isfolder(folder) then makefolder(folder) end
        local ttf = folder .. "/" .. name .. ".ttf"
        if not (isfile and isfile(ttf)) then
            writefile(ttf, game:HttpGet(FontURLs[name]))
        end
        local json = folder .. "/" .. name .. ".json"
        writefile(json, game:GetService("HttpService"):JSONEncode({
            name = name,
            faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(ttf) } },
        }))
        return Font.new(getcustomasset(json), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    end)
    if ok then return result end
    warn("[NeverloseUI] font load failed (" .. name .. "): " .. tostring(result))
    return nil
end

local Fonts = {
    Museo500    = LoadFont("Museo500"),
    Museo900    = LoadFont("Museo900"),
    FontAwesome = LoadFont("FontAwesome"),
}

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local LocalPlayer      = Players.LocalPlayer

-- Single shared pointer dispatcher. Only one control can be dragged at a time,
-- so every slider / gold-on colour picker funnels its move events through one
-- global connection instead of each opening its own InputChanged closure that
-- would keep firing for the whole session, for every control in the menu.
local activePointer
UserInputService.InputChanged:Connect(function(i)
    local t = i.UserInputType
    if activePointer and (t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch) then
        activePointer(i.Position)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    local t = i.UserInputType
    if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then activePointer = nil end
end)

-- True while `o` has no hidden ancestor, so decorative loops can idle whenever
-- the menu / tab that owns them is off screen.
local function isShown(o)
    while o and o ~= game do
        if o:IsA("GuiObject") and not o.Visible then return false end
        if o:IsA("ScreenGui") and not o.Enabled then return false end
        o = o.Parent
    end
    return true
end

local Theme = {
    Accent        = Color3.fromRGB(138, 43, 226),   -- violet
    Text          = Color3.fromRGB(245, 242, 255),
    TextDisabled  = Color3.fromRGB(152, 138, 178),
    Border        = Color3.fromRGB(205, 185, 245),  BorderTransparency = 0.97,
    FrameInactive = Color3.fromRGB(24, 16, 36),
    FrameActive   = Color3.fromRGB(44, 28, 66),
    Button        = Color3.fromRGB(30, 20, 46),
    ButtonHovered = Color3.fromRGB(48, 32, 70),
    ButtonActive  = Color3.fromRGB(66, 44, 94),
    GroupBoxBg    = Color3.fromRGB(18, 12, 28),
    WindowBg      = Color3.fromRGB(10, 6, 16),
    Font          = Fonts.Museo500 or Enum.Font.GothamMedium,
    FontBold      = Fonts.Museo900 or Enum.Font.GothamBlack,
    TextSize      = 19,
}

-- Selectable themes. "Violet" is the default look the menu ships with.
local THEME_COLOR_KEYS = {
    "Accent", "Text", "TextDisabled", "Border", "FrameInactive", "FrameActive",
    "Button", "ButtonHovered", "ButtonActive", "GroupBoxBg", "WindowBg",
}
local Themes = {
    Crimson = {
        Accent        = Color3.fromRGB(220, 20, 60),
        Text          = Color3.fromRGB(255, 255, 255),
        TextDisabled  = Color3.fromRGB(158, 122, 130),
        Border        = Color3.fromRGB(255, 255, 255),
        FrameInactive = Color3.fromRGB(24, 9, 13),
        FrameActive   = Color3.fromRGB(48, 15, 23),
        Button        = Color3.fromRGB(30, 11, 16),
        ButtonHovered = Color3.fromRGB(50, 17, 24),
        ButtonActive  = Color3.fromRGB(70, 23, 32),
        GroupBoxBg    = Color3.fromRGB(20, 8, 11),
        WindowBg      = Color3.fromRGB(10, 4, 6),
    },
    Golden = {
        Accent        = Color3.fromRGB(255, 191, 64),
        Text          = Color3.fromRGB(255, 250, 235),
        TextDisabled  = Color3.fromRGB(176, 150, 100),
        Border        = Color3.fromRGB(255, 225, 160),
        FrameInactive = Color3.fromRGB(30, 24, 10),
        FrameActive   = Color3.fromRGB(58, 46, 18),
        Button        = Color3.fromRGB(36, 28, 12),
        ButtonHovered = Color3.fromRGB(58, 46, 20),
        ButtonActive  = Color3.fromRGB(80, 63, 28),
        GroupBoxBg    = Color3.fromRGB(24, 19, 8),
        WindowBg      = Color3.fromRGB(14, 11, 5),
    },
    Icy = {
        Accent        = Color3.fromRGB(90, 200, 255),
        Text          = Color3.fromRGB(240, 252, 255),
        TextDisabled  = Color3.fromRGB(140, 170, 190),
        Border        = Color3.fromRGB(200, 235, 255),
        FrameInactive = Color3.fromRGB(10, 22, 30),
        FrameActive   = Color3.fromRGB(18, 40, 54),
        Button        = Color3.fromRGB(13, 27, 36),
        ButtonHovered = Color3.fromRGB(20, 44, 60),
        ButtonActive  = Color3.fromRGB(28, 60, 80),
        GroupBoxBg    = Color3.fromRGB(8, 18, 25),
        WindowBg      = Color3.fromRGB(5, 11, 16),
    },
    Violet = {
        Accent        = Color3.fromRGB(138, 43, 226),
        Text          = Color3.fromRGB(245, 242, 255),
        TextDisabled  = Color3.fromRGB(152, 138, 178),
        Border        = Color3.fromRGB(205, 185, 245),
        FrameInactive = Color3.fromRGB(24, 16, 36),
        FrameActive   = Color3.fromRGB(44, 28, 66),
        Button        = Color3.fromRGB(30, 20, 46),
        ButtonHovered = Color3.fromRGB(48, 32, 70),
        ButtonActive  = Color3.fromRGB(66, 44, 94),
        GroupBoxBg    = Color3.fromRGB(18, 12, 28),
        WindowBg      = Color3.fromRGB(10, 6, 16),
    },
    Lavender = {
        Accent        = Color3.fromRGB(178, 158, 235),
        Text          = Color3.fromRGB(250, 248, 255),
        TextDisabled  = Color3.fromRGB(168, 160, 192),
        Border        = Color3.fromRGB(222, 212, 248),
        FrameInactive = Color3.fromRGB(30, 26, 42),
        FrameActive   = Color3.fromRGB(52, 46, 72),
        Button        = Color3.fromRGB(36, 31, 50),
        ButtonHovered = Color3.fromRGB(54, 47, 76),
        ButtonActive  = Color3.fromRGB(72, 62, 100),
        GroupBoxBg    = Color3.fromRGB(26, 22, 36),
        WindowBg      = Color3.fromRGB(15, 13, 22),
    },
    Cyan = {
        Accent        = Color3.fromRGB(24, 224, 224),
        Text          = Color3.fromRGB(235, 250, 252),
        TextDisabled  = Color3.fromRGB(132, 168, 178),
        Border        = Color3.fromRGB(190, 240, 245),
        FrameInactive = Color3.fromRGB(10, 28, 32),
        FrameActive   = Color3.fromRGB(18, 46, 52),
        Button        = Color3.fromRGB(13, 34, 40),
        ButtonHovered = Color3.fromRGB(20, 52, 60),
        ButtonActive  = Color3.fromRGB(28, 70, 80),
        GroupBoxBg    = Color3.fromRGB(8, 24, 28),
        WindowBg      = Color3.fromRGB(5, 14, 17),
    },
    Hacker = {
        Accent        = Color3.fromRGB(46, 204, 113),
        Text          = Color3.fromRGB(235, 255, 242),
        TextDisabled  = Color3.fromRGB(126, 168, 142),
        Border        = Color3.fromRGB(170, 240, 195),
        FrameInactive = Color3.fromRGB(10, 30, 18),
        FrameActive   = Color3.fromRGB(18, 48, 30),
        Button        = Color3.fromRGB(13, 36, 22),
        ButtonHovered = Color3.fromRGB(20, 54, 34),
        ButtonActive  = Color3.fromRGB(28, 72, 46),
        GroupBoxBg    = Color3.fromRGB(8, 26, 15),
        WindowBg      = Color3.fromRGB(5, 15, 9),
    },
    Cyberpunk = {
        Accent        = Color3.fromRGB(255, 40, 160),
        Text          = Color3.fromRGB(240, 235, 255),
        TextDisabled  = Color3.fromRGB(150, 120, 185),
        Border        = Color3.fromRGB(90, 240, 255),
        FrameInactive = Color3.fromRGB(22, 12, 38),
        FrameActive   = Color3.fromRGB(40, 20, 64),
        Button        = Color3.fromRGB(28, 14, 48),
        ButtonHovered = Color3.fromRGB(46, 22, 74),
        ButtonActive  = Color3.fromRGB(64, 30, 100),
        GroupBoxBg    = Color3.fromRGB(16, 8, 28),
        WindowBg      = Color3.fromRGB(8, 4, 16),
    },
    Firework = {
        Accent        = Color3.fromRGB(255, 170, 60),
        Text          = Color3.fromRGB(240, 244, 255),
        TextDisabled  = Color3.fromRGB(140, 150, 180),
        Border        = Color3.fromRGB(120, 190, 255),
        FrameInactive = Color3.fromRGB(18, 20, 42),
        FrameActive   = Color3.fromRGB(30, 34, 66),
        Button        = Color3.fromRGB(22, 25, 52),
        ButtonHovered = Color3.fromRGB(36, 40, 78),
        ButtonActive  = Color3.fromRGB(52, 58, 104),
        GroupBoxBg    = Color3.fromRGB(12, 14, 32),
        WindowBg      = Color3.fromRGB(6, 8, 20),
    },
}

-- Fonts offered by the INTERFACE menu's "Font" drop list (bold is used for titles).
local function enumFont(name)
    local ok, f = pcall(function() return Enum.Font[name] end)
    return ok and f or Enum.Font.GothamMedium
end
local FONT_LIST = { "Museo", "Gotham", "Gotham Bold", "Jura", "Code", "Arcade", "Sci-Fi", "Fantasy", "Antique", "Roboto", "Source Sans", "Oswald", "Nunito", "Garamond" }
local FontOptions = {
    ["Museo"]       = { regular = Fonts.Museo500, bold = Fonts.Museo900 },
    ["Gotham"]      = { regular = enumFont("GothamMedium"), bold = enumFont("GothamBold") },
    ["Gotham Bold"] = { regular = enumFont("GothamBold"), bold = enumFont("GothamBlack") },
    ["Jura"]        = { regular = enumFont("Jura"), bold = enumFont("Jura") },
    ["Code"]        = { regular = enumFont("Code"), bold = enumFont("Code") },
    ["Arcade"]      = { regular = enumFont("Arcade"), bold = enumFont("Arcade") },
    ["Sci-Fi"]      = { regular = enumFont("SciFi"), bold = enumFont("SciFi") },
    ["Fantasy"]     = { regular = enumFont("Fantasy"), bold = enumFont("Fantasy") },
    ["Antique"]     = { regular = enumFont("Antique"), bold = enumFont("Antique") },
    ["Roboto"]      = { regular = enumFont("Roboto"), bold = enumFont("RobotoCondensed") },
    ["Source Sans"] = { regular = enumFont("SourceSans"), bold = enumFont("SourceSansBold") },
    ["Oswald"]      = { regular = enumFont("Oswald"), bold = enumFont("Oswald") },
    ["Nunito"]      = { regular = enumFont("Nunito"), bold = enumFont("Nunito") },
    ["Garamond"]    = { regular = enumFont("Garamond"), bold = enumFont("Garamond") },
}

local function applyFont(obj, font)
    if not (obj and font) then return end
    if typeof(font) == "Font" then obj.FontFace = font else obj.Font = font end
end
local function colorKey(c)
    return math.floor(c.R * 255 + 0.5) .. "_" .. math.floor(c.G * 255 + 0.5) .. "_" .. math.floor(c.B * 255 + 0.5)
end

local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k == "Font" and typeof(v) == "Font" then
            o.FontFace = v
        elseif k ~= "Parent" then
            o[k] = v
        end
    end
    for _, c in ipairs(children or {}) do c.Parent = o end
    if props and props.Parent then o.Parent = props.Parent end
    return o
end

local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function Stroke(color, trans)
    return New("UIStroke", {
        Color = color or Theme.Border,
        Transparency = trans or Theme.BorderTransparency,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1,
    })
end

local function Tween(obj, t, props, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function Label(props)
    props.BackgroundTransparency = 1
    props.Font = props.Font or Theme.Font
    props.TextSize = props.TextSize or Theme.TextSize
    props.TextColor3 = props.TextColor3 or Theme.Text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return New("TextLabel", props)
end

local function Icon(id, size, color, props)
    props = props or {}
    props.BackgroundTransparency = 1
    props.Image = id or ""
    props.ImageColor3 = color or Theme.Accent
    props.Size = UDim2.fromOffset(size, size)
    props.ScaleType = Enum.ScaleType.Fit
    return New("ImageLabel", props)
end

local function GetParentGui()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local ok2, core = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and core then
        local test = pcall(function() local f = Instance.new("Folder"); f.Parent = core; f:Destroy() end)
        if test then return core end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local Library = { Flags = {}, Icons = Icons, Theme = Theme, FONT_LIST = FONT_LIST, ToggleKey = Enum.KeyCode.Insert }
Library.__index = Library

-- ==== Built-in background-music player =================================
-- A small, self-contained music player that ships with the UI. Both the
-- backend and the menu that drives it live here in the library, so the
-- script that builds the rest of the menu does not have to carry it.
local SoundService = game:GetService("SoundService")
local HttpService  = game:GetService("HttpService")

-- Built-in tracks that ship with the menu. They always appear in
-- "Select Music" and are locked so they cannot be deleted.
local BGM_PRESETS = {
    { id = "101942928369299", Title = "Faded" },
    { id = "122655297602541", Title = "Meant to be" },
    { id = "121631120131597", Title = "did i tell you" },
}

-- Ids that used to ship as built-ins but were removed, so a save file from an
-- earlier build cannot bring them back.
local BGM_RETIRED = {
    ["98250122413808"] = true,   -- Legacy
    ["71792887336304"] = true,   -- broke my heart
    ["110788401793874"] = true,  -- hello
}

local BGM = {
    Volume = 1, Pitch = 1,
    IsPlaying = false,
    CurrentId = nil, CurrentTitle = "None",
    Folder = "NeverloseUI",
    File = "NeverloseUI/BGM.json",
    Tracks = {},            -- ordered { { id = "123", Title = "name" }, ... }
    Window = nil,           -- set by CreateWindow so we can fire toasts
}

-- Built-in ids, kept as a lookup so they count as non-deletable and stay out
-- of the save file (only custom tracks are persisted).
local presetSet = {}
local function isPreset(id) return presetSet[tostring(id)] == true end
local function seedPresets()
    for _, p in ipairs(BGM_PRESETS) do
        presetSet[p.id] = true
        if not BGM:Has(p.id) then
            table.insert(BGM.Tracks, { id = p.id, Title = p.Title })
        end
    end
end

local bgmSound = Instance.new("Sound")
bgmSound.Name = "NeverloseBGM"
bgmSound.Looped = true
bgmSound.Volume = BGM.Volume
bgmSound.PlaybackSpeed = BGM.Pitch
bgmSound.Parent = SoundService

function BGM:Has(id)
    id = tostring(id or "")
    for _, t in ipairs(BGM.Tracks) do if t.id == id then return true end end
    return false
end

function BGM:Add(id, title)
    id = tostring(id or ""):match("%d+") or ""
    title = tostring(title or "")
    if id == "" or title == "" then return false, "id and title are required" end
    if BGM:Has(id) then return false, "already in the list" end
    table.insert(BGM.Tracks, { id = id, Title = title })
    return true
end

function BGM:Remove(id)
    id = tostring(id or "")
    if isPreset(id) then return false, "presets cannot be deleted" end
    for i, t in ipairs(BGM.Tracks) do
        if t.id == id then
            table.remove(BGM.Tracks, i)
            if BGM.CurrentId == id then BGM.CurrentId, BGM.CurrentTitle = nil, "None" end
            return true
        end
    end
    return false, "not found"
end

function BGM:Titles()
    local out = {}
    for i, t in ipairs(BGM.Tracks) do out[i] = t.Title .. " (" .. t.id .. ")" end
    return out
end

function BGM:SetTrack(id)
    id = tostring(id or "")
    for _, t in ipairs(BGM.Tracks) do
        if t.id == id then BGM.CurrentId, BGM.CurrentTitle = t.id, t.Title; return true end
    end
    return false
end

function BGM:Play()
    if not BGM.CurrentId then return false end
    bgmSound.SoundId = "rbxassetid://" .. BGM.CurrentId
    bgmSound:Play()
    BGM.IsPlaying = true
    return true
end

function BGM:Stop()
    bgmSound:Stop()
    BGM.IsPlaying = false
end

function BGM:Toggle(on)
    if on == nil then on = not BGM.IsPlaying end
    if on then BGM:Play() else BGM:Stop() end
    return BGM.IsPlaying
end

function BGM:SetVolume(v) BGM.Volume = v; bgmSound.Volume = v end
function BGM:SetPitch(v) BGM.Pitch = v; bgmSound.PlaybackSpeed = v end

function BGM:Save()
    return (pcall(function()
        if isfolder and not isfolder(BGM.Folder) then makefolder(BGM.Folder) end
        -- Only custom tracks are persisted; built-in presets ship with the menu
        -- and must never be written to (or removed from) the save file.
        local custom = {}
        for _, t in ipairs(BGM.Tracks) do
            if not isPreset(t.id) then table.insert(custom, { id = t.id, Title = t.Title }) end
        end
        writefile(BGM.File, HttpService:JSONEncode({
            Volume = BGM.Volume, Pitch = BGM.Pitch,
            CurrentId = BGM.CurrentId, Tracks = custom,
        }))
    end))
end

function BGM:Load()
    -- Make sure the built-in tracks are always present, even without a save file.
    seedPresets()
    local ok, data = pcall(function()
        if not (isfile and isfile(BGM.File)) then error("no saved file") end
        return HttpService:JSONDecode(readfile(BGM.File))
    end)
    if not ok or type(data) ~= "table" then return false end
    -- Append any custom tracks that were saved, skipping retired built-ins so a
    -- stale save file cannot bring removed songs back.
    if type(data.Tracks) == "table" then
        for _, t in ipairs(data.Tracks) do
            local tid = tostring(t.id or "")
            if tid ~= "" and not isPreset(tid) and not BGM_RETIRED[tid] and not BGM:Has(tid) then
                table.insert(BGM.Tracks, { id = tid, Title = tostring(t.Title or ("Track " .. tid)) })
            end
        end
    end
    if tonumber(data.Volume) then BGM.Volume = tonumber(data.Volume); bgmSound.Volume = BGM.Volume end
    if tonumber(data.Pitch) then BGM.Pitch = tonumber(data.Pitch); bgmSound.PlaybackSpeed = BGM.Pitch end
    if data.CurrentId then BGM:SetTrack(data.CurrentId) end
    return true
end

-- Pull in any previously saved library on startup (tracks + volume/pitch).
BGM:Load()

-- Expose the player (and the section it builds) to the host script.
Library.BGM = BGM

-- Build the music menu into `Sub` (a section / subtab handle). Everything lives
-- in one un-named panel: the spinning reel on top, then the transport, the
-- track picker and the save/load buttons.
local function buildBgmMenu(Sub)
    if not Sub or not Sub.AddGroup then return end
    -- Remember the section so the host script can drop its own groups in here.
    BGM.Section = Sub
    local function toast(text) if BGM.Window then BGM.Window:Notify(text, "BGM") end end

    local g = Sub:AddGroup(nil, nil, "Left", 0)

    -- Hero reel that spins while music plays.
    g:AddReel({
        Height = 118,
        IsPlaying = function() return BGM.IsPlaying end,
        Title = function() return BGM.CurrentTitle end,
    })

    g:AddCheckbox({
        Name = "Play Music", Default = BGM.IsPlaying, Flag = "bgm_play", Notify = false,
        Callback = function(v)
            if v and not BGM.CurrentId then BGM:SetTrack(BGM.Tracks[1] and BGM.Tracks[1].id) end
            BGM:Toggle(v)
            toast(v and ("Playing " .. BGM.CurrentTitle) or "Music stopped")
        end,
    })
    g:AddSlider({ Name = "Volume", Min = 0, Max = 5, Default = BGM.Volume, Decimals = 1, Flag = "bgm_volume",
        Callback = function(v) BGM:SetVolume(v) end })
    g:AddSlider({ Name = "Pitch", Min = 0.5, Max = 2, Default = BGM.Pitch, Decimals = 2, Flag = "bgm_pitch",
        Callback = function(v) BGM:SetPitch(v) end })

    g:AddSeparator()

    local dropdown
    dropdown = g:AddDropdown({
        Name = "Select Music", Items = BGM:Titles(), Flag = "bgm_track",
        Default = BGM.CurrentId and (BGM.CurrentTitle .. " (" .. BGM.CurrentId .. ")") or nil,
        Callback = function(sel)
            local id = tostring(sel or ""):match("%((%d+)%)")
            if id and BGM:SetTrack(id) and BGM.IsPlaying then BGM:Play() end
        end,
    })

    g:AddSeparator()

    local idBox    = g:AddInput({ Name = "New Music ID", Placeholder = "128586477335903", Flag = "bgm_new_id" })
    local titleBox = g:AddInput({ Name = "Music Title", Placeholder = "insanely cool music", Flag = "bgm_new_title" })
    g:AddButton({ Name = "Add Music", Callback = function()
        local ok, err = BGM:Add(idBox and idBox:Get(), titleBox and titleBox:Get())
        if ok then
            if dropdown then dropdown:Refresh(BGM:Titles()) end
            if idBox then idBox:Set("") end
            if titleBox then titleBox:Set("") end
        end
        toast(ok and "Music added" or tostring(err))
    end })
    g:AddButton({ Name = "Delete Selected", Callback = function()
        local id = tostring(dropdown and dropdown:Get() or ""):match("%((%d+)%)")
        local ok, err = false, "nothing selected"
        if id then ok, err = BGM:Remove(id) end
        if ok and dropdown then dropdown:Refresh(BGM:Titles()) end
        toast(ok and "Music deleted" or tostring(err))
    end })

    g:AddSeparator()

    g:AddButton({ Name = "Save BGM", Callback = function()
        toast(BGM:Save() and "Music settings saved" or "Failed to save")
    end })
    g:AddButton({ Name = "Reload BGM", Callback = function()
        toast(BGM:Load() and ("Loaded - " .. BGM.CurrentTitle) or "No saved settings")
    end })
end

-- ==== Built-in animation studio ========================================
-- Search the Roblox catalog for animation bundles and wear the one you pick
-- on your own character. As with the music player, both the backend and the
-- menu that drives it live here in the library, so the host script does not
-- have to carry them.
local AssetService        = game:GetService("AssetService")
local AvatarEditorService = game:GetService("AvatarEditorService")

local Anim = {
    Results = {}, Selected = nil, SelectedName = nil,
    Wearing = false, CurrentName = "None", Busy = false,
    Backup = nil, SavedMap = nil, OnChange = nil,
    Window = nil, Section = nil,
}

-- anim slot -> Animate folder name
local ANIM_SLOT_FOLDER = {
    idleanimation = "idle", walkanimation = "walk", runanimation = "run",
    jumpanimation = "jump", fallanimation = "fall", climbanimation = "climb",
    swimanimation = "swim", swimidleanimation = "swimidle",
}
-- anim slot -> HumanoidDescription property
local ANIM_DESC_PROP = {
    idleanimation = "IdleAnimation", walkanimation = "WalkAnimation", runanimation = "RunAnimation",
    jumpanimation = "JumpAnimation", fallanimation = "FallAnimation", climbanimation = "ClimbAnimation",
    swimanimation = "SwimAnimation", swimidleanimation = "SwimAnimation",
}
local ANIM_DESC_FOLDERS = {
    IdleAnimation = { "idle" }, WalkAnimation = { "walk" }, RunAnimation = { "run" }, JumpAnimation = { "jump" },
    FallAnimation = { "fall" }, ClimbAnimation = { "climb" }, SwimAnimation = { "swim", "swimidle" },
}
local ANIM_TYPE_ID = {
    [48] = "climbanimation", [50] = "fallanimation", [51] = "idleanimation", [52] = "jumpanimation",
    [53] = "runanimation", [54] = "swimanimation", [55] = "walkanimation",
}

local function animNorm(s) return (string.lower(tostring(s or "")):gsub("[%s_%-]", "")) end
local function animToast(text) if Anim.Window then Anim.Window:Notify(text, "Animations") end end
local function animFire() if Anim.OnChange then task.spawn(Anim.OnChange) end end

-- Work out which anim slot an asset belongs to (numeric AssetType first, then
-- the type name, then a name-substring fallback).
local function animClassify(item)
    local n = tonumber(item.AssetType)
    if n and ANIM_TYPE_ID[n] then return ANIM_TYPE_ID[n] end
    local lt = animNorm(item.AssetType)
    if ANIM_SLOT_FOLDER[lt] then return lt end
    local nm = string.lower(tostring(item.Name or ""))
    if nm:find("swim") then return "swimanimation" end
    if nm:find("idle") then return "idleanimation" end
    if nm:find("walk") then return "walkanimation" end
    if nm:find("run") then return "runanimation" end
    if nm:find("jump") then return "jumpanimation" end
    if nm:find("fall") then return "fallanimation" end
    if nm:find("climb") then return "climbanimation" end
    return nil
end

-- Pull the Animation objects out of an asset id (R15 dummy first, GetObjects fallback).
local function fetchAnimTracks(assetId, slot)
    local out = {}
    local prop = ANIM_DESC_PROP[slot] or "IdleAnimation"
    pcall(function()
        local desc = Instance.new("HumanoidDescription")
        desc[prop] = tonumber(assetId)
        local dummy = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
        local animate = dummy:FindFirstChild("Animate")
        if animate then
            for _, folderName in ipairs(ANIM_DESC_FOLDERS[prop] or {}) do
                local folder = animate:FindFirstChild(folderName)
                if folder then
                    for _, c in ipairs(folder:GetChildren()) do
                        if c:IsA("Animation") and c.AnimationId ~= "" then out[#out + 1] = c:Clone() end
                    end
                end
            end
        end
        dummy:Destroy()
    end)
    if #out == 0 then
        pcall(function()
            local objs = game:GetObjects("rbxassetid://" .. tostring(assetId))
            if not objs or #objs == 0 then return end
            local first = objs[1]
            if first:IsA("Animation") then out[#out + 1] = first:Clone() end
            for _, c in ipairs(first:GetDescendants()) do
                if c:IsA("Animation") and c.AnimationId ~= "" then out[#out + 1] = c:Clone() end
            end
        end)
    end
    return out
end

function Anim:Search(keyword)
    keyword = tostring(keyword or ""):match("^%s*(.-)%s*$")
    if keyword == "" then animToast("Type something to search"); return end
    if Anim.Busy then return end
    Anim.Busy = true; animFire()
    task.spawn(function()
        local params = CatalogSearchParams.new()
        pcall(function()
            params.SearchKeyword = keyword
            params.BundleTypes = { Enum.BundleType.Animations }
            params.SortType = Enum.CatalogSortType.Relevance
            params.Limit = 30
        end)
        local ok, pages = pcall(function() return AvatarEditorService:SearchCatalog(params) end)
        local list = {}
        if ok and pages then
            local pok, page = pcall(function() return pages:GetCurrentPage() end)
            if pok and page then
                for _, e in ipairs(page) do
                    if e.Id and e.Name then list[#list + 1] = { Id = tostring(e.Id), Name = tostring(e.Name) } end
                end
            end
        end
        Anim.Results = list
        Anim.Busy = false
        if #list == 0 then animToast(ok and "No animations found" or "Search failed") end
        animFire()
    end)
end

function Anim:SelectResult(sel)
    if not sel then return end
    local id = tostring(sel):match("%((%d+)%)")
    if not id then return end
    Anim.Selected = id
    Anim.SelectedName = nil
    for _, r in ipairs(Anim.Results) do
        if r.Id == id then Anim.SelectedName = r.Name; break end
    end
end

-- Install a slot map (slot -> { {Name=,AnimationId=}, ... }) onto a character,
-- remembering the original folders once so Stop() can restore them.
local function installAnim(char, map)
    local animate = char:FindFirstChild("Animate") or char:WaitForChild("Animate", 5)
    local human = char:FindFirstChildOfClass("Humanoid")
    if not animate or not human then return false end
    if not Anim.Backup then
        Anim.Backup = {}
        for slot, folderName in pairs(ANIM_SLOT_FOLDER) do
            local folder = animate:FindFirstChild(folderName)
            if folder then
                local list = {}
                for _, o in ipairs(folder:GetChildren()) do
                    if o:IsA("Animation") then list[#list + 1] = { Name = o.Name, AnimationId = o.AnimationId } end
                end
                Anim.Backup[slot] = list
            end
        end
    end
    for _, tr in ipairs(human:GetPlayingAnimationTracks()) do pcall(function() tr:Stop(0) end) end
    animate.Disabled = true
    for slot, list in pairs(map) do
        local folder = animate:FindFirstChild(ANIM_SLOT_FOLDER[slot])
        if folder then
            for _, o in ipairs(folder:GetChildren()) do if o:IsA("Animation") then o:Destroy() end end
            for _, a in ipairs(list) do
                local na = Instance.new("Animation")
                na.Name = a.Name; na.AnimationId = a.AnimationId; na.Parent = folder
            end
        end
    end
    task.wait(0.05)
    animate.Disabled = false
    return true
end

function Anim:UseSelected()
    if Anim.Busy then return end
    if not Anim.Selected then animToast("Pick a result first"); return end
    local id, name = Anim.Selected, Anim.SelectedName or Anim.Selected
    Anim.Busy = true; animFire()
    task.spawn(function()
        local details
        local ok = pcall(function() details = AssetService:GetBundleDetailsAsync(tonumber(id)) end)
        if not ok or type(details) ~= "table" or type(details.Items) ~= "table" then
            Anim.Busy = false; animFire(); animToast("Couldn't load that bundle"); return
        end
        local map = {}
        for _, it in ipairs(details.Items) do
            local slot = animClassify(it)
            if slot then
                local tracks = fetchAnimTracks(it.Id, slot)
                if #tracks > 0 then
                    local list = {}
                    for _, a in ipairs(tracks) do list[#list + 1] = { Name = a.Name, AnimationId = a.AnimationId } end
                    map[slot] = list
                end
            end
        end
        local char = LocalPlayer.Character
        local applied = char and installAnim(char, map)
        Anim.SavedMap = map
        Anim.Wearing = true
        Anim.CurrentName = name
        Anim.Busy = false
        animFire()
        animToast(applied and ("Wearing " .. name) or "Couldn't equip that bundle")
    end)
end

function Anim:Stop()
    local char = LocalPlayer.Character
    local human = char and char:FindFirstChildOfClass("Humanoid")
    local animate = char and char:FindFirstChild("Animate")
    if human then for _, tr in ipairs(human:GetPlayingAnimationTracks()) do pcall(function() tr:Stop(0) end) end end
    if animate then
        animate.Disabled = true
        if Anim.Backup then
            for slot, list in pairs(Anim.Backup) do
                local folder = animate:FindFirstChild(ANIM_SLOT_FOLDER[slot])
                if folder then
                    for _, o in ipairs(folder:GetChildren()) do if o:IsA("Animation") then o:Destroy() end end
                    for _, a in ipairs(list) do
                        local na = Instance.new("Animation")
                        na.Name = a.Name; na.AnimationId = a.AnimationId; na.Parent = folder
                    end
                end
            end
        end
        task.wait(0.05)
        animate.Disabled = false
    end
    Anim.Backup = nil
    Anim.Wearing = false
    Anim.CurrentName = "None"
    animFire()
    animToast("Animations restored")
end

-- Keep the worn animation after a respawn.
if LocalPlayer then
    LocalPlayer.CharacterAdded:Connect(function(char)
        Anim.Backup = nil
        if Anim.Wearing and Anim.SavedMap then
            task.wait(0.5)
            installAnim(char, Anim.SavedMap)
        end
    end)
end

-- Expose the studio (and the section it builds) to the host script.
Library.Anim = Anim

-- Build the animation menu into `Sub`. One un-named panel: the reel on top,
-- the search bar, the results list and the use / stop buttons.
local function buildAnimMenu(Sub)
    if not Sub or not Sub.AddGroup then return end
    Anim.Section = Sub

    -- Header-less so the showcase card sits flush at the top of the panel.
    local g = Sub:AddGroup(nil, nil, "Right", 0)

    g:AddMotion({
        Height = 118,
        Caption = "NOW WEARING",
        EmptyText = "Nothing equipped",
        IsPlaying = function() return Anim.Wearing end,
        Title = function() return Anim.CurrentName end,
    })

    local query = g:AddInput({ Name = "Search", Placeholder = "idle, dance, zombie...", Flag = "anim_query" })
    g:AddButton({ Name = "Search Animations", Callback = function()
        Anim:Search(query and query:Get())
    end })
    local results = g:AddDropdown({ Name = "Results", Items = {}, Flag = "anim_result",
        Callback = function(sel) Anim:SelectResult(sel) end })
    g:AddButton({ Name = "Use Selected", Callback = function() Anim:UseSelected() end })
    g:AddButton({ Name = "Stop", Callback = function() Anim:Stop() end })

    Anim.OnChange = function()
        local items = {}
        for i, r in ipairs(Anim.Results) do items[i] = r.Name .. " (" .. r.Id .. ")" end
        pcall(function() results:Refresh(items) end)
    end
end

function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local Window = { Tabs = {}, CurrentTab = nil }
    -- Let the built-in music player and animation studio raise toasts here.
    BGM.Window = Window
    Anim.Window = Window

    local gui = New("ScreenGui", {
        Name = "NeverloseUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        IgnoreGuiInset = true,
        Parent = GetParentGui(),
    })
    Window.Gui = gui

    local WIDTH, HEIGHT = 860, 500
    -- The tab rail and the content each sit on their own sheet of glass. A real
    -- gap separates the two sheets so they read as two detached pieces instead
    -- of one slab. RAIL_* bounds the rail sheet, PANEL_* the content sheet, and
    -- CONTENT_X/CONTENT_W the inner strip that headers and columns live in.
    -- RAIL_Y is the gap above (and, being centred, below) the rail sheet, so the
    -- side bar is inset from the top and bottom edges instead of running the full
    -- height of the window. The inset is generous so the tab bar reads short and
    -- leaves a pocket underneath for the group-swap arrow bubble.
    local RAIL_X, RAIL_W, RAIL_H, RAIL_Y = 8, 74, HEIGHT - 128, 64
    local PANEL_X, PANEL_W, PANEL_H = 90, WIDTH - 102, HEIGHT
    local CONTENT_X = PANEL_X + 14
    local CONTENT_W = PANEL_W - 28
    local COL_W = math.floor((CONTENT_W - 8) / 2)

    local main = New("CanvasGroup", {
        Name = "Main",
        Size = UDim2.fromOffset(WIDTH, HEIGHT),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = gui,
    })
    Window.Main = main

    local uiScale = New("UIScale", { Scale = 1, Parent = main })

    local menuOpen, baseScale, menuAnimating = false, 1, false
    -- When true the window and the menu button ignore drags (hold-to-lock).
    local locked = false
    local userScale, dpiScale = 1, 1
    -- Dropdown lists are parented to the ScreenGui rather than the window, so
    -- they stay on screen unless we explicitly hide them when the menu closes.
    local openDropdowns = {}
    local function effScale() return baseScale * userScale * dpiScale end
    local function computeScale()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        return math.clamp(math.min((vp.X - 24) / WIDTH, (vp.Y - 24) / HEIGHT), 0.4, 1)
    end
    local function fitToScreen()
        baseScale = computeScale()
        if menuOpen and not menuAnimating then uiScale.Scale = effScale() end
    end
    local function setMenu(open)
        if menuOpen == open then return end
        menuOpen = open
        menuAnimating = true
        if open then
            baseScale = computeScale()
            main.Visible = true
            main.GroupTransparency = 1
            uiScale.Scale = effScale() * 0.86
            -- Rise into place from a little below, keeping the user's drag position.
            local home = main.Position
            main.Position = UDim2.new(home.X.Scale, home.X.Offset, home.Y.Scale, home.Y.Offset + 56)
            -- Long, gently decelerating tweens so the menu eases in smoothly
            -- instead of snapping; the scale settles last on a soft ease-out.
            Tween(main, 1.0, { GroupTransparency = 0 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
            Tween(main, 1.0, { Position = home }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            Tween(uiScale, 1.0, { Scale = effScale() }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out).Completed:Connect(function()
                menuAnimating = false
            end)
        else
            -- Hide any dropdown lists that are still open; they live on the
            -- ScreenGui, so they would otherwise float over the game.
            for obj in pairs(openDropdowns) do
                if obj.IsOpen and obj:IsOpen() then obj:Close() end
            end
            Tween(main, .42, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(uiScale, .5, { Scale = effScale() * 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Connect(function()
                if not menuOpen then main.Visible = false; main.GroupTransparency = 0 end
                menuAnimating = false
            end)
        end
    end
    Window.SetMenu = setMenu
    fitToScreen()
    uiScale.Scale = effScale()
    local camera = workspace.CurrentCamera
    if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitToScreen) end

    -- Menu scale (slider) and DPI scale (drop list) both resize the whole window
    local function applyScale()
        if menuOpen and not menuAnimating then Tween(uiScale, .25, { Scale = effScale() }, Enum.EasingStyle.Quint) end
    end
    function Window:SetMenuScale(pct) userScale = (tonumber(pct) or 100) / 100; applyScale() end
    function Window:SetDpiScale(pct) dpiScale = (tonumber(pct) or 100) / 100; applyScale() end

    -- Themed toast alerts (compact pills that slide in from the right, then fade out)
    local toastHolder = New("Frame", {
        Name = "Toasts", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.fromOffset(196, 320), BackgroundTransparency = 1, ZIndex = 50, Parent = gui,
    }, {
        New("UIListLayout", {
            Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
        }),
    })
    local toastOrder = 0
    function Window:Notify(text, titleTxt)
        toastOrder += 1
        local wrap = New("Frame", {
            Size = UDim2.fromOffset(196, 38), BackgroundTransparency = 1,
            LayoutOrder = toastOrder, ZIndex = 50, Parent = toastHolder,
        })
        local card = New("CanvasGroup", {
            Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(46, 0),
            BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, GroupTransparency = 1, ZIndex = 50, Parent = wrap,
        }, { Corner(19), Stroke(Theme.Border, 0.85) })
        local badge = New("Frame", {
            Size = UDim2.fromOffset(24, 24), Position = UDim2.fromOffset(7, 7),
            BackgroundColor3 = Theme.Accent, ZIndex = 51, Parent = card,
        }, { Corner(100) })
        Icon(Icons.crown, 12, Theme.Button, {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 52, Parent = badge })
        Label({ Text = titleTxt or "Enabled", Font = Theme.FontBold, TextSize = 14, TextColor3 = Theme.Text,
            Size = UDim2.new(1, -40, 0, 15), Position = UDim2.fromOffset(37, 5), ZIndex = 51, Parent = card })
        Label({ Text = text, Font = Theme.Font, TextSize = 12, TextColor3 = Theme.TextDisabled,
            Size = UDim2.new(1, -40, 0, 13), Position = UDim2.fromOffset(37, 21), ZIndex = 51, Parent = card })
        local pop = New("UIScale", { Scale = 0.7, Parent = card })
        Tween(pop, .4, { Scale = 1 }, Enum.EasingStyle.Back)
        Tween(card, .3, { GroupTransparency = 0 }, Enum.EasingStyle.Quint)
        Tween(card, .4, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Back)
        task.delay(2.6, function()
            if not card.Parent then return end
            Tween(card, .3, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(card, .3, { Position = UDim2.fromOffset(46, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.wait(.34)
            wrap:Destroy()
        end)
    end

    -- Custom crown cursor that follows the mouse / touch (toggled from the MENU settings)
    local crownCursor = New("ImageLabel", {
        Name = "CrownCursor", Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1, Image = Icons.crown, ImageColor3 = Theme.Accent,
        Visible = false, ZIndex = 150, Parent = gui,
    })
    New("UIStroke", { Color = Theme.Accent, Transparency = 0.35, Thickness = 2, Parent = crownCursor })
    local cursorActive = false
    function Window:SetCrownCursor(on)
        cursorActive = on and true or false
        crownCursor.Visible = cursorActive
        crownCursor.ImageColor3 = Theme.Accent
        pcall(function() UserInputService.MouseIconEnabled = not cursorActive end)
    end
    -- input.Position is measured from the topbar, but this ScreenGui ignores the GUI
    -- inset (its origin is the true top-left of the screen), so add the inset back to
    -- line the cursor up exactly with the mouse / touch point.
    local GuiService = game:GetService("GuiService")
    local function placeCrownCursor(p)
        local inset = GuiService:GetGuiInset()
        crownCursor.Position = UDim2.fromOffset(p.X + inset.X, p.Y + inset.Y)
    end
    UserInputService.InputChanged:Connect(function(input)
        if not cursorActive then return end
        local it = input.UserInputType
        if it == Enum.UserInputType.MouseMovement or it == Enum.UserInputType.Touch then
            placeCrownCursor(input.Position)
        end
    end)
    UserInputService.InputBegan:Connect(function(input)
        if not cursorActive then return end
        local it = input.UserInputType
        if it == Enum.UserInputType.Touch or it == Enum.UserInputType.MouseButton1 then
            placeCrownCursor(input.Position)
        end
    end)

    local CORNER = 30
    local function Panel(x, y, w, h, ox, oy, ew, eh, alpha, radius)
        local clip = New("Frame", {
            Size = UDim2.fromOffset(w, h), Position = UDim2.fromOffset(x, y),
            BackgroundTransparency = 1, ClipsDescendants = true, BorderSizePixel = 0, Parent = main,
        })
        local bg = New("Frame", {
            Size = UDim2.fromOffset(w + ew, h + eh), Position = UDim2.fromOffset(ox, oy),
            BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = alpha, BorderSizePixel = 0, Parent = clip,
        }, { Corner(radius or CORNER) })
        return clip, bg
    end

    -- A soft diagonal reflection laid over a panel so it reads as a glossy sheet
    -- of glass rather than a flat slab. Sized to match the panel's rounded shape.
    local function glassSheen(holder, radius, rot)
        local sheen = New("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 0, Parent = holder,
        }, { Corner(radius or CORNER) })
        New("UIGradient", {
            Rotation = rot or 120,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0.0, 0),
                NumberSequenceKeypoint.new(0.35, 0.7),
                NumberSequenceKeypoint.new(0.6, 1),
                NumberSequenceKeypoint.new(1.0, 1),
            }),
            Parent = sheen,
        })
        return sheen
    end

    -- The menu's content sheet wears the SAME material as the rail bubble: a dark
    -- pane with a hairline border rim, a sheen and the chasing glow. Its
    -- transparency is kept low so the sheet behind the menus stays readable
    -- against gameplay instead of letting everything show through.
    local menuBg = New("Frame", {
        Size = UDim2.fromOffset(PANEL_W, PANEL_H), Position = UDim2.fromOffset(PANEL_X, 0),
        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.12, BorderSizePixel = 0, Parent = main,
    }, { Corner(CORNER) })
    local menuStroke = New("UIStroke", {
        Color = Theme.Border, Transparency = 0.85, Thickness = 1.5,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = menuBg,
    })
    glassSheen(menuBg, CORNER, 118)
    -- Edge lightning: a bright band that chases around a rounded border (themed live)
    local themeGlows = {}
    -- Every menu (group box) border joins in, so they can all share one pulse loop.
    local boxPulses = {}
    local function glowSequence(accent)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, accent),
            ColorSequenceKeypoint.new(0.42, accent),
            ColorSequenceKeypoint.new(0.50, accent:Lerp(Color3.new(1, 1, 1), 0.75)),
            ColorSequenceKeypoint.new(0.58, accent),
            ColorSequenceKeypoint.new(1.00, accent),
        })
    end
    local function makeGlow(stroke)
        local g = New("UIGradient", {
            Rotation = 0,
            Color = glowSequence(Theme.Accent),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0.00, 0.7),
                NumberSequenceKeypoint.new(0.42, 0.7),
                NumberSequenceKeypoint.new(0.50, 0.0),
                NumberSequenceKeypoint.new(0.58, 0.7),
                NumberSequenceKeypoint.new(1.00, 0.7),
            }),
            Parent = stroke,
        })
        table.insert(themeGlows, g)
        return g
    end
    makeGlow(menuStroke)

    -- Gradients whose ColorSequence must follow the active theme. `build`
    -- returns the sequence for the current Theme and is re-run on every theme
    -- change (UIGradient colors otherwise stay frozen at their creation value).
    local themeGradients = {}
    local function themedGradient(props, build)
        props = props or {}
        props.Color = build()
        local g = New("UIGradient", props)
        table.insert(themeGradients, { grad = g, build = build })
        return g
    end
    local function accentSolid() return ColorSequence.new(Theme.Accent) end

    -- The tab bar's two materials, exposed as reusable builders so every surface
    -- in the menu can wear the exact same glass:
    --   * glassPanel   -> dresses a CONTAINER like the rail bubble: a dark
    --     translucent sheet with a hairline border rim, a chasing glow and a
    --     diagonal sheen.
    --   * glassControl -> dresses an INTERACTIVE element like a tab button: a
    --     translucent accent sheet under a bright top light with a crisp
    --     hairline accent rim.
    local function glassPanel(holder, radius, rot)
        holder.BackgroundColor3 = Theme.WindowBg
        holder.BackgroundTransparency = 0.40
        local s = Stroke(Theme.Border, 0.85)
        s.Parent = holder
        makeGlow(s)
        glassSheen(holder, radius or 20, rot or 110)
        return s
    end
    local function glassControl(holder, radius)
        radius = radius or 16
        holder.BackgroundColor3 = Theme.Accent
        holder.BackgroundTransparency = 0.86
        -- Bright top light across the upper half.
        New("Frame", {
            Size = UDim2.new(1, 0, 0.55, 0), BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 0, Parent = holder,
        }, { Corner(radius), New("UIGradient", { Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1),
            }) }) })
        -- Hairline accent rim hugging the element.
        New("UIStroke", {
            Color = Theme.Accent, Transparency = 0.85, Thickness = 1.5,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = holder,
        })
    end

    local currentTheme = "Violet"

    -- Swap the whole palette live (rebuilds colours on every existing element)
    local function recolorInstance(inst, map)
        if inst:IsA("GuiObject") then
            local bg = map[colorKey(inst.BackgroundColor3)]; if bg then inst.BackgroundColor3 = bg end
        end
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            local tc = map[colorKey(inst.TextColor3)]; if tc then inst.TextColor3 = tc end
        end
        if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
            local ic = map[colorKey(inst.ImageColor3)]; if ic then inst.ImageColor3 = ic end
        end
        if inst:IsA("TextBox") then
            local pc = map[colorKey(inst.PlaceholderColor3)]; if pc then inst.PlaceholderColor3 = pc end
        end
        if inst:IsA("ScrollingFrame") then
            local sc = map[colorKey(inst.ScrollBarImageColor3)]; if sc then inst.ScrollBarImageColor3 = sc end
        end
        if inst:IsA("UIStroke") then
            local c = map[colorKey(inst.Color)]; if c then inst.Color = c end
        end
    end

    function Window:SetTheme(name)
        local t = Themes[name]
        if not t then return end
        -- Nothing to do if the palette is already active: the expensive part of
        -- this function is recolouring every GUI descendant, so re-selecting the
        -- current theme (e.g. a config restoring it) is skipped entirely.
        if name == currentTheme then return end
        currentTheme = name
        -- Remap EVERY known palette colour (from all themes, crimson included) onto the
        -- target palette, not just the colours in the currently-active Theme. Building
        -- the map from the current Theme alone broke in two cases: re-applying the
        -- already-active theme (e.g. a config that restores the same theme) produced an
        -- identity map, and any colour an earlier switch had to drop because two palette
        -- keys share a value (Text and Border are both white in Crimson) was lost for
        -- good. Either way some element kept its old crimson colour. Sourcing the map
        -- from every theme fixes both. Iterating by key first keeps the winner of a
        -- colour collision deterministic.
        local map = {}
        for _, k in ipairs(THEME_COLOR_KEYS) do
            local newC = t[k]
            if typeof(newC) == "Color3" then
                for _, src in pairs(Themes) do
                    local oldC = src[k]
                    if typeof(oldC) == "Color3" then
                        local kk = colorKey(oldC)
                        if map[kk] == nil then map[kk] = newC end
                    end
                end
            end
        end
        for _, k in ipairs(THEME_COLOR_KEYS) do
            if t[k] then Theme[k] = t[k] end
        end
        for _, g in ipairs(themeGlows) do g.Color = glowSequence(Theme.Accent) end
        for _, e in ipairs(themeGradients) do e.grad.Color = e.build() end
        for _, d in ipairs(gui:GetDescendants()) do recolorInstance(d, map) end
        -- Violet and Cyberpunk ship with the Sci-Fi font.
        if (name == "Violet" or name == "Cyberpunk") and Window.SetFont then Window:SetFont("Sci-Fi") end
    end
    Window.Themes = Themes

    -- The rail is its own sheet of glass, detached from the content sheet.
    local tabBubbleStroke = Stroke(Theme.Border, 0.85)
    local tabBubble = New("Frame", {
        Size = UDim2.fromOffset(RAIL_W, RAIL_H), Position = UDim2.fromOffset(RAIL_X, RAIL_Y),
        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, Parent = main,
    }, { Corner(28), tabBubbleStroke })
    makeGlow(tabBubbleStroke)
    glassSheen(tabBubble, 28, 100)

    -- Faint divider under the header
    New("Frame", { Size = UDim2.fromOffset(CONTENT_W, 1), Position = UDim2.fromOffset(CONTENT_X, 62), BackgroundColor3 = Theme.Border, BackgroundTransparency = 0.92, BorderSizePixel = 0, Parent = main })

    local title = cfg.Title or "URIEL"

    -- Title wordmark (top-left). A soft accent halo glows behind the pill, the
    -- pill itself is a deep accent wash with a highlight that drifts across it,
    -- and the wordmark carries a white -> accent gradient topped by a crown.
    local titleHalo = New("Frame", {
        Size = UDim2.fromOffset(138, 50), Position = UDim2.fromOffset(CONTENT_X - 4, 8),
        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.82, BorderSizePixel = 0, Parent = main,
    }, { Corner(30) })
    local titleStroke = Stroke(Theme.Accent, 0.5)
    local bubble = New("Frame", {
        Size = UDim2.fromOffset(130, 42), Position = UDim2.fromOffset(CONTENT_X, 12),
        BackgroundColor3 = Theme.Button, BorderSizePixel = 0, Parent = main,
    }, { Corner(28), titleStroke })
    -- Deep accent wash so the pill reads as its own lit sheet of glass.
    themedGradient({ Rotation = 90, Parent = bubble }, function()
        local a = Theme.Accent
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, a:Lerp(Color3.new(0, 0, 0), 0.52)),
            ColorSequenceKeypoint.new(1, a:Lerp(Color3.new(0, 0, 0), 0.86)),
        })
    end)
    -- Sheen band that periodically drifts across the pill.
    local sheenClip = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, Parent = bubble,
    }, { Corner(28) })
    local sheenBar = New("Frame", {
        Size = UDim2.fromOffset(26, 96), Position = UDim2.fromOffset(-40, -26), Rotation = 18,
        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.75, BorderSizePixel = 0, Parent = sheenClip,
    }, { Corner(100) })
    task.spawn(function()
        while bubble.Parent do
            sheenBar.Position = UDim2.fromOffset(-40, -26)
            Tween(sheenBar, 0.9, { Position = UDim2.fromOffset(150, -26) }, Enum.EasingStyle.Quad)
            task.wait(3.2)
        end
    end)
    -- Crown with a faint double-image glow behind it.
    Icon(Icons.crown, 28, Theme.Accent, {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), ImageTransparency = 0.78, Parent = bubble })
    local titleCrown = Icon(Icons.crown, 19, Theme.Accent, {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 13, 0.5, 0), Parent = bubble })
    local titleLabel = Label({ Text = title, Font = Theme.FontBold, TextSize = 25, TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -46, 1, 0), Position = UDim2.fromOffset(36, -1), Parent = bubble })
    themedGradient({ Rotation = 0, Parent = titleLabel }, function()
        local a = Theme.Accent
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(0.55, a:Lerp(Color3.new(1, 1, 1), 0.5)),
            ColorSequenceKeypoint.new(1.0, a),
        })
    end)
    New("UIStroke", { Color = Theme.WindowBg, Transparency = 0.3, Thickness = 1.5, Parent = titleLabel })

    -- Accent bar tucked under the title, with a highlight that sweeps along it.
    local titleBar = New("Frame", {
        Size = UDim2.fromOffset(70, 2), Position = UDim2.fromOffset(36, 34),
        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ClipsDescendants = true, Parent = bubble,
    }, { Corner(100) })
    themedGradient({
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }),
        Parent = titleBar,
    }, accentSolid)
    local titleShine = New("Frame", {
        Size = UDim2.fromOffset(16, 2), Position = UDim2.new(0, -16, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.15, BorderSizePixel = 0, Parent = titleBar,
    }, { Corner(100) })
    task.spawn(function()
        while bubble.Parent do
            if menuOpen then
                titleShine.Position = UDim2.new(0, -16, 0, 0)
                Tween(titleShine, 1.1, { Position = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quad)
                task.wait(2.6)
            else
                task.wait(0.4)
            end
        end
    end)

    -- Travels the edge-lightning band around every themed border. It only ticks
    -- while the window is actually drawn (open AND visible) — each tick
    -- re-rasterises the gradient on every stroked border, so idling it whenever
    -- the menu is closed is what keeps it from heating things up in the
    -- background. 20 Hz (was 33 Hz) reads just as smooth: the band's speed is
    -- driven by the accumulated clock, not the tick count, so it moves at the
    -- same rate with fewer raster passes.
    task.spawn(function()
        local clock = 0
        while main.Parent do
            if menuOpen and main.Visible then
                clock += task.wait(0.05)
                local rot = (clock * 120) % 360
                for _, g in ipairs(themeGlows) do g.Rotation = rot end
            else
                task.wait(0.3)
            end
        end
    end)

    -- Shows only the tab the user is currently on, on the same dark glass sheet
    -- as the rail bubble.
    local tabTitleBubble = New("Frame", {
        Size = UDim2.fromOffset(248, 42), Position = UDim2.fromOffset(CONTENT_X + 116, 12),
        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40,
        ClipsDescendants = true, Parent = main,
    }, { Corner(28), Stroke(Theme.Border, 0.85) })
    glassSheen(tabTitleBubble, 28, 110)
    local tabTitle = Label({ Text = "", Font = Theme.FontBold, TextSize = 22, TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, -28, 1, 0), Position = UDim2.fromOffset(16, -1), Parent = tabTitleBubble })
    -- Accent underline tucked under the name.
    New("Frame", {
        Size = UDim2.fromOffset(70, 2), Position = UDim2.fromOffset(16, 34),
        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = tabTitleBubble,
    }, { Corner(100) })
    -- Pop the bubble each time a new tab is picked (see Tab:Select).
    Window.TabTitleScale = New("UIScale", { Scale = 1, Parent = tabTitleBubble })

    -- Search bar for the current tab. Wears the tab-button glass (a translucent
    -- accent sheet under a bright top light with a hairline accent rim).
    local searchFrame = New("Frame", {
        Size = UDim2.fromOffset(270, 42), Position = UDim2.fromOffset(WIDTH - 334, 12),
        Parent = main,
    }, { Corner(28) })
    glassControl(searchFrame, 28)
    New("Frame", { Size = UDim2.fromOffset(13, 13), Position = UDim2.fromOffset(15, 15),
        BackgroundTransparency = 1, Parent = searchFrame }, { Corner(100), Stroke(Theme.TextDisabled, 0.2) })
    New("Frame", { Size = UDim2.fromOffset(9, 2), Position = UDim2.fromOffset(25, 26), Rotation = 45,
        BackgroundColor3 = Theme.TextDisabled, BorderSizePixel = 0, Parent = searchFrame }, { Corner(1) })
    local searchInput = New("TextBox", {
        Size = UDim2.new(1, -54, 1, 0), Position = UDim2.fromOffset(42, 0), BackgroundTransparency = 1,
        Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false,
        Font = Theme.Font, TextSize = 17, TextColor3 = Theme.Text, PlaceholderColor3 = Theme.TextDisabled,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = searchFrame,
    })
    searchFrame.MouseEnter:Connect(function() Tween(searchFrame, .2, { BackgroundTransparency = 0.74 }, Enum.EasingStyle.Quint) end)
    searchFrame.MouseLeave:Connect(function() if not searchInput:IsFocused() then Tween(searchFrame, .2, { BackgroundTransparency = 0.86 }, Enum.EasingStyle.Quint) end end)
    searchInput.Focused:Connect(function() Tween(searchFrame, .2, { BackgroundTransparency = 0.68 }, Enum.EasingStyle.Quint) end)
    searchInput.FocusLost:Connect(function() Tween(searchFrame, .2, { BackgroundTransparency = 0.86 }, Enum.EasingStyle.Quint) end)

    -- Swap the whole font live (driven by the "Font" drop list in the INTERFACE menu)
    function Window:SetFont(name)
        local opt = FontOptions[name]
        if not opt then return end
        local reg, bold = opt.regular, opt.bold or opt.regular
        if reg then Theme.Font = reg end
        if bold then Theme.FontBold = bold end
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then applyFont(d, reg) end
        end
        applyFont(titleLabel, bold)
        applyFont(tabTitle, bold)
        applyFont(searchInput, reg)
    end

    Window.Searchables = {}
    Window.SearchQuery = ""
    Window.Elements = {}
    local function runSearch()
        local q = (Window.SearchQuery or ""):lower()
        local page = Window.CurrentTab and Window.CurrentTab.Current and Window.CurrentTab.Current.Page
        for _, e in ipairs(Window.Searchables) do
            if e.page == page then
                e.obj.Visible = (q == "" or string.find(e.text, q, 1, true) ~= nil)
            end
        end
    end
    Window.Search = runSearch
    searchInput:GetPropertyChangedSignal("Text"):Connect(function()
        Window.SearchQuery = searchInput.Text
        runSearch()
    end)

    local tabLayout = New("UIListLayout", {
        Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
    })
    local tabPad = New("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) })
    local tabList = New("Frame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = tabBubble,
    }, { tabLayout, tabPad })
    local order = 0
    local function nextOrder() order += 1 return order end

    -- Hidden holder for tabs that are off-screen. Re-parenting (instead of just
    -- hiding) keeps them entirely out of the rail layout flow.
    local tabStash = New("Frame", {
        Size = UDim2.fromOffset(0, 0), BackgroundTransparency = 1, Visible = false, Parent = main,
    })

    -- Which set of tabs the rail currently shows (1 = primary, 2 = secondary).
    -- Tabs flagged with group 0 are always visible (e.g. Config).
    local currentGroup = 1
    local arrowBtn, arrowGlyph, arrowBubble, configBtn
    -- "side" = the classic vertical rail; "top" = the rail torn out and laid
    -- horizontally across the header. Flipped by dropping the arrow.
    local railMode = "side"

    -- Distribute every visible rail entry evenly so each gap (edge, between
    -- items, edge) is identical and the run always fits inside the bubble. The
    -- direction follows railMode so the same maths works vertically or
    -- horizontally.
    local railItems = {}
    local function layoutRail()
        local top = (railMode == "top")
        local total, n = 0, 0
        for _, it in ipairs(railItems) do
            if it.obj.Parent == tabList then
                total += top and it.obj.Size.X.Offset or it.obj.Size.Y.Offset
                n += 1
            end
        end
        if n == 0 then
            tabLayout.Padding = UDim.new(0, 0)
            tabPad.PaddingTop = UDim.new(0, 0); tabPad.PaddingBottom = UDim.new(0, 0)
            tabPad.PaddingLeft = UDim.new(0, 0); tabPad.PaddingRight = UDim.new(0, 0)
            return
        end
        local extent = top and tabBubble.Size.X.Offset or RAIL_H
        local gap = math.max(0, (extent - total) / (n + 1))
        tabLayout.Padding = UDim.new(0, gap)
        if top then
            tabPad.PaddingTop = UDim.new(0, 0); tabPad.PaddingBottom = UDim.new(0, 0)
            tabPad.PaddingLeft = UDim.new(0, gap); tabPad.PaddingRight = UDim.new(0, gap)
        else
            tabPad.PaddingLeft = UDim.new(0, 0); tabPad.PaddingRight = UDim.new(0, 0)
            tabPad.PaddingTop = UDim.new(0, gap); tabPad.PaddingBottom = UDim.new(0, gap)
        end
    end

    -- Frame-accurate rail spacing. Previously a fixed 0.03 s polling loop nudged
    -- the gaps while the bubble tweened, which read as stepping. Driving the
    -- layout off the bubble's own Size change makes the buttons glide into place
    -- on every frame the bubble animates, so a side<->top flip is one motion.
    tabBubble:GetPropertyChangedSignal("Size"):Connect(layoutRail)

    -- Show / hide whole groups of tabs, animating the buttons that slide in.
    -- Group 0 tabs (e.g. Config) live in the header now, so they are skipped here.
    local function applyGroups(animate)
        for _, t in ipairs(Window.Tabs) do
            if t.Group ~= 0 then
                local show = (t.Group == currentGroup)
                if show then
                    if t.Button.Parent ~= tabList then
                        t.Button.Parent = tabList
                        if animate then
                            t.Scale.Scale = 0.35
                            Tween(t.Scale, .45, { Scale = 1 }, Enum.EasingStyle.Back)
                            if t.IconLbl then
                                t.IconLbl.ImageTransparency = 1
                                Tween(t.IconLbl, .35, { ImageTransparency = 0 }, Enum.EasingStyle.Quint)
                            end
                        end
                    end
                elseif t.Button.Parent == tabList then
                    t.Button.Parent = tabStash
                    t.Scale.Scale = 1
                end
            end
        end
        layoutRail()
        -- If the tab the user was viewing just slid away, fall back to the first
        -- tab of the group that is now on screen.
        local cur = Window.CurrentTab
        if cur and cur.Group ~= 0 and cur.Group ~= currentGroup then
            for _, t in ipairs(Window.Tabs) do
                if t.Group == currentGroup then t:Select() break end
            end
        end
    end

    -- "Hacker" theme only: scramble the text (and tab icons) every 5 seconds
    local function binaryLike(s)
        local out = {}
        for i = 1, #s do
            local ch = string.sub(s, i, i)
            out[i] = (ch == " ") and " " or tostring(math.random(0, 1))
        end
        return table.concat(out)
    end
    task.spawn(function()
        while gui.Parent do
            task.wait(5)
            if currentTheme == "Hacker" then
                local targets = {}
                for _, d in ipairs(gui:GetDescendants()) do
                    if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                        table.insert(targets, { obj = d, pos = d.Position, trans = d.TextTransparency, text = d.Text, isBox = d:IsA("TextBox") })
                    end
                end
                local icons = {}
                for _, t in ipairs(Window.Tabs) do
                    if t.IconLbl then
                        table.insert(icons, { obj = t.IconLbl, pos = t.IconLbl.Position, trans = t.IconLbl.ImageTransparency, color = t.IconLbl.ImageColor3 })
                    end
                end
                for i = 1, 6 do
                    for _, e in ipairs(targets) do
                        e.obj.Position = e.pos + UDim2.fromOffset(math.random(-2, 2), math.random(-1, 1))
                        e.obj.TextTransparency = (i % 2 == 0) and 0.45 or 0
                        if not e.isBox then
                            e.obj.Text = binaryLike(e.text)
                        end
                    end
                    for _, e in ipairs(icons) do
                        e.obj.Position = e.pos + UDim2.fromOffset(math.random(-3, 3), math.random(-3, 3))
                        e.obj.ImageTransparency = (i % 2 == 0) and 0.5 or 0
                        e.obj.ImageColor3 = (i % 2 == 0) and Color3.new(1, 1, 1) or e.color
                    end
                    task.wait(0.03)
                end
                for _, e in ipairs(targets) do
                    e.obj.Position = e.pos
                    e.obj.TextTransparency = e.trans
                    if not e.isBox then
                        e.obj.Text = e.text
                    end
                end
                for _, e in ipairs(icons) do
                    e.obj.Position = e.pos
                    e.obj.ImageTransparency = e.trans
                    e.obj.ImageColor3 = e.color
                end
            elseif currentTheme == "Cyberpunk" then
                -- Pixelated pulse: the text jumps in chunky, whole-pixel steps
                local targets = {}
                for _, d in ipairs(gui:GetDescendants()) do
                    if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
                        table.insert(targets, { obj = d, pos = d.Position, size = d.TextSize })
                    end
                end
                local steps = { 2, 4, 3, 1, 4, 2, 0 }
                for _, off in ipairs(steps) do
                    for _, e in ipairs(targets) do
                        if e.obj.Parent then
                            e.obj.TextSize = e.size + off
                            e.obj.Position = e.pos + UDim2.fromOffset(math.random(-2, 2) * 2, math.random(-1, 1) * 2)
                        end
                    end
                    task.wait(0.05)
                end
                for _, e in ipairs(targets) do
                    if e.obj.Parent then
                        e.obj.TextSize = e.size
                        e.obj.Position = e.pos
                    end
                end
            end
        end
    end)

    local subHolder = New("Frame", { Size = UDim2.fromOffset(CONTENT_W, 26), Position = UDim2.fromOffset(CONTENT_X, 74), BackgroundTransparency = 1, Parent = main })

    local pageHolder = New("Frame", {
        Size = UDim2.fromOffset(CONTENT_W, 377), Position = UDim2.fromOffset(CONTENT_X, 108),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = main,
    })
    -- Plain frame, not a CanvasGroup: a CanvasGroup here would be a second
    -- offscreen buffer nested inside the window's own CanvasGroup, so every
    -- frame of an open menu paid for two full compositing passes. The pages
    -- simply swap in place -- no rise-in when a tab / section is tapped.
    local fade = New("Frame", {
        Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1, Parent = pageHolder,
    })

    -- ==== Switchable tab rail ============================================
    -- Tapping the profile picture in a group header flips the rail between the
    -- classic vertical bar on the left and a horizontal bar laid across the top
    -- (the search box shortens, the page area slides left into the old rail
    -- space and the title grows). Tap it again to put the rail back on the side.
    local dragArea = New("Frame", { Name = "DragArea", Size = UDim2.fromOffset(WIDTH - 408, 56), BackgroundTransparency = 1, Parent = main })

    -- Target geometry for each rail orientation.
    local TOPMODE = {
        rail     = { Size = UDim2.fromOffset(262, 42), Position = UDim2.fromOffset(322, 12) },
        arrow    = { Size = UDim2.fromOffset(30, 42),  Position = UDim2.fromOffset(284, 12) },
        config   = { Size = UDim2.fromOffset(42, 42),  Position = UDim2.fromOffset(600, 12) },
        title    = { Size = UDim2.fromOffset(150, 50), Position = UDim2.fromOffset(8, 8) }, titleText = 30,
        tabTitle = { Size = UDim2.fromOffset(110, 42), Position = UDim2.fromOffset(164, 12) }, tabTitleText = 15,
        search   = { Size = UDim2.fromOffset(146, 42), Position = UDim2.fromOffset(650, 12) },
        sub      = { Size = UDim2.fromOffset(WIDTH - 12, 26),  Position = UDim2.fromOffset(6, 74) },
        page     = { Size = UDim2.fromOffset(WIDTH - 12, 377), Position = UDim2.fromOffset(6, 108) },
        panel    = { Size = UDim2.fromOffset(WIDTH - 12, HEIGHT), Position = UDim2.fromOffset(6, 0) },
        colW     = math.floor((WIDTH - 12 - 8) / 2),
        dragW    = 274,
    }
    local SIDEMODE = {
        rail     = { Size = UDim2.fromOffset(RAIL_W, RAIL_H), Position = UDim2.fromOffset(RAIL_X, RAIL_Y) },
        arrow    = { Size = UDim2.fromOffset(RAIL_W, 34), Position = UDim2.fromOffset(RAIL_X, RAIL_Y + RAIL_H + 8) },
        config   = { Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(WIDTH - 334 - 50, 12) },
        title    = { Size = UDim2.fromOffset(130, 42), Position = UDim2.fromOffset(CONTENT_X, 12) }, titleText = 25,
        tabTitle = { Size = UDim2.fromOffset(248, 42), Position = UDim2.fromOffset(CONTENT_X + 116, 12) }, tabTitleText = 22,
        search   = { Size = UDim2.fromOffset(270, 42), Position = UDim2.fromOffset(WIDTH - 334, 12) },
        sub      = { Size = UDim2.fromOffset(CONTENT_W, 26),  Position = UDim2.fromOffset(CONTENT_X, 74) },
        page     = { Size = UDim2.fromOffset(CONTENT_W, 377), Position = UDim2.fromOffset(CONTENT_X, 108) },
        panel    = { Size = UDim2.fromOffset(PANEL_W, PANEL_H), Position = UDim2.fromOffset(PANEL_X, 0) },
        colW     = COL_W,
        dragW    = WIDTH - 408,
    }

    -- The two page columns are fixed-width, so widening the page area on its own
    -- would just leave a gap on the right. Resize the columns (and their group
    -- holders) so the panels actually fill the reclaimed rail space. Subtabs with
    -- a full-width header keep their pushed-down offset and widen that header too.
    local function reflowColumns(colW)
        for _, t in ipairs(Window.Tabs) do
            for _, s in ipairs(t.Subtabs) do
                if s.Left and s.Right then
                    local y = s._colY or 0
                    local h = math.max(0, 377 - y)
                    s.Left.Size  = UDim2.fromOffset(colW, h)
                    s.Right.Size = UDim2.fromOffset(colW, h)
                    s.Left.Position  = UDim2.fromOffset(0, y)
                    s.Right.Position = UDim2.fromOffset(colW + 8, y)
                    for _, col in ipairs({ s.Left, s.Right }) do
                        for _, child in ipairs(col:GetChildren()) do
                            if child:IsA("Frame") then child.Size = UDim2.fromOffset(colW, 0) end
                        end
                    end
                    if s._headers then
                        for _, hd in ipairs(s._headers) do
                            hd.holder.Size = UDim2.fromOffset(colW * 2 + 8, hd.holder.Size.Y.Offset)
                            hd.sizeLife(colW)
                        end
                    end
                end
            end
        end
    end

    local function setRailLayout(mode)
        local o = (mode == "top") and TOPMODE or SIDEMODE
        railMode = mode
        tabLayout.FillDirection = (mode == "top") and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        -- One shared timing for the whole flip so every surface departs and
        -- arrives together; InOut (rather than Out) lets it ease in as well as
        -- settle, which reads as a single smooth motion instead of a snap.
        local FLIP, ESTYLE, EDIR = .55, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut
        Tween(menuBg, FLIP, { Size = o.panel.Size, Position = o.panel.Position }, ESTYLE, EDIR)
        Tween(tabBubble, FLIP, { Size = o.rail.Size, Position = o.rail.Position }, ESTYLE, EDIR)
        if configBtn then Tween(configBtn, FLIP, { Size = o.config.Size, Position = o.config.Position }, ESTYLE, EDIR) end
        if arrowBubble then Tween(arrowBubble, FLIP, { Size = o.arrow.Size, Position = o.arrow.Position }, ESTYLE, EDIR) end
        Tween(bubble, FLIP, { Size = o.title.Size, Position = o.title.Position }, ESTYLE, EDIR)
        Tween(titleHalo, FLIP, {
            Size = UDim2.fromOffset(o.title.Size.X.Offset + 8, o.title.Size.Y.Offset + 8),
            Position = UDim2.fromOffset(o.title.Position.X.Offset - 4, o.title.Position.Y.Offset - 4),
        }, ESTYLE, EDIR)
        Tween(titleLabel, FLIP, { TextSize = o.titleText }, ESTYLE, EDIR)
        Tween(tabTitleBubble, FLIP, { Size = o.tabTitle.Size, Position = o.tabTitle.Position }, ESTYLE, EDIR)
        Tween(tabTitle, FLIP, { TextSize = o.tabTitleText }, ESTYLE, EDIR)
        Tween(searchFrame, FLIP, { Size = o.search.Size, Position = o.search.Position }, ESTYLE, EDIR)
        Tween(subHolder, FLIP, { Size = o.sub.Size, Position = o.sub.Position }, ESTYLE, EDIR)
        Tween(pageHolder, FLIP, { Size = o.page.Size, Position = o.page.Position }, ESTYLE, EDIR)
        dragArea.Size = UDim2.fromOffset(o.dragW, 56)
        reflowColumns(o.colW)
        -- Reflect the new mode straight away; the Size hook above keeps the rail
        -- spacing in step with the bubble every frame from here on.
        layoutRail()
    end

    -- Tapping the profile picture in a group header flips the rail between the
    -- vertical side bar and the horizontal bar across the top of the menu.
    local function toggleRailLayout()
        setRailLayout((railMode == "top") and "side" or "top")
    end

    do
        local dragging, dragStart, startPos
        local function begin(input)
            if locked then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging, dragStart, startPos = true, input.Position, main.Position
                input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
            end
        end
        dragArea.InputBegan:Connect(begin)

        -- Move handle sitting just to the right of the search bar, tucked into the
        -- top-right corner (drag here to move the script).
        local moveHandle = New("TextButton", {
            Name = "MoveHandle", Size = UDim2.fromOffset(42, 42), Position = UDim2.fromOffset(WIDTH - 58, 12),
            AutoButtonColor = false, Text = "", Parent = main,
        }, { Corner(14) })
        glassControl(moveHandle, 14)
        local moveGlyph = New("Frame", { Size = UDim2.fromOffset(26, 26), AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = moveHandle })
        for _, d in ipairs({ { 0, -9, 0 }, { 9, 0, 90 }, { 0, 9, 180 }, { -9, 0, 270 } }) do
            Label({ Text = "▲", TextSize = 11, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center, Size = UDim2.fromOffset(12, 12),
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(d[1], d[2]),
                Rotation = d[3], Parent = moveGlyph })
        end
        moveHandle.InputBegan:Connect(begin)
        moveHandle.MouseEnter:Connect(function() Tween(moveHandle, .2, { BackgroundTransparency = 0.72 }, Enum.EasingStyle.Quint) end)
        moveHandle.MouseLeave:Connect(function() Tween(moveHandle, .2, { BackgroundTransparency = 0.86 }, Enum.EasingStyle.Quint) end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)
    end

    UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.KeyCode == Library.ToggleKey then
            setMenu(not menuOpen)
        end
    end)

    -- Default resting spot for the floating menu button: just to the LEFT of the
    -- tab rail, roughly level with the first (Main) tab, so on first load it hugs
    -- the left edge of the tab list. It is only the starting position -- the
    -- button stays draggable afterwards. Computed inline so it adds no locals.
    --
    -- A compact glass squircle whose glyph is a crown while the menu is closed
    -- and an X while it is open.
    local toggleBtn = New("TextButton", {
        Name = "MenuToggle",
        Size = UDim2.fromOffset(46, 46),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = (function()
            local cam = workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
            local s = math.clamp(math.min((vp.X - 24) / WIDTH, (vp.Y - 24) / HEIGHT), 0.4, 1)
            local rl = (vp.X - WIDTH * s) / 2 + RAIL_X * s
            local rt = (vp.Y - HEIGHT * s) / 2 + RAIL_Y * s
            return UDim2.fromOffset(math.max(30, rl - 33), math.max(30, rt + 34))
        end)(),
        BackgroundColor3 = Theme.Button,
        BackgroundTransparency = 0.15,
        AutoButtonColor = false,
        Text = "",
        Parent = gui,
    }, { Corner(15), Stroke(Theme.Accent, 0.45) })
    -- Deep accent glass wash so the button reads as its own lit sheet.
    themedGradient({ Rotation = 90, Parent = toggleBtn }, function()
        local a = Theme.Accent
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0, a:Lerp(Color3.new(0, 0, 0), 0.30)),
            ColorSequenceKeypoint.new(1, a:Lerp(Color3.new(0, 0, 0), 0.80)),
        })
    end)
    New("Frame", {
        Size = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 0, Parent = toggleBtn,
    }, { Corner(15), New("UIGradient", { Rotation = 90,
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1) }) }) })

    -- Menu glyph: a crown while the menu is closed, crossing into an X while it
    -- is open. The two X bars start hidden (and centred) and rotate into place as
    -- the crown fades out, so the two states cross-fade cleanly.
    local glyphTop = New("Frame", {
        Size = UDim2.fromOffset(18, 3), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Theme.Text,
        BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 3, Parent = toggleBtn,
    }, { Corner(100) })
    local glyphBot = glyphTop:Clone()
    glyphBot.Parent = toggleBtn
    local crownGlyph = Icon(Icons.crown, 21, Theme.Text, {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        ZIndex = 3, Parent = toggleBtn })
    local glyphState
    local function setGlyph(open)
        if glyphState == open then return end
        glyphState = open
        local e = Enum.EasingStyle.Quint
        Tween(glyphTop, .3, { Rotation = open and 45 or 0, BackgroundTransparency = open and 0 or 1 }, e)
        Tween(glyphBot, .3, { Rotation = open and -45 or 0, BackgroundTransparency = open and 0 or 1 }, e)
        Tween(crownGlyph, .3, { ImageTransparency = open and 1 or 0, Rotation = open and -35 or 0 }, e)
    end
    task.spawn(function()
        while toggleBtn.Parent do setGlyph(menuOpen); task.wait(0.07) end
    end)

    toggleBtn.MouseEnter:Connect(function() Tween(toggleBtn, .18, { BackgroundTransparency = 0.02 }, Enum.EasingStyle.Quint) end)
    toggleBtn.MouseLeave:Connect(function() Tween(toggleBtn, .18, { BackgroundTransparency = 0.15 }, Enum.EasingStyle.Quint) end)

    -- ==== Hold-to-lock ====================================================
    -- Holding the menu button for HOLD_TIME seconds locks the window and the
    -- button in place (both stop responding to drags) and a padlock draws over
    -- the button. Nothing is shown for the first LOCK_SHOW_DELAY seconds; only
    -- then does the padlock start drawing, so the animation leads straight into
    -- the lock. Hold it again for the same time to unlock. A quick tap still
    -- opens/closes the menu as before.
    local HOLD_TIME = 2
    local LOCK_SHOW_DELAY = 1
    local CHARGE_TIME = HOLD_TIME - LOCK_SHOW_DELAY

    local lockOverlay = New("CanvasGroup", {
        Name = "LockOverlay", Size = UDim2.fromScale(1, 1), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1,
        GroupTransparency = 1, Visible = false, ZIndex = 10, Parent = toggleBtn,
    })
    local lockScale = New("UIScale", { Scale = 1, Parent = lockOverlay })
    -- The shackle sits high; its lower half hides behind the body so only the
    -- arch shows.
    local lockShackle = New("Frame", {
        Name = "Shackle", Size = UDim2.fromOffset(19, 23), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, -7), BackgroundTransparency = 1, ZIndex = 11, Parent = lockOverlay,
    }, { Corner(100), New("UIStroke", { Color = Theme.Accent, Thickness = 3, Transparency = 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
    local lockBody = New("Frame", {
        Name = "Body", Size = UDim2.fromOffset(26, 20), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.66), BackgroundColor3 = Theme.Accent, ZIndex = 12, Parent = lockOverlay,
    }, { Corner(6), New("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Thickness = 1, Transparency = 0.45, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) })
    New("Frame", {
        Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.68), BackgroundColor3 = Color3.fromRGB(15, 5, 8),
        ZIndex = 13, Parent = lockBody,
    }, { Corner(100) })

    local charging = false

    local function setLocked(on)
        locked, charging = on, false
        if on then
            lockOverlay.Visible = true
            lockOverlay.GroupTransparency = 1
            lockScale.Scale = 1.4
            lockShackle.Position = UDim2.new(0.5, 0, 0.5, -9)          -- shackle open
            Tween(lockOverlay, .16, { GroupTransparency = 0 }, Enum.EasingStyle.Quad)
            Tween(lockScale, .5, { Scale = 1 }, Enum.EasingStyle.Back)
            Tween(lockShackle, .3, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Back) -- snaps shut
            lockBody.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            Tween(lockBody, .4, { BackgroundColor3 = Theme.Accent })
        else
            Tween(lockOverlay, .25, { GroupTransparency = 1 }, Enum.EasingStyle.Quad).Completed:Connect(function()
                if not locked and not charging then lockOverlay.Visible = false end
            end)
        end
    end

    -- Build-up shown while the button is held, so the lock visibly "charges".
    local function startCharge()
        if charging then return end
        charging = true
        lockOverlay.Visible = true
        if locked then
            -- Held while locked: wind the shackle back open to signal unlock.
            Tween(lockShackle, CHARGE_TIME, { Position = UDim2.new(0.5, 0, 0.5, -9) }, Enum.EasingStyle.Quad)
            return
        end
        lockOverlay.GroupTransparency = 1
        lockScale.Scale = 0.45
        lockShackle.Position = UDim2.new(0.5, 0, 0.5, -9)
        Tween(lockOverlay, CHARGE_TIME, { GroupTransparency = 0.35 }, Enum.EasingStyle.Quad)
        Tween(lockScale, CHARGE_TIME, { Scale = 0.9 }, Enum.EasingStyle.Quad)
    end
    local function cancelCharge()
        if not charging then return end
        charging = false
        if locked then
            -- Released early while locked: snap the lock shut again.
            Tween(lockShackle, .2, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Quad)
            return
        end
        Tween(lockOverlay, .18, { GroupTransparency = 1 }, Enum.EasingStyle.Quad).Completed:Connect(function()
            if not charging and not locked then lockOverlay.Visible = false end
        end)
    end

    do
        local dragging, moved, dragStart, startPos = false, false, nil, nil
        local pressId, holdFired = 0, false

        toggleBtn.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            dragging, moved, dragStart, startPos = true, false, input.Position, toggleBtn.Position
            holdFired = false
            pressId += 1
            local id = pressId
            -- Nothing draws for the first second; the padlock animation only starts
            -- once the hold has lasted LOCK_SHOW_DELAY, then runs until the lock.
            task.delay(LOCK_SHOW_DELAY, function()
                if dragging and pressId == id and not moved then startCharge() end
            end)
            task.delay(HOLD_TIME, function()
                if dragging and pressId == id and not moved then
                    holdFired = true
                    setLocked(not locked)
                end
            end)
        end)

        UserInputService.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
            local d = input.Position - dragStart
            if not moved and d.Magnitude > 4 and not locked then
                moved = true          -- a real drag cancels the lock charge
                cancelCharge()
            end
            if moved and not locked then
                toggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end)

        -- Release is detected from a SINGLE InputEnded connection (the same way
        -- every slider / colour picker in this library does it). The old code
        -- connected input.Changed on every press instead; because the
        -- InputObject is one shared instance those handlers piled up, so a single
        -- tap fired setMenu several times back-to-back and the menu opened then
        -- instantly closed again (or vice versa) — i.e. tapping did nothing.
        UserInputService.InputEnded:Connect(function(input)
            if not dragging then return end
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
            dragging = false
            pressId += 1
            if holdFired then holdFired = false; return end   -- hold already toggled the lock
            cancelCharge()
            if not moved then setMenu(not menuOpen) end
        end)
    end

    -- Category headings are no longer drawn as gaps on the rail (the tab groups
    -- plus the even spacing take care of separation). Kept for API compatibility.
    function Window:AddCategory(name)
    end

    function Window:AddTab(name, icon, group)
        local Tab = { Subtabs = {}, Current = nil, Group = group or 1 }

        -- The double-arrow that swaps the tab groups now lives in its own glass
        -- bubble floating just above the rail, instead of being mixed in with the
        -- tab buttons. Built once, on first sight.
        if Tab.Group == 0 and not arrowBubble then
            local arrowStroke = Stroke(Theme.Border, 0.85)
            arrowBubble = New("Frame", {
                Size = SIDEMODE.arrow.Size, Position = SIDEMODE.arrow.Position,
                BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, Parent = main,
            }, { Corner(20), arrowStroke })
            makeGlow(arrowStroke)
            glassSheen(arrowBubble, 20, 100)
            arrowBtn = New("TextButton", {
                Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6),
                AutoButtonColor = false, Text = "", Parent = arrowBubble,
            }, { Corner(14) })
            glassControl(arrowBtn, 14)
            arrowGlyph = Label({
                Text = "◀▶", TextSize = 17, Font = Theme.FontBold, TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
                Size = UDim2.fromOffset(38, 22), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Parent = arrowBtn,
            })
            arrowBtn.MouseEnter:Connect(function() Tween(arrowBtn, .2, { BackgroundTransparency = 0.72 }, Enum.EasingStyle.Quint) end)
            arrowBtn.MouseLeave:Connect(function() Tween(arrowBtn, .2, { BackgroundTransparency = 0.86 }, Enum.EasingStyle.Quint) end)
            -- A click swaps the visible tab group (1 <-> 2).
            arrowBtn.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                Tween(arrowBtn, .2, { BackgroundTransparency = 0.72 }, Enum.EasingStyle.Quint)
            end)
            arrowBtn.InputEnded:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                currentGroup = (currentGroup == 1) and 2 or 1
                if arrowGlyph then
                    Tween(arrowGlyph, .45, { Rotation = (currentGroup == 2) and 180 or 0 }, Enum.EasingStyle.Back)
                end
                applyGroups(true)
                Tween(arrowBtn, .2, { BackgroundTransparency = 0.86 }, Enum.EasingStyle.Quint)
            end)
        end

        -- The tab symbol is a rectangular pane of liquid glass: a highly
        -- translucent accent sheet under a bright top light, with a crisp
        -- hairline rim. Group-0 tabs (Config) render this same glass as a header
        -- button that sits just to the left of the search box.
        local isHeader = (Tab.Group == 0)
        local btn
        if isHeader then
            btn = New("TextButton", {
                Size = SIDEMODE.config.Size, Position = SIDEMODE.config.Position,
                BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.86,
                AutoButtonColor = false, Text = "", Parent = main,
            }, { Corner(16) })
            configBtn = btn
        else
            btn = New("TextButton", {
                Size = UDim2.fromOffset(54, 54), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.86,
                AutoButtonColor = false, Text = "", LayoutOrder = nextOrder(), Parent = tabList,
            }, { Corner(16) })
            table.insert(railItems, { obj = btn, h = 54 })
            layoutRail()
        end
        -- Active glass fill that swells in once the tab is selected.
        local btnFill = New("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1,
            BorderSizePixel = 0, ZIndex = 0, Parent = btn,
        }, { Corner(16) })
        themedGradient({ Rotation = 90, Parent = btnFill }, function()
            return ColorSequence.new({
                ColorSequenceKeypoint.new(0, Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.22)),
                ColorSequenceKeypoint.new(1, Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.55)),
            })
        end)
        -- Top light: a soft white sheen across the upper half of the disc.
        New("Frame", {
            Size = UDim2.new(1, 0, 0.55, 0), BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 0, Parent = btn,
        }, { Corner(16), New("UIGradient", { Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1),
            }) }) })
        -- Hairline rim that hugs the disc.
        local ring = New("UIStroke", {
            Color = Theme.Accent, Transparency = 0.85, Thickness = 1.5,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = btn,
        })
        local btnScale = New("UIScale", { Scale = 1, Parent = btn })
        local iconLbl = Icon(icon or "", 26, Theme.Accent, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2, Parent = btn })
        -- Single tactile pulse when a tab is picked: it scales up once and settles
        -- slightly larger than the rest, so the active tab reads at a glance.
        local function tabPunch()
            Tween(btnScale, 0.13, { Scale = 1.13 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            task.delay(0.13, function()
                if btn.Parent then Tween(btnScale, 0.24, { Scale = 1.06 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) end
            end)
        end
        btn.MouseEnter:Connect(function()
            if Window.CurrentTab ~= Tab then
                Tween(btnScale, .25, { Scale = 1.04 }, Enum.EasingStyle.Back)
                Tween(btn, .2, { BackgroundTransparency = 0.74 }, Enum.EasingStyle.Quint)
            end
        end)
        btn.MouseLeave:Connect(function()
            if Window.CurrentTab ~= Tab then
                Tween(btnScale, .25, { Scale = 1 }, Enum.EasingStyle.Quint)
                Tween(btn, .25, { BackgroundTransparency = 0.86 }, Enum.EasingStyle.Quint)
            end
        end)

        -- Section bar (the row of sub-tab buttons). The bar itself stays a plain
        -- dark strip; each section button wears the same liquid-glass look as the
        -- tab rail buttons -- a translucent accent tint under a bright top light
        -- with a crisp hairline rim -- and the active one's accent fill swells in.
        local subBarStroke = Stroke(Theme.Border, 0.85)
        local subBar = New("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40,
            Visible = false, ClipsDescendants = true, Parent = subHolder,
        }, { Corner(13), subBarStroke })
        -- Lays the section buttons out, in-set a little from the bar's edge so
        -- their rounded corners read like the rail's buttons.
        local subRow = New("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2, Parent = subBar,
        }, {
            New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }),
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3),
                PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3),
            }),
        })

        Tab.Button, Tab.SubBar, Tab.IconLbl, Tab.Scale, Tab.Name, Tab.Ring, Tab.Fill = btn, subBar, iconLbl, btnScale, name, ring, btnFill

        local function layoutSubs()
            local n = #Tab.Subtabs
            subBar.Visible = n > 0 and Window.CurrentTab == Tab
            for _, s in ipairs(Tab.Subtabs) do s.Button.Size = UDim2.new(1 / math.max(n, 1), 0, 1, 0) end
        end

        function Tab:Select()
            if Window.CurrentTab == Tab then return end
            for _, t in ipairs(Window.Tabs) do
                Tween(t.Button, .35, { BackgroundTransparency = 0.86 }, Enum.EasingStyle.Quint)
                if t.Fill then Tween(t.Fill, .3, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quint) end
                if t.IconLbl then Tween(t.IconLbl, .3, { ImageColor3 = Theme.Accent }, Enum.EasingStyle.Quint) end
                if t.Scale then Tween(t.Scale, .3, { Scale = 1 }, Enum.EasingStyle.Quint) end
                if t.Ring then Tween(t.Ring, .3, { Transparency = 0.85, Thickness = 1.5 }, Enum.EasingStyle.Quint) end
                t.SubBar.Visible = false
                for _, s in ipairs(t.Subtabs) do s.Page.Visible = false end
            end
            Window.CurrentTab = Tab
            btn.BackgroundTransparency = 0.55
            Tween(btnFill, .3, { BackgroundTransparency = 0.18 }, Enum.EasingStyle.Quint)
            Tween(iconLbl, .3, { ImageColor3 = Theme.Text }, Enum.EasingStyle.Quint)
            tabPunch()
            tabTitle.TextTransparency = 1
            tabTitle.Text = Tab.Name
            Tween(tabTitle, .35, { TextTransparency = 0 }, Enum.EasingStyle.Quint)
            -- Pop the title bubble as the new name fades in.
            Window.TabTitleScale.Scale = 0.9
            Tween(Window.TabTitleScale, .4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            layoutSubs()
            if Tab.Current then Tab.Current.Page.Visible = true elseif Tab.Subtabs[1] then Tab.Subtabs[1]:Select() end
            runSearch()
        end
        btn.MouseButton1Click:Connect(function() Tab:Select() end)

        function Tab:AddSubtab(sname)
            local Sub = {}
            -- Same liquid-glass language as the tab rail buttons: a translucent
            -- accent sheet under a bright top light with a crisp hairline rim.
            -- The label is a separate child so the active fill never hides it.
            local sb = New("TextButton", {
                BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.86, AutoButtonColor = false,
                Text = "", LayoutOrder = #Tab.Subtabs + 1, Parent = subRow,
            }, { Corner(16) })
            -- Accent glass fill that swells in once this section is selected.
            local sbFill = New("Frame", {
                Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1,
                BorderSizePixel = 0, ZIndex = 0, Parent = sb,
            }, { Corner(16) })
            themedGradient({ Rotation = 90, Parent = sbFill }, function()
                return ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.22)),
                    ColorSequenceKeypoint.new(1, Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.55)),
                })
            end)
            -- Top light: a soft white sheen across the upper half.
            New("Frame", {
                Size = UDim2.new(1, 0, 0.55, 0), BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 0, Parent = sb,
            }, { Corner(16), New("UIGradient", { Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1),
                }) }) })
            -- Hairline rim that hugs the button.
            New("UIStroke", {
                Color = Theme.Accent, Transparency = 0.85, Thickness = 1.5,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = sb,
            })
            local sbTxt = New("TextLabel", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = string.upper(sname),
                Font = Theme.FontBold, TextSize = 16, TextColor3 = Theme.TextDisabled,
                TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2, Parent = sb,
            })

            local page = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = fade })
            local function column(x)
                return New("ScrollingFrame", {
                    Size = UDim2.fromOffset(COL_W, 377), Position = UDim2.fromOffset(x, 0),
                    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
                    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = page,
                }, { New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
            end
            Sub.Left, Sub.Right = column(0), column(COL_W + 8)
            Sub.Button, Sub.Page, Sub.Fill, Sub.Label = sb, page, sbFill, sbTxt
            -- Vertical space consumed by full-width headers, so the two columns
            -- below them can be pushed down / shortened accordingly.
            local fullH = 0

            function Sub:Select()
                for _, s in ipairs(Tab.Subtabs) do
                    s.Page.Visible = false
                    Tween(s.Button, .35, { BackgroundTransparency = 0.86 }, Enum.EasingStyle.Quint)
                    if s.Fill then Tween(s.Fill, .3, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quint) end
                    if s.Label then s.Label.TextColor3 = Theme.TextDisabled end
                end
                Tab.Current = Sub
                page.Visible = true
                sb.BackgroundTransparency = 0.55
                Tween(sbFill, .3, { BackgroundTransparency = 0.18 }, Enum.EasingStyle.Quint)
                sbTxt.TextColor3 = Theme.Text
                runSearch()
            end
            sb.MouseButton1Click:Connect(function() Sub:Select() end)

            -- Shared ECG "lifeline" painter. Fills `screen` (a Frame of known pixel
            -- size w x h) with a faint monitor grid and a glowing pulse trace, then
            -- runs a bright scanner + riding dot along it so it reads as a live
            -- heartbeat. Purely cosmetic and reused by both the Settings header and
            -- G:AddLifeline.
            local function buildLifeline(screen, w, h, opts)
                opts = opts or {}

                -- Faint monitor grid: verticals and horizontals, brightest at the
                -- middle row so the trace has a baseline to sit on.
                for gi = 1, 4 do
                    New("Frame", {
                        BackgroundColor3 = Theme.Text, BackgroundTransparency = 0.95, BorderSizePixel = 0,
                        Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(gi / 5, 0, 0, 0), Parent = screen,
                    })
                end
                for gi = 1, 5 do
                    New("Frame", {
                        BackgroundColor3 = Theme.Text, BackgroundTransparency = 0.93, BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, gi / 6, 0), Parent = screen,
                    })
                end

                -- ECG waveform keypoints (phase 0..1 -> amplitude -1..1).
                local keys = {
                    { 0.00, 0.00 }, { 0.11, 0.00 }, { 0.15, 0.12 }, { 0.19, 0.00 },
                    { 0.22, -0.12 }, { 0.26, 1.00 }, { 0.30, -0.40 }, { 0.35, 0.00 },
                    { 0.45, 0.00 }, { 0.50, 0.26 }, { 0.56, 0.00 }, { 1.00, 0.00 },
                }
                local function sample(p)
                    p = p - math.floor(p)
                    for i = 1, #keys - 1 do
                        local a, b = keys[i], keys[i + 1]
                        if p >= a[1] and p <= b[1] then
                            local span = b[1] - a[1]
                            local t = (span > 0) and (p - a[1]) / span or 0
                            return a[2] + (b[2] - a[2]) * t
                        end
                    end
                    return 0
                end

                local PX = opts.Padding or 10
                local usable = math.max(w - PX * 2, 1)
                local midY = h / 2
                local amp = math.max(midY - (opts.Margin or 12), 2)
                local BEATS, N = opts.Beats or 1.7, opts.Segments or 72
                local function traceAt(t)
                    return PX + t * usable, midY - sample(t * BEATS) * amp
                end

                -- Lay the trace out as a chain of tiny rotated bars drawn twice:
                -- a wide faint glow underneath a crisp bright core, so the line
                -- reads as a glowing heartbeat rather than a flat stripe.
                for i = 1, N do
                    local x0, y0 = traceAt((i - 1) / N)
                    local x1, y1 = traceAt(i / N)
                    local dx, dy = x1 - x0, y1 - y0
                    local len = math.sqrt(dx * dx + dy * dy) + 1
                    local ang = math.deg(math.atan2(dy, dx))
                    local mx, my = (x0 + x1) / 2, (y0 + y1) / 2
                    New("Frame", {
                        Size = UDim2.fromOffset(len, 5), AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromOffset(mx, my), Rotation = ang,
                        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.9, BorderSizePixel = 0, Parent = screen,
                    }, { Corner(100) })
                    New("Frame", {
                        Size = UDim2.fromOffset(len, 2), AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromOffset(mx, my), Rotation = ang,
                        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.22, BorderSizePixel = 0, Parent = screen,
                    }, { Corner(100) })
                end

                -- Bright scanner: a soft vertical band with a glowing dot riding the
                -- waveform, sweeping left -> right on a loop.
                local scanGlow = New("Frame", {
                    Size = UDim2.fromOffset(20, h), Position = UDim2.fromOffset(PX - 10, 0),
                    BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.9, BorderSizePixel = 0, ZIndex = 2, Parent = screen,
                })
                local scan = New("Frame", {
                    Size = UDim2.fromOffset(2, h), Position = UDim2.fromOffset(PX, 0),
                    BackgroundColor3 = Theme.Text, BackgroundTransparency = 0.8, BorderSizePixel = 0, ZIndex = 3, Parent = screen,
                })
                local dotGlow = New("Frame", {
                    Size = UDim2.fromOffset(15, 15), AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.6, BorderSizePixel = 0, ZIndex = 3, Parent = screen,
                }, { Corner(100) })
                local dot = New("Frame", {
                    Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 4, Parent = screen,
                }, { Corner(100) })
                task.spawn(function()
                    local SPAN = opts.Sweep or 2.6
                    local t = 0
                    while screen.Parent do
                        t += task.wait(0.03)
                        local x, y = traceAt((t / SPAN) % 1)
                        scan.Position = UDim2.fromOffset(x, 0)
                        scanGlow.Position = UDim2.fromOffset(x - 10, 0)
                        dot.Position = UDim2.fromOffset(x, y)
                        dotGlow.Position = UDim2.fromOffset(x, y)
                    end
                end)
            end

            -- Live FPS / ping history graph. Two rolling sparklines (frames per
            -- second and round-trip latency) share the panel: every tick appends a
            -- fresh sample to a rolling window, redraws the polylines and prints the
            -- current values at the top. This replaces the old cosmetic ECG
            -- lifeline with a read-out that is actually useful.
            local function buildStatGraph(screen, w, h, opts)
                opts = opts or {}
                local PX = opts.Padding or 8
                local TOP = 18

                -- Faint plot grid.
                for gi = 1, 4 do
                    New("Frame", {
                        BackgroundColor3 = Theme.Text, BackgroundTransparency = 0.95, BorderSizePixel = 0,
                        Size = UDim2.new(0, 1, 1, -TOP), Position = UDim2.new(gi / 5, 0, 0, TOP), Parent = screen,
                    })
                end
                for gi = 1, 2 do
                    New("Frame", {
                        BackgroundColor3 = Theme.Text, BackgroundTransparency = 0.94, BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, gi / 3 + 0.02, TOP), Parent = screen,
                    })
                end

                local N = opts.Points or 40
                local plotTop = TOP + 2
                local plotH = math.max(h - plotTop - 8, 10)
                local span = math.max(w - PX * 2, 10) / (N - 1)
                local fpsColor, pingColor = Theme.Accent, Theme.Text:Lerp(Theme.Accent, 0.3)

                local function makeSegs(color)
                    local segs = {}
                    for i = 1, N - 1 do
                        segs[i] = New("Frame", {
                            Size = UDim2.fromOffset(1, 2), AnchorPoint = Vector2.new(0, 0.5),
                            BackgroundColor3 = color, BackgroundTransparency = 0.12,
                            BorderSizePixel = 0, ZIndex = 2, Parent = screen,
                        }, { Corner(100) })
                    end
                    return segs
                end
                local fpsSegs, pingSegs = makeSegs(fpsColor), makeSegs(pingColor)

                local fpsHist, pingHist = {}, {}
                for i = 1, N do fpsHist[i], pingHist[i] = 0, 0 end

                local function draw(segs, hist, maxV)
                    local function pt(i)
                        local v = math.clamp((hist[i] or 0) / maxV, 0, 1)
                        return PX + (i - 1) * span, plotTop + plotH - v * plotH
                    end
                    for i = 1, N - 1 do
                        local x0, y0 = pt(i)
                        local x1, y1 = pt(i + 1)
                        local dx, dy = x1 - x0, y1 - y0
                        local seg = segs[i]
                        seg.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 1, 2)
                        seg.Position = UDim2.fromOffset(x0, y0)
                        seg.Rotation = math.deg(math.atan2(dy, dx))
                    end
                end

                local fpsLbl = Label({ Text = "FPS  --", Font = Theme.FontBold, TextSize = 12,
                    TextColor3 = fpsColor, Size = UDim2.fromOffset(w * 0.5, 14), Position = UDim2.fromOffset(PX, 2),
                    ZIndex = 3, Parent = screen })
                local pingLbl = Label({ Text = "-- ms  PING", Font = Theme.FontBold, TextSize = 12,
                    TextColor3 = pingColor, Size = UDim2.fromOffset(w * 0.5 - PX, 14), Position = UDim2.fromOffset(w * 0.5, 2),
                    TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3, Parent = screen })

                local Stats = game:GetService("Stats")
                local frames, last = 0, os.clock()
                local conn = RunService.RenderStepped:Connect(function() frames += 1 end)
                task.spawn(function()
                    while screen.Parent do
                        task.wait(0.4)
                        local now = os.clock()
                        local fps = math.floor(frames / math.max(now - last, 0.001) + 0.5)
                        frames, last = 0, now
                        local ping = 0
                        pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
                        if ping <= 0 then pcall(function() ping = math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5) end) end
                        table.remove(fpsHist, 1);  fpsHist[N] = fps
                        table.remove(pingHist, 1); pingHist[N] = ping
                        draw(fpsSegs, fpsHist, opts.FpsMax or 240)
                        draw(pingSegs, pingHist, opts.PingMax or 400)
                        fpsLbl.Text = "FPS  " .. fps
                        pingLbl.Text = ping .. " ms  PING"
                    end
                    conn:Disconnect()
                end)
            end

            -- Builds the whole element set (checkbox/slider/...) inside an already
            -- positioned holder. `gw` is the holder's width so titles/labels size right.
            local function buildGroup(holder, gname, gicon, gw)
                local G = {}
                -- A group created with no name renders header-less: the box fills the
                -- whole holder so there is no empty title strip above it.
                local headerless = (gname == nil or gname == "")
                local boxY = headerless and 0 or 24
                if not headerless then
                    -- Menu names are text-only now: the little leading symbol that
                    -- used to sit before every group title has been dropped, so the
                    -- title starts flush at the panel's left padding.
                    Label({ Text = string.upper(gname), TextTransparency = 0.5, Font = Theme.FontBold, TextSize = Theme.TextSize, Size = UDim2.fromOffset(gw, 20), Position = UDim2.fromOffset(12, 0), Parent = holder })
                end
                local boxStroke = Stroke(Theme.Border, 0.85)
                -- Every menu panel wears the same chasing light band as the tab
                -- bubble: makeGlow adds the moving highlight (and keeps it following
                -- the theme) while boxPulses makes it breathe on the shared loop.
                makeGlow(boxStroke)
                table.insert(boxPulses, boxStroke)
                -- Same dark liquid-glass sheet as the tab rail bubble.
                local box = New("Frame", {
                    Size = UDim2.new(1, 0, 0, 0), Position = UDim2.fromOffset(0, boxY),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, BorderSizePixel = 0, Parent = holder,
                }, { Corner(14), boxStroke })
                glassSheen(box, 14, 118)
                -- Floating effect: a soft drop shadow tucked just below the panel,
                -- so every menu reads as though it hovers above the page instead
                -- of being painted flat onto it.
                local shadow = New("Frame", {
                    Size = box.Size, Position = UDim2.fromOffset(0, boxY + 6),
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0), BackgroundTransparency = 0.5,
                    BorderSizePixel = 0, ZIndex = 0, Parent = holder,
                }, { Corner(16) })
                local function syncShadow() shadow.Size = box.Size end
                syncShadow()
                box:GetPropertyChangedSignal("Size"):Connect(syncShadow)
                -- Plain auto-sizing container (not a scroller): the panel is always
                -- exactly as tall as its contents, so nothing is ever clipped.
                local list = New("Frame", {
                    Size = UDim2.new(1, -24, 0, 0), Position = UDim2.fromOffset(12, 1),
                    AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, BorderSizePixel = 0,
                    Parent = box,
                }, {
                    New("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
                    New("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
                })
                local n = 0
                local function row(h, text)
                    n += 1
                    local f = New("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundTransparency = 1, LayoutOrder = n, Parent = list })
                    if text and text ~= "" then
                        table.insert(Window.Searchables, { obj = f, text = string.lower(text), page = page })
                    end
                    return f
                end
                local function flag(f, v) if f then Library.Flags[f] = v end end
                local function reg(f, obj) if f then Window.Elements[f] = obj end end

                -- Shared color-picker popup builder (used standalone and inline on rows).
                local function buildColorPicker(prev, defaultColor, flagName, callback, alphaDefault)
                    local h, s, v = (defaultColor or Color3.new(1, 1, 1)):ToHSV()
                    local alpha = alphaDefault or 1
                    -- Popup wears the same dark glass sheet as the rail bubble.
                    local pop = New("Frame", {
                        Visible = false, ZIndex = 60, Size = UDim2.fromOffset(180, 214),
                        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, Parent = gui,
                    }, { Corner(6), Stroke(Theme.Border, 0.85) })
                    local sv = New("ImageButton", {
                        ZIndex = 61, Size = UDim2.fromOffset(164, 164), Position = UDim2.fromOffset(8, 8),
                        BackgroundColor3 = Color3.fromHSV(h, 1, 1), AutoButtonColor = false, Image = "", Parent = pop,
                    }, { Corner(4) })
                    New("Frame", { ZIndex = 62, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv }, {
                        Corner(4), New("UIGradient", { Transparency = NumberSequence.new(0, 1) }) })
                    New("Frame", { ZIndex = 63, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv }, {
                        Corner(4), New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }) })
                    local svKnob = New("Frame", { ZIndex = 64, Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(.5, .5),
                        BackgroundTransparency = 1, Parent = sv }, { Corner(4), Stroke(Color3.new(1, 1, 1), 0) })

                    local hue = New("ImageButton", {
                        ZIndex = 61, Size = UDim2.fromOffset(164, 8), Position = UDim2.fromOffset(8, 178),
                        BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Image = "", Parent = pop,
                    }, { Corner(4), New("UIGradient", { Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)), ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)), ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)), ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
                        ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)) }) }) })
                    local hueKnob = New("Frame", { ZIndex = 62, Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.new(h, 0, .5, 0), BackgroundColor3 = Color3.fromHSV(h, 1, 1), Parent = hue }, { Corner(6) })

                    local abar = New("ImageButton", {
                        ZIndex = 61, Size = UDim2.fromOffset(164, 8), Position = UDim2.fromOffset(8, 196),
                        BackgroundColor3 = Color3.fromHSV(h, s, v), AutoButtonColor = false, Image = "", Parent = pop,
                    }, { Corner(3), New("UIGradient", { Transparency = NumberSequence.new(1, 0) }) })
                    local aKnob = New("Frame", { ZIndex = 62, Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.new(alpha, 0, .5, 0), BackgroundColor3 = Color3.fromHSV(h, s, v), Parent = abar }, { Corner(6) })

                    local obj = {}
                    local function refresh()
                        local c = Color3.fromHSV(h, s, v)
                        prev.BackgroundColor3 = c
                        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                        svKnob.Position = UDim2.fromScale(s, 1 - v)
                        hueKnob.Position = UDim2.new(h, 0, .5, 0); hueKnob.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                        abar.BackgroundColor3 = c; aKnob.Position = UDim2.new(alpha, 0, .5, 0); aKnob.BackgroundColor3 = c
                        flag(flagName, c)
                        if callback then task.spawn(callback, c, alpha) end
                    end
                    function obj:Set(c, a) h, s, v = c:ToHSV(); alpha = a or alpha; refresh() end
                    function obj:Get() return Color3.fromHSV(h, s, v), alpha end

                    local mode
                    local function drag(pos)
                        if mode == "sv" then
                            s = math.clamp((pos.X - sv.AbsolutePosition.X) / sv.AbsoluteSize.X, 0, 1)
                            v = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / sv.AbsoluteSize.Y, 0, 1)
                        elseif mode == "h" then
                            h = math.clamp((pos.X - hue.AbsolutePosition.X) / hue.AbsoluteSize.X, 0, 0.999)
                        elseif mode == "a" then
                            alpha = math.clamp((pos.X - abar.AbsolutePosition.X) / abar.AbsoluteSize.X, 0, 1)
                        end
                        refresh()
                    end
                    for el, m in pairs({ [sv] = "sv", [hue] = "h", [abar] = "a" }) do
                        el.InputBegan:Connect(function(i)
                            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                                mode = m
                                activePointer = drag
                                drag(i.Position)
                            end
                        end)
                    end
                    prev.MouseButton1Click:Connect(function()
                        pop.Visible = not pop.Visible
                        local ap = prev.AbsolutePosition
                        pop.Position = UDim2.fromOffset(ap.X + 24, ap.Y)
                    end)
                    UserInputService.InputBegan:Connect(function(i)
                        if pop.Visible and i.UserInputType == Enum.UserInputType.MouseButton1 then
                            local m, p, sz = i.Position, pop.AbsolutePosition, pop.AbsoluteSize
                            local b = prev.AbsolutePosition
                            local inPop = m.X >= p.X and m.X <= p.X + sz.X and m.Y >= p.Y and m.Y <= p.Y + sz.Y
                            local inPrev = m.X >= b.X and m.X <= b.X + 16 and m.Y >= b.Y and m.Y <= b.Y + 16
                            if not inPop and not inPrev then pop.Visible = false end
                        end
                    end)
                    refresh()
                    reg(flagName, obj)
                    return obj
                end

                function G:AddCheckbox(o)
                    o = type(o) == "string" and { Name = o } or o
                    local state = o.Default or false
                    local hasColor = o.ColorFlag ~= nil
                    local r = row(18, o.Name)
                    local lbl = Label({ Text = o.Name, Size = UDim2.new(1, hasColor and -70 or -48, 1, 0), TextColor3 = state and Theme.Text or Theme.TextDisabled, Parent = r })
                    if o.Icon then
                        Icon(o.Icon, 12, lbl.TextColor3, { Position = UDim2.fromOffset(lbl.TextBounds.X + 4, 3), Parent = r })
                    end
                    if hasColor then
                        local prev = New("TextButton", {
                            Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -60, 0, 1),
                            BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Text = "", Parent = r,
                        }, { Corner(8) })
                        buildColorPicker(prev, o.Color, o.ColorFlag, o.ColorCallback, o.ColorAlpha)
                    end
                    -- Glass switch: the same liquid-glass shell as a tab button -- a
                    -- translucent accent sheet under a bright top light with a
                    -- hairline accent rim. An inner accent fill floods across when
                    -- the toggle turns on, and a bright knob slides across.
                    local trackStroke = Stroke(Theme.Accent, 0.85); trackStroke.Thickness = 1.5
                    local sw = New("TextButton", {
                        Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -42, 0, 0),
                        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.86,
                        AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(100), trackStroke })
                    -- Bright top light across the upper half.
                    New("Frame", {
                        Size = UDim2.new(1, 0, 0.55, 0), BackgroundColor3 = Color3.new(1, 1, 1),
                        BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 0, Parent = sw,
                    }, { Corner(100), New("UIGradient", { Rotation = 90,
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1),
                        }) }) })
                    local swFill = New("Frame", {
                        Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = sw,
                    }, { Corner(100) })
                    themedGradient({ Rotation = 0, Parent = swFill }, accentSolid)
                    New("Frame", {
                        Size = UDim2.new(1, 0, 0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1),
                        BackgroundTransparency = 0.7, BorderSizePixel = 0, Parent = swFill,
                    }, { Corner(100), New("UIGradient", { Rotation = 90,
                        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) }) }) })
                    -- Accent halo that lights up only while the switch is on.
                    local swGlow = Stroke(Theme.Accent, 1); swGlow.Thickness = 3
                    swGlow.Parent = sw
                    local knob = New("Frame", {
                        Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0, 12, 0.5, 0), BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Parent = sw,
                    }, { Corner(100), New("UIGradient", { Rotation = 120,
                        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 0.5) }) }) })
                    local knobDot = New("Frame", {
                        Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = knob,
                    }, { Corner(100) })
                    local obj = {}
                    function obj:Set(v, silent)
                        state = v
                        local e = Enum.EasingStyle.Quint
                        Tween(swFill, .28, { Size = UDim2.new(v and 1 or 0, 0, 1, 0) }, e)
                        Tween(knob, .3, { Position = UDim2.new(0, v and 30 or 12, 0.5, 0) }, Enum.EasingStyle.Back)
                        Tween(knobDot, .25, { BackgroundColor3 = v and Theme.Accent or Theme.TextDisabled,
                            Size = UDim2.fromOffset(v and 6 or 4, v and 6 or 4) }, e)
                        Tween(trackStroke, .28, { Transparency = v and 0.4 or 0.85 }, e)
                        Tween(swGlow, .28, { Transparency = v and 0.25 or 1 }, e)
                        lbl.TextColor3 = v and Theme.Text or Theme.TextDisabled
                        flag(o.Flag, v)
                        if not silent and o.Callback then task.spawn(o.Callback, v) end
                    end
                    function obj:Get() return state end
                    sw.MouseButton1Click:Connect(function()
                        local nv = not state
                        obj:Set(nv)
                        if nv and Window.Notify and o.Notify ~= false then Window:Notify(o.Name, "Enabled") end
                    end)
                    obj:Set(state, true)
                    reg(o.Flag, obj)
                    return obj
                end

                function G:AddSlider(o)
                    local min, max = o.Min or 0, o.Max or 100
                    local val = math.clamp(o.Default or min, min, max)
                    local suffix = o.Suffix or ""
                    local r = row(26, o.Name)
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -152, 1, 0), Parent = r })
                    -- Track wears the same dark glass sheet as the tab rail.
                    local bar = New("TextButton", {
                        Size = UDim2.fromOffset(104, 10), Position = UDim2.new(1, -152, 0, 8),
                        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40,
                        AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(5), Stroke(Theme.Border, 0.85) })
                    -- Liquid fill: a themed gradient that swells as the value rises,
                    -- edged with a soft accent glow.
                    local fillGlow = Stroke(Theme.Accent, 0.5); fillGlow.Thickness = 3
                    local fill = New("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, ClipsDescendants = true, Parent = bar }, { Corner(5), fillGlow })
                    themedGradient({ Rotation = 0, Parent = fill }, accentSolid)
                    -- Liquid wave: a soft highlight band that flows across the filled portion.
                    local wave = New("Frame", {
                        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
                        ZIndex = 2, Parent = fill,
                    }, { Corner(5) })
                    local waveGrad = New("UIGradient", {
                        Color = ColorSequence.new(Color3.new(1, 1, 1)),
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 1),
                            NumberSequenceKeypoint.new(0.25, 0.55),
                            NumberSequenceKeypoint.new(0.5, 0.85),
                            NumberSequenceKeypoint.new(0.75, 0.55),
                            NumberSequenceKeypoint.new(1, 1),
                        }),
                        Offset = Vector2.new(-1, 0), Parent = wave,
                    })
                    TweenService:Create(waveGrad,
                        TweenInfo.new(1.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false),
                        { Offset = Vector2.new(1, 0) }):Play()
                    New("Frame", {
                        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0, 0),
                        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.55, BorderSizePixel = 0,
                        ZIndex = 3, Parent = fill,
                    })
                    local grabGlow = Stroke(Theme.Accent, 0.3); grabGlow.Thickness = 3
                    local grab = New("Frame", {
                        Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, -2, 0.5, 0),
                        BackgroundColor3 = Theme.Text, Parent = bar,
                    }, { Corner(10), grabGlow })
                    -- Glass bead: a sheen across the knob so it catches the light.
                    New("UIGradient", {
                        Rotation = 120,
                        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(1, 0.8) }),
                        Parent = grab,
                    })
                    Icon(Icons.crown, 11, Theme.Accent, {
                        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 2, Parent = grab })
                    -- Soft halo that travels with the knob for a glowing look
                    New("Frame", {
                        Size = UDim2.fromScale(2.1, 2.1), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.78, BorderSizePixel = 0, ZIndex = 0, Parent = grab,
                    }, { Corner(100) })
                    local box = New("Frame", {
                        Size = UDim2.fromOffset(34, 22), Position = UDim2.new(1, -34, 0, 2),
                        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, Parent = r,
                    }, { Corner(8), Stroke(Theme.Border, 0.85) })
                    local vt = Label({ Text = "", TextSize = 16, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = box })
                    local obj = {}
                    function obj:Set(v, instant)
                        v = math.clamp(v, min, max)
                        if not o.Decimals then v = math.floor(v + 0.5) else v = math.floor(v * 10 ^ o.Decimals + .5) / 10 ^ o.Decimals end
                        val = v
                        local p = (v - min) / (max - min)
                        local t = instant and 0 or .12
                        Tween(fill, t, { Size = UDim2.new(p, 0, 1, 0) })
                        Tween(grab, t, { Position = UDim2.new(p, -2, 0.5, 0) })
                        vt.Text = tostring(v) .. suffix
                        flag(o.Flag, v)
                        if o.Callback then task.spawn(o.Callback, v) end
                    end
                    function obj:Get() return val end
                    local function update(x) obj:Set(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)) end
                    bar.InputBegan:Connect(function(i)
                        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                            activePointer = function(p) update(p.X) end
                            update(i.Position.X)
                        end
                    end)
                    obj:Set(val, true)
                    reg(o.Flag, obj)
                    return obj
                end

                function G:AddDropdown(o)
                    local items = o.Items or {}
                    local multi = o.Multi and true or false
                    local sel
                    if multi then
                        sel = o.Default or {}
                        if typeof(sel) ~= "table" then sel = sel ~= nil and { [sel] = true } or {} end
                    else
                        sel = o.Default or items[1]
                    end
                    local function selText()
                        if not multi then return tostring(sel or "") end
                        local n = 0
                        for _ in pairs(sel) do n += 1 end
                        if n == 0 then return "None" end
                        if n == 1 then for k in pairs(sel) do return tostring(k) end end
                        return n .. " selected"
                    end
                    local r = row(20, o.Name)
                    r.ZIndex = 5
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -135, 1, 0), Parent = r })
                    local box = New("TextButton", {
                        Size = UDim2.fromOffset(130, 20), Position = UDim2.new(1, -130, 0, 0),
                        AutoButtonColor = false, Text = "", ClipsDescendants = true, Parent = r,
                    }, { Corner(10) })
                    -- The closed list wears the same accent glass as a tab button.
                    glassControl(box, 10)
                    local pv = Label({ Text = selText(), TextColor3 = Theme.TextDisabled, ClipsDescendants = true,
                        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(4, 0), ZIndex = 2, Parent = box })
                    local arrow = Label({ Text = "▼", TextSize = 9, TextXAlignment = Enum.TextXAlignment.Center,
                        Size = UDim2.fromOffset(14, 20), Position = UDim2.new(1, -10, 0, 10),
                        AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 2, Parent = box })

                    local popup = New("ScrollingFrame", {
                        Visible = false, ZIndex = 50, Size = UDim2.fromOffset(130, 0),
                        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, BorderSizePixel = 0,
                        ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Accent,
                        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = gui,
                    }, { Corner(12), Stroke(Theme.Border, 0.85),
                        New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2) }),
                        New("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
                            PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }) })
                    -- GroupTransparency fades the whole list (background + rows) in one
                    -- property, but it is not on every client build, so detect it once.
                    local canFade = pcall(function() popup.GroupTransparency = popup.GroupTransparency end)
                    local obj, open, posConn = {}, false, nil
                    local function isSel(it)
                        if multi then return sel[it] == true end
                        return it == sel
                    end
                    local function build()
                        local s = (uiScale and uiScale.Scale) or 1
                        local rowH = math.max(14, math.floor(20 * s + 0.5))
                        local rowText = math.max(8, math.floor(Theme.TextSize * s + 0.5))
                        for _, c in ipairs(popup:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                        for i, it in ipairs(items) do
                            local selected = isSel(it)
                            local b = New("TextButton", {
                                Size = UDim2.new(1, 0, 0, rowH), BackgroundColor3 = selected and Theme.Accent or Theme.Text,
                                BackgroundTransparency = selected and 0.5 or 1, AutoButtonColor = false, ZIndex = 51,
                                Text = (multi and (selected and "  [x] " or "  [ ] ") or "  ") .. tostring(it),
                                Font = Theme.Font, TextSize = rowText,
                                TextColor3 = selected and Theme.Text or Theme.TextDisabled,
                                TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = i, Parent = popup,
                            }, { Corner(8) })
                            b.MouseEnter:Connect(function()
                                if not isSel(it) then b.BackgroundTransparency = 0.75; b.TextColor3 = Theme.Text end
                            end)
                            b.MouseLeave:Connect(function()
                                if not isSel(it) then b.BackgroundTransparency = 1; b.TextColor3 = Theme.TextDisabled end
                            end)
                            b.MouseButton1Click:Connect(function()
                                if multi then
                                    sel[it] = (not sel[it]) and true or nil
                                    obj:Set(sel)
                                    build()
                                else
                                    obj:Set(it)
                                    obj:Close()
                                end
                            end)
                        end
                    end
                    function obj:Close()
                        open = false
                        if posConn then posConn:Disconnect(); posConn = nil end
                        if canFade then Tween(popup, .15, { GroupTransparency = 1 }) end
                        Tween(arrow, .18, { Rotation = 0 })
                        Tween(popup, .15, { Size = UDim2.fromOffset(popup.AbsoluteSize.X, 0) }).Completed:Connect(function()
                            if not open then
                                popup.Visible = false
                                if canFade then popup.GroupTransparency = 0 end
                            end
                        end)
                    end
                    function obj:Open()
                        open = true
                        build()
                        local s = (uiScale and uiScale.Scale) or 1
                        local rowH = math.max(14, math.floor(20 * s + 0.5))
                        popup.AnchorPoint = Vector2.new(0, 0)
                        local function place()
                            -- Hang the list off the control's BOTTOM-left edge. The control
                            -- lives inside the scaled menu canvas while the popup is parented
                            -- to the (unscaled) ScreenGui, so instead of converting between
                            -- coordinate spaces by hand we nudge the popup by the gap between
                            -- the control's and the popup's own AbsolutePosition. Position
                            -- shifts AbsolutePosition 1:1, so this lands exactly under the
                            -- control, and any GUI-inset offset cancels out because both are
                            -- GuiObjects inside the same ScreenGui.
                            local boxPos, boxSize = box.AbsolutePosition, box.AbsoluteSize
                            local cur = popup.AbsolutePosition
                            popup.Position = popup.Position + UDim2.fromOffset(
                                boxPos.X - cur.X,
                                boxPos.Y + boxSize.Y + 2 - cur.Y
                            )
                        end
                        place()
                        popup.Visible = true
                        -- Fade the list in while it unfolds, and spin the arrow.
                        if canFade then
                            popup.GroupTransparency = 1
                            Tween(popup, .2, { GroupTransparency = 0 })
                        end
                        Tween(arrow, .2, { Rotation = 180 })
                        Tween(popup, .2, { Size = UDim2.fromOffset(box.AbsoluteSize.X, math.min(#items, 8) * rowH) })
                        -- Keep the list pinned to the control's bottom edge for as long as
                        -- it is open (menu DPI scale, scrolling and dragging all move the
                        -- control, and the popup must follow it exactly).
                        if not posConn then
                            posConn = RunService.RenderStepped:Connect(function()
                                if open and box.Parent then place() end
                            end)
                        end
                    end
                    function obj:Set(v)
                        if multi then
                            if typeof(v) ~= "table" then v = {} end
                            sel = v
                        else
                            sel = v
                        end
                        pv.Text = selText()
                        flag(o.Flag, sel)
                        if o.Callback then task.spawn(o.Callback, sel) end
                    end
                    function obj:Refresh(newItems) items = newItems; pv.Text = selText(); if open then build() end end
                    function obj:Get() return sel end
                    function obj:IsOpen() return open end
                    openDropdowns[obj] = true
                    box.MouseEnter:Connect(function() Tween(box, .2, { BackgroundTransparency = 0.72 }) end)
                    box.MouseLeave:Connect(function() Tween(box, .2, { BackgroundTransparency = 0.86 }) end)
                    box.MouseButton1Click:Connect(function() if open then obj:Close() else obj:Open() end end)
                    UserInputService.InputBegan:Connect(function(i)
                        if open and i.UserInputType == Enum.UserInputType.MouseButton1 then
                            local m, p, s = i.Position, popup.AbsolutePosition, popup.AbsoluteSize
                            local b, bs = box.AbsolutePosition, box.AbsoluteSize
                            local inPop = m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
                            local inBox = m.X >= b.X and m.X <= b.X + bs.X and m.Y >= b.Y and m.Y <= b.Y + bs.Y
                            if not inPop and not inBox then obj:Close() end
                        end
                    end)
                    flag(o.Flag, sel)
                    reg(o.Flag, obj)
                    return obj
                end
                G.AddCombo = G.AddDropdown

                function G:AddTextbox(o)
                    local r = row(20, o.Name)
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -135, 1, 0), Parent = r })
                    local frame = New("Frame", {
                        Size = UDim2.fromOffset(130, 20), Position = UDim2.new(1, -130, 0, 0),
                        Parent = r,
                    }, { Corner(8) })
                    glassControl(frame, 8)
                    local tb = New("TextBox", {
                        Size = UDim2.new(1, -8, 1, 0), Position = UDim2.fromOffset(4, 0), BackgroundTransparency = 1,
                        Text = o.Default or "", PlaceholderText = o.Placeholder or "", ClearTextOnFocus = false,
                        Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.Text,
                        PlaceholderColor3 = Theme.TextDisabled, TextXAlignment = Enum.TextXAlignment.Left,
                        ClipsDescendants = true, Parent = frame,
                    })
                    frame.MouseEnter:Connect(function() if not tb:IsFocused() then Tween(frame, .2, { BackgroundTransparency = 0.74 }) end end)
                    frame.MouseLeave:Connect(function() if not tb:IsFocused() then Tween(frame, .2, { BackgroundTransparency = 0.86 }) end end)
                    tb.Focused:Connect(function() Tween(frame, .2, { BackgroundTransparency = 0.68 }) end)
                    tb.FocusLost:Connect(function(enter)
                        Tween(frame, .2, { BackgroundTransparency = 0.86 })
                        flag(o.Flag, tb.Text)
                        if o.Callback then task.spawn(o.Callback, tb.Text, enter) end
                    end)
                    flag(o.Flag, tb.Text)
                    local obj = { Set = function(_, v) tb.Text = v; flag(o.Flag, v) end, Get = function() return tb.Text end }
                    reg(o.Flag, obj)
                    return obj
                end
                G.AddInput = G.AddTextbox

                function G:AddColorPicker(o)
                    local r = row(16, o.Name)
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -30, 1, 0), Parent = r })
                    local prev = New("TextButton", {
                        Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -16, 0, 0),
                        BackgroundColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Text = "", Parent = r,
                    }, { Corner(8) })
                    return buildColorPicker(prev, o.Default, o.Flag, o.Callback, o.Alpha)
                end

                function G:AddButton(o)
                    o = type(o) == "string" and { Name = o } or o
                    local r = row(24, o.Name)
                    -- Same liquid-glass language as the tab rail buttons: a
                    -- translucent accent sheet under a bright top light with a
                    -- crisp hairline rim.
                    local b = New("TextButton", {
                        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.84,
                        AutoButtonColor = false, Text = "", ClipsDescendants = true, Parent = r,
                    }, { Corner(16) })
                    -- Accent glass fill that swells in on hover / press.
                    local bFill = New("Frame", {
                        Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.35,
                        BorderSizePixel = 0, ZIndex = 0, Parent = b,
                    }, { Corner(16) })
                    themedGradient({ Rotation = 90, Parent = bFill }, function()
                        return ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.22)),
                            ColorSequenceKeypoint.new(1, Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.55)),
                        })
                    end)
                    -- Top light: a soft white sheen across the upper half.
                    New("Frame", {
                        Size = UDim2.new(1, 0, 0.55, 0), BackgroundColor3 = Color3.new(1, 1, 1),
                        BackgroundTransparency = 0.72, BorderSizePixel = 0, ZIndex = 0, Parent = b,
                    }, { Corner(16), New("UIGradient", { Rotation = 90,
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1),
                        }) }) })
                    glassSheen(b, 16, 118)
                    local bScale = New("UIScale", { Scale = 1, Parent = b })
                    -- Accent border that lights up (and thickens) while hovered.
                    local bStroke = Stroke(Theme.Accent, 0.7)
                    bStroke.Parent = b
                    -- Soft highlight band that sweeps across the button on hover / press.
                    local shine = New("Frame", {
                        Size = UDim2.new(0.4, 0, 1, 0), Position = UDim2.new(-0.5, 0, 0, 0),
                        BackgroundColor3 = Theme.Text, BorderSizePixel = 0, ZIndex = 1, Parent = b,
                    })
                    New("UIGradient", {
                        Rotation = 12,
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0.0, 1),
                            NumberSequenceKeypoint.new(0.5, 0.4),
                            NumberSequenceKeypoint.new(1.0, 1),
                        }),
                        Parent = shine,
                    })
                    -- Text sits above the shine so the sweep never hides the label.
                    local txt = New("TextLabel", {
                        Size = UDim2.new(1, -24, 1, 0), Position = UDim2.fromOffset(14, 0), BackgroundTransparency = 1, Text = o.Name,
                        Font = Theme.FontBold, TextSize = Theme.TextSize, TextColor3 = Theme.Text,
                        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2, Parent = b,
                    })
                    local sweep = 0
                    local function playShine()
                        sweep += 1
                        local my = sweep
                        shine.Position = UDim2.new(-0.5, 0, 0, 0)
                        Tween(shine, .55, { Position = UDim2.new(1.1, 0, 0, 0) }, Enum.EasingStyle.Quart)
                        task.delay(.65, function()
                            if sweep == my then shine.Position = UDim2.new(-0.5, 0, 0, 0) end
                        end)
                    end
                    b.MouseEnter:Connect(function()
                        Tween(b, .15, { BackgroundTransparency = 0.68 })
                        Tween(bFill, .15, { BackgroundTransparency = 0.18 })
                        Tween(bScale, .25, { Scale = 1.03 }, Enum.EasingStyle.Back)
                        Tween(bStroke, .2, { Transparency = 0.15, Thickness = 1.8 }, Enum.EasingStyle.Quint)
                        playShine()
                    end)
                    b.MouseLeave:Connect(function()
                        Tween(b, .15, { BackgroundTransparency = 0.84 })
                        Tween(bFill, .15, { BackgroundTransparency = 0.35 })
                        Tween(bScale, .25, { Scale = 1 }, Enum.EasingStyle.Quint)
                        Tween(bStroke, .25, { Transparency = 0.7, Thickness = 1 }, Enum.EasingStyle.Quint)
                    end)
                    b.MouseButton1Down:Connect(function()
                        Tween(bFill, .1, { BackgroundTransparency = 0.05 })
                        bScale.Scale = 0.96
                    end)
                    b.MouseButton1Up:Connect(function()
                        Tween(bFill, .1, { BackgroundTransparency = 0.18 })
                        Tween(bScale, .4, { Scale = 1.03 }, Enum.EasingStyle.Back)
                        playShine()
                    end)
                    b.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
                    return b
                end

                -- A transport-agnostic chat panel: a dark-glass transcript board
                -- above an accent-glass input row. The caller owns the networking
                -- and feeds lines in through obj:Push(name, text, isSelf); text the
                -- user types is handed back through o.OnSend.
                function G:AddChat(o)
                    o = o or {}
                    local H = o.Height or 320
                    local r = row(H, o.Name or "Chat")

                    local emojis = o.Emojis or {}
                    local hasEmoji = #emojis > 0
                    local toolH, inputH = 18, 28
                    local emojiH = hasEmoji and 26 or 0
                    local emojiGap = hasEmoji and 4 or 0
                    local bottomH = inputH + (hasEmoji and (emojiH + emojiGap) or 0)
                    local logY = toolH + 4

                    -- Toolbar: the board's name plus a quiet "Clear" action.
                    Label({ Text = string.upper(o.Name or "Chat"), Font = Theme.FontBold, TextSize = 12,
                        TextColor3 = Theme.TextDisabled, TextTransparency = 0.1,
                        Size = UDim2.new(1, -70, 0, toolH), Position = UDim2.fromOffset(2, 0),
                        TextXAlignment = Enum.TextXAlignment.Left, VerticalAlignment = Enum.VerticalAlignment.Center, Parent = r })
                    local clearBtn = New("TextButton", {
                        Size = UDim2.fromOffset(64, toolH), Position = UDim2.new(1, -64, 0, 0),
                        AutoButtonColor = false, Text = "Clear", Font = Theme.Font, TextSize = 12,
                        TextColor3 = Theme.TextDisabled, BackgroundTransparency = 1, Parent = r,
                    })
                    clearBtn.MouseEnter:Connect(function() clearBtn.TextColor3 = Theme.Text end)
                    clearBtn.MouseLeave:Connect(function() clearBtn.TextColor3 = Theme.TextDisabled end)

                    -- Transcript board: the same dark liquid-glass sheet as the rail.
                    local log = New("ScrollingFrame", {
                        Size = UDim2.new(1, 0, 1, -(logY + bottomH + 6)), Position = UDim2.fromOffset(0, logY),
                        BackgroundColor3 = Theme.WindowBg,
                        BackgroundTransparency = 0.40, BorderSizePixel = 0,
                        ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent,
                        ScrollingDirection = Enum.ScrollingDirection.Y,
                        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = r,
                    }, { Corner(12), Stroke(Theme.Border, 0.85) })
                    local transcript = New("Frame", {
                        Size = UDim2.new(1, -14, 0, 0), Position = UDim2.fromOffset(7, 0),
                        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = log,
                    }, {
                        New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
                        New("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }),
                    })

                    -- Emoji strip: tap a glyph to drop it into the input.
                    local tb
                    if hasEmoji then
                        local bar = New("Frame", {
                            Size = UDim2.new(1, 0, 0, emojiH),
                            Position = UDim2.new(0, 0, 1, -(inputH + emojiGap + emojiH)),
                            BackgroundTransparency = 1, Parent = r,
                        }, {
                            New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal,
                                SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4),
                                VerticalAlignment = Enum.VerticalAlignment.Center }),
                        })
                        for i, e in ipairs(emojis) do
                            local eb = New("TextButton", {
                                Size = UDim2.fromOffset(emojiH, emojiH), LayoutOrder = i, AutoButtonColor = false,
                                Text = e, Font = Theme.Font, TextSize = 15, TextColor3 = Theme.Text, Parent = bar,
                            }, { Corner(8) })
                            glassControl(eb, 8)
                            eb.MouseButton1Click:Connect(function()
                                if tb then tb.Text = tb.Text .. e; tb:CaptureFocus() end
                            end)
                        end
                    end

                    -- Input row wears the tab-button accent glass.
                    local field = New("Frame", {
                        Size = UDim2.new(1, -76, 0, 28), Position = UDim2.new(0, 0, 1, -28), Parent = r,
                    }, { Corner(10) })
                    glassControl(field, 10)
                    tb = New("TextBox", {
                        Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0),
                        BackgroundTransparency = 1, Text = "", ClearTextOnFocus = false,
                        PlaceholderText = o.Placeholder or "Type a message...",
                        Font = Theme.Font, TextSize = Theme.TextSize, TextColor3 = Theme.Text,
                        PlaceholderColor3 = Theme.TextDisabled,
                        TextXAlignment = Enum.TextXAlignment.Left, Parent = field,
                    })
                    local sendBtn = New("TextButton", {
                        Size = UDim2.fromOffset(68, 28), Position = UDim2.new(1, -68, 1, -28),
                        AutoButtonColor = false, Text = "Send", Font = Theme.FontBold,
                        TextSize = Theme.TextSize, TextColor3 = Theme.Text, Parent = r,
                    }, { Corner(10) })
                    glassControl(sendBtn, 10)

                    local function hex(c)
                        return string.format("#%02x%02x%02x",
                            math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
                    end
                    local function esc(s)
                        return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
                    end
                    local lines, count = {}, 0
                    local function push(name, msg, isSelf)
                        count += 1
                        local col = isSelf and hex(Theme.Accent) or hex(Theme.Border)
                        local stamp = ""
                        if o.Timestamp then
                            stamp = '<font color="' .. hex(Theme.TextDisabled) .. '">' .. os.date("%H:%M") .. '</font>  '
                        end
                        local line = New("TextLabel", {
                            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
                            BackgroundTransparency = 1, Font = Theme.Font, TextSize = Theme.TextSize,
                            TextColor3 = Theme.Text, TextWrapped = true, RichText = true,
                            TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
                            LayoutOrder = count, Parent = transcript,
                        })
                        line.Text = string.format('%s<font color="%s"><b>%s</b></font>  %s',
                            stamp, col, esc(name or "?"), esc(msg or ""))
                        table.insert(lines, line)
                        if #lines > 200 then local old = table.remove(lines, 1); if old then old:Destroy() end end
                        task.defer(function() log.CanvasPosition = Vector2.new(0, log.AbsoluteCanvasSize.Y) end)
                    end
                    local function send()
                        local text = tb.Text
                        if not text or text == "" then return end
                        tb.Text = ""
                        if o.OnSend then task.spawn(o.OnSend, text) end
                    end
                    tb.FocusLost:Connect(function(enter) if enter then send() end end)
                    sendBtn.MouseEnter:Connect(function() Tween(sendBtn, .15, { BackgroundTransparency = 0.66 }) end)
                    sendBtn.MouseLeave:Connect(function() Tween(sendBtn, .15, { BackgroundTransparency = 0.86 }) end)
                    sendBtn.MouseButton1Click:Connect(send)

                    local obj = {}
                    function obj:Push(name, msg, isSelf) push(name, msg, isSelf and true or false) end
                    function obj:Clear()
                        for _, l in ipairs(lines) do if l then l:Destroy() end end
                        lines, count = {}, 0
                    end
                    function obj:Focus() tb:CaptureFocus() end
                    clearBtn.MouseButton1Click:Connect(function() obj:Clear() end)
                    return obj
                end

                function G:AddKeybind(o)
                    local key = o.Default
                    local r = row(20, o.Name)
                    Label({ Text = o.Name, TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -75, 1, 0), Parent = r })
                    -- Keycap wears the tab-button glass (translucent accent sheet
                    -- under a bright top light with a hairline accent rim).
                    local b = New("TextButton", {
                        Size = UDim2.fromOffset(70, 20), Position = UDim2.new(1, -70, 0, 0),
                        AutoButtonColor = false, Text = key and key.Name or "None", Font = Theme.Font, TextSize = 14,
                        TextColor3 = Theme.Text, Parent = r,
                    }, { Corner(8) })
                    glassControl(b, 8)
                    local obj = {}
                    function obj:Set(v)
                        key = v
                        b.Text = key and key.Name or "None"
                        flag(o.Flag, key)
                    end
                    function obj:Get() return key end
                    local listening = false
                    b.MouseButton1Click:Connect(function() listening = true; b.Text = "..." end)
                    UserInputService.InputBegan:Connect(function(i, gp)
                        if listening and i.UserInputType == Enum.UserInputType.Keyboard then
                            listening = false
                            obj:Set((i.KeyCode ~= Enum.KeyCode.Escape) and i.KeyCode or nil)
                        elseif not gp and key and i.KeyCode == key and o.Callback then
                            task.spawn(o.Callback, key)
                        end
                    end)
                    reg(o.Flag, obj)
                    flag(o.Flag, key)
                    return obj
                end

                function G:AddSeparator()
                    local r = row(1)
                    r.BackgroundColor3 = Theme.Border; r.BackgroundTransparency = 0.94; r.BorderSizePixel = 0
                end

                function G:AddLabel(text)
                    local r = row(14, text)
                    return Label({ Text = text, TextColor3 = Theme.TextDisabled, Size = UDim2.fromScale(1, 1), Parent = r })
                end

                -- Live 3D viewport (used by the CHARACTER preview). Parents a
                -- ViewportFrame + its own Camera into a rounded holder and hands
                -- back a small handle so callers can set the rendered object.
                function G:AddViewport(o)
                    o = o or {}
                    local r = row(o.Height or 200, o.Name or "Viewport")
                    local holder = New("Frame", {
                        Size = UDim2.fromScale(1, 1), BackgroundColor3 = o.Background or Theme.WindowBg,
                        BackgroundTransparency = 0, BorderSizePixel = 0, Parent = r,
                    }, { Corner(o.Radius or 12), Stroke(Theme.Border, 0.85) })
                    local vp = New("ViewportFrame", {
                        Name = "Preview", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                        BorderSizePixel = 0, Parent = holder,
                    })
                    vp.Ambient = Color3.fromRGB(160, 160, 170)
                    vp.LightColor = Color3.fromRGB(255, 255, 255)
                    vp.LightDirection = Vector3.new(-0.4, -1, -0.7)
                    local cam = New("Camera", { FieldOfView = 50, Parent = vp })
                    vp.CurrentCamera = cam

                    local obj = { Frame = vp, Camera = cam, Holder = holder, Container = holder }
                    local current
                    function obj:SetObject(model)
                        if current and current.Parent then current:Destroy() end
                        current = model
                        if model then model.Parent = vp end
                    end
                    function obj:GetObject() return current end
                    function obj:SetCameraCFrame(cf) cam.CFrame = cf end
                    function obj:SetFieldOfView(f) cam.FieldOfView = f end
                    return obj
                end

                -- Big read-out card: a small caption on top with a large value
                -- directly below it. Self-contained so callers just call :Set().
                function G:AddStat(o)
                    o = o or {}
                    local h = o.Height or 74
                    local r = row(h, o.Name)
                    local card = New("Frame", {
                        Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Parent = r,
                    }, { Corner(12) })
                    glassPanel(card, 12)
                    Label({ Text = string.upper(o.Name or ""), Font = Theme.Font, TextSize = 14, TextColor3 = Theme.TextDisabled,
                        Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 10),
                        TextXAlignment = Enum.TextXAlignment.Center, Parent = card })
                    -- The value fills whatever height the card has left, so the
                    -- card can be made as short as the label + text need.
                    local valueLbl = Label({ Text = tostring(o.Default or "0"), Font = Theme.FontBold,
                        TextSize = o.ValueSize or 32, TextColor3 = o.ValueColor or Theme.Text,
                        Size = UDim2.new(1, 0, 1, -26), Position = UDim2.fromOffset(0, 24),
                        TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, Parent = card })
                    local suffix = o.Suffix or ""
                    local obj = {}
                    function obj:Set(v) valueLbl.Text = tostring(v) .. suffix end
                    function obj:Get() return valueLbl.Text end
                    obj.Label = valueLbl
                    return obj
                end

                -- A row of live read-outs sharing one card: an icon + caption over
                -- a big value per segment, split by hairline dividers, so a set of
                -- stats reads as one organised instrument panel. Returns an array
                -- whose entries expose :Set(v) / :Get() just like AddStat.
                function G:AddStatStrip(o)
                    o = o or {}
                    local items = o.Items or {}
                    local n = #items
                    if n == 0 then return {} end
                    local h = o.Height or 84
                    local r = row(h, o.Name)
                    local card = New("Frame", {
                        Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Parent = r,
                    }, { Corner(14) })
                    glassPanel(card, 14)
                    -- Accent hairline across the top of the card.
                    New("Frame", {
                        Size = UDim2.new(1, -28, 0, 2), Position = UDim2.fromOffset(14, 0),
                        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.25, BorderSizePixel = 0, Parent = card,
                    }, { Corner(100) })
                    local out = {}
                    for i, cfg in ipairs(items) do
                        local col = New("Frame", {
                            Size = UDim2.new(1 / n, 0, 1, 0), Position = UDim2.new((i - 1) / n, 0, 0, 0),
                            BackgroundTransparency = 1, Parent = card,
                        })
                        if cfg.Icon then
                            Icon(cfg.Icon, 16, Theme.Accent, {
                                AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10),
                                ImageTransparency = 0.15, Parent = col })
                        end
                        local capTop = cfg.Icon and 30 or 12
                        Label({ Text = string.upper(cfg.Name or ""), Font = Theme.FontBold, TextSize = 12,
                            TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, 0, 0, 14),
                            Position = UDim2.fromOffset(0, capTop), TextXAlignment = Enum.TextXAlignment.Center, Parent = col })
                        local valueLbl = Label({ Text = tostring(cfg.Default or "0"), Font = Theme.FontBold,
                            TextSize = cfg.ValueSize or 28, TextColor3 = Theme.Text,
                            Size = UDim2.new(1, 0, 0, cfg.ValueSize or 30), Position = UDim2.fromOffset(0, capTop + 18),
                            TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Top, Parent = col })
                        themedGradient({ Rotation = 0, Parent = valueLbl }, function()
                            local a = Theme.Accent
                            return ColorSequence.new({
                                ColorSequenceKeypoint.new(0.0, Color3.new(1, 1, 1)),
                                ColorSequenceKeypoint.new(1.0, a),
                            })
                        end)
                        -- Small underline that anchors each segment's value.
                        New("Frame", {
                            Size = UDim2.fromOffset(26, 2), AnchorPoint = Vector2.new(0.5, 0),
                            Position = UDim2.new(0.5, 0, 1, -10), BackgroundColor3 = Theme.Accent,
                            BackgroundTransparency = 0.5, BorderSizePixel = 0, Parent = col,
                        }, { Corner(100) })
                        local suffix = cfg.Suffix or ""
                        local obj = {}
                        function obj:Set(v) valueLbl.Text = tostring(v) .. suffix end
                        function obj:Get() return valueLbl.Text end
                        obj.Label = valueLbl
                        out[i] = obj
                        if i < n then
                            New("Frame", {
                                Size = UDim2.new(0, 1, 1, -30), AnchorPoint = Vector2.new(0.5, 0.5),
                                Position = UDim2.new(i / n, 0, 0.5, 0), BackgroundColor3 = Theme.Border,
                                BackgroundTransparency = 0.6, BorderSizePixel = 0, Parent = card,
                            })
                        end
                    end
                    return out
                end

                -- Cosmetic ECG "lifeline": a dark monitor screen with a glowing
                -- pulse trace. A bright sweep travels along it so it reads as a
                -- live heartbeat (no numbers involved).
                function G:AddLifeline(o)
                    o = o or {}
                    local h = o.Height or 100
                    local r = row(h, o.Name)
                    local screen = New("Frame", {
                        Size = UDim2.fromScale(1, 1), BorderSizePixel = 0,
                        ClipsDescendants = true, Parent = r,
                    }, { Corner(12) })
                    glassPanel(screen, 12)
                    buildLifeline(screen, COL_W - 24, h, o)
                end

                -- Vertical slider primitive (value box on top, track in the middle,
                -- caption underneath). Positioned by the caller so several can sit
                -- side by side inside one horizontal list.
                local function buildVSlider(parent, o)
                    o = o or {}
                    local min, max = o.Min or 0, o.Max or 100
                    local val = math.clamp(o.Default or min, min, max)
                    local suffix = o.Suffix or ""
                    local w = o.Width or 92
                    local h = o.Height or 176
                    -- When a circle toggle is requested it sits on top of the column,
                    -- so everything below it is nudged down by `topPad`.
                    local tog = o.Toggle
                    local topPad = tog and 42 or 0
                    -- Optional rounded "bubble" wrapper: the column gains a panel
                    -- behind it whose border joins the shared pulse loop, plus a
                    -- small pop-in scale animation.
                    local isBubble = o.Bubble
                    local bx, by = isBubble and 14 or 0, isBubble and 12 or 0
                    local col = New("Frame", {
                        Size = UDim2.fromOffset(w + bx * 2, h + topPad + by * 2),
                        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = isBubble and 0.40 or 1,
                        LayoutOrder = o.Order or 0, Parent = parent,
                    }, isBubble and { Corner(14) } or nil)
                    local root = col
                    if isBubble then
                        -- Same dark liquid-glass sheet as the tab rail bubble,
                        -- finished with an accent hairline along the top.
                        local bStroke = Stroke(Theme.Border, 0.85)
                        bStroke.Parent = col
                        glassSheen(col, 14, 118)
                        New("Frame", {
                            Size = UDim2.new(1, -28, 0, 2), Position = UDim2.fromOffset(14, 0),
                            BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.25, BorderSizePixel = 0, Parent = col,
                        }, { Corner(100) })
                        local scale = New("UIScale", { Scale = 0.85, Parent = col })
                        Tween(scale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                        root = New("Frame", {
                            Size = UDim2.fromOffset(w, h + topPad), Position = UDim2.fromOffset(bx, by),
                            BackgroundTransparency = 1, Parent = col,
                        })
                    end
                    local box = New("Frame", {
                        Size = UDim2.fromOffset(w, 20), Position = UDim2.fromOffset(0, topPad),
                        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.85, Parent = root,
                    }, { Corner(12), Stroke(Theme.Accent, 0.55) })
                    themedGradient({ Rotation = 90, Parent = box }, function()
                        return ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.2)),
                            ColorSequenceKeypoint.new(1, Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.55)),
                        })
                    end)
                    local vt = Label({ Text = "", TextSize = 14, Font = Theme.FontBold, TextColor3 = Theme.Text,
                        TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = box })
                    local trackH = h - 20 - 22
                    local track = New("TextButton", {
                        Size = UDim2.fromOffset(8, trackH), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, topPad + 26),
                        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40,
                        AutoButtonColor = false, Text = "", Parent = root,
                    }, { Corner(100) })
                    -- Accent fill that rises with the value.
                    local fill = New("Frame", {
                        Size = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0),
                        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = track,
                    }, { Corner(100) })
                    themedGradient({ Rotation = 90, Parent = fill }, function()
                        return ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.35)),
                            ColorSequenceKeypoint.new(1, Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.35)),
                        })
                    end)
                    -- Chunky glowing knob with a bright core.
                    local knob = New("Frame", {
                        Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, 0),
                        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = track,
                    }, { Corner(100) })
                    local knobRing = Stroke(Theme.Accent, 0.1)
                    knobRing.Thickness = 2
                    knobRing.Parent = knob
                    makeGlow(knobRing)
                    table.insert(boxPulses, knobRing)
                    New("Frame", {
                        Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                        BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.15, BorderSizePixel = 0, Parent = knob,
                    }, { Corner(100) })
                    Label({ Text = string.upper(o.Name or ""), TextSize = 12, TextColor3 = Theme.TextDisabled,
                        Size = UDim2.fromOffset(w, 16), Position = UDim2.new(0, 0, 1, -16),
                        TextXAlignment = Enum.TextXAlignment.Center, Parent = root })
                    local obj = {}
                    function obj:Set(v, instant)
                        v = math.clamp(v, min, max)
                        if not o.Decimals then v = math.floor(v + 0.5) else v = math.floor(v * 10 ^ o.Decimals + .5) / 10 ^ o.Decimals end
                        val = v
                        local p = (max > min) and (v - min) / (max - min) or 0
                        local t = instant and 0 or .1
                        Tween(fill, t, { Size = UDim2.new(1, 0, p, 0) })
                        Tween(knob, t, { Position = UDim2.new(0.5, 0, 1 - p, 0) })
                        vt.Text = tostring(v) .. suffix
                        flag(o.Flag, v)
                        if o.Callback then task.spawn(o.Callback, v) end
                    end
                    function obj:Get() return val end
                    local function update(y)
                        local p = 1 - math.clamp((y - track.AbsolutePosition.Y) / track.AbsoluteSize.Y, 0, 1)
                        obj:Set(min + (max - min) * p)
                    end
                    track.InputBegan:Connect(function(i)
                        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                            activePointer = function(p) update(p.Y) end
                            update(i.Position.Y)
                        end
                    end)
                    obj:Set(val, true)
                    reg(o.Flag, obj)

                    -- Optional circular toggle that rests on top of this slider column.
                    -- A round button with the crown glyph; lights up in the accent colour
                    -- when the flag is enabled.
                    if tog then
                        local tStroke = Stroke()
                        local tBtn = New("TextButton", {
                            Size = UDim2.fromOffset(32, 32), AnchorPoint = Vector2.new(0.5, 0),
                            Position = UDim2.new(0.5, 0, 0, 0),
                            BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40,
                            AutoButtonColor = false, Text = "", Parent = root,
                        }, { Corner(100), tStroke })
                        local tIcon = Icon(Icons.crown, 16, Theme.TextDisabled, {
                            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = tBtn })
                        local tState = tog.Default or false
                        local tObj = {}
                        function tObj:Set(v)
                            tState = v
                            Tween(tBtn, .3, { BackgroundColor3 = v and Theme.Accent or Theme.WindowBg,
                                BackgroundTransparency = v and 0.78 or 0.40 }, Enum.EasingStyle.Quint)
                            Tween(tIcon, .3, { ImageColor3 = v and Theme.Text or Theme.TextDisabled }, Enum.EasingStyle.Quint)
                            Tween(tStroke, .3, { Color = v and Theme.Accent or Theme.Border, Transparency = v and 0.5 or 0.85 })
                            flag(tog.Flag, v)
                            if tog.Callback then task.spawn(tog.Callback, v) end
                        end
                        function tObj:Get() return tState end
                        if tState then
                            tBtn.BackgroundColor3 = Theme.Accent
                            tBtn.BackgroundTransparency = 0.78
                            tIcon.ImageColor3 = Theme.Text
                            tStroke.Color = Theme.Accent; tStroke.Transparency = 0.5
                        end
                        tBtn.MouseButton1Click:Connect(function()
                            local nv = not tState
                            tObj:Set(nv)
                            if nv and Window.Notify and tog.Notify ~= false then
                                Window:Notify(tog.Name or o.Name or "", "Enabled")
                            end
                        end)
                        flag(tog.Flag, tState)
                        reg(tog.Flag, tObj)
                        obj.Toggle = tObj
                    end
                    return obj
                end

                -- One row holding several vertical sliders next to each other.
                function G:AddVerticalSliders(o)
                    o = o or {}
                    local list = o.List or {}
                    local h = o.Height or 176
                    -- Sliders carrying a circle toggle need extra room above the track,
                    -- and bubbled columns add a little padding on every side.
                    local pad, bubble = 0, 0
                    for _, cfg in ipairs(list) do
                        if cfg.Toggle then pad = 42 end
                        if cfg.Bubble then bubble = 24 end
                    end
                    local r = row(h + pad + bubble, o.Name)
                    local holder = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = r }, {
                        New("UIListLayout", {
                            FillDirection = Enum.FillDirection.Horizontal,
                            HorizontalAlignment = Enum.HorizontalAlignment.Center,
                            VerticalAlignment = Enum.VerticalAlignment.Center,
                            SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, o.Gap or 24),
                        }),
                    })
                    local out = {}
                    for i, cfg in ipairs(list) do
                        cfg.Height = cfg.Height or h
                        cfg.Order = cfg.Order or i
                        out[i] = buildVSlider(holder, cfg)
                    end
                    return out
                end

                -- Single vertical slider on its own row.
                function G:AddVerticalSlider(o)
                    o = o or {}
                    local r = row((o.Height or 176) + (o.Toggle and 42 or 0), o.Name)
                    return buildVSlider(r, o)
                end

                -- Hero "now playing" widget: a spinning tape reel plus the current
                -- track title and a little equaliser. `o` may supply IsPlaying()
                -- -> bool and Title() -> string so it reacts to the music state.
                function G:AddReel(o)
                    o = o or {}
                    local h = o.Height or 118
                    local r = row(h, o.Name)
                    local holder = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = r })

                    local d = h - 20
                    -- Round reel disc.
                    local disc = New("Frame", {
                        Size = UDim2.fromOffset(d, d), AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = Theme.WindowBg,
                        BackgroundTransparency = 0.40, BorderSizePixel = 0, ClipsDescendants = true, Parent = holder,
                    }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
                    themedGradient({ Rotation = 120, Parent = disc }, function()
                        return ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.20)),
                            ColorSequenceKeypoint.new(1, Theme.WindowBg:Lerp(Color3.new(0, 0, 0), 0.20)),
                        })
                    end)
                    -- Accent ring (also joins the shared glow-pulse loop).
                    local ring = Stroke(Theme.Accent, 0.10)
                    ring.Thickness = 2
                    ring.Parent = disc
                    makeGlow(ring)
                    table.insert(boxPulses, ring)

                    -- Rotating part: three spokes and a hub, spun around the centre.
                    local rotor = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = disc })
                    for i = 0, 2 do
                        New("Frame", {
                            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                            Size = UDim2.fromOffset(math.floor(d * 0.72), 4), Rotation = i * 60,
                            BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.30, BorderSizePixel = 0, Parent = rotor,
                        }, { Corner(2) })
                    end
                    New("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.fromOffset(math.floor(d * 0.26), math.floor(d * 0.26)),
                        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = rotor,
                    }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })

                    -- Right-hand readout: caption, track title and equaliser.
                    local info = New("Frame", {
                        Size = UDim2.new(1, -(d + 16), 1, 0), Position = UDim2.fromOffset(d + 16, 0),
                        BackgroundTransparency = 1, Parent = holder,
                    })
                    Label({ Text = o.Caption or "NOW PLAYING", TextColor3 = Theme.TextDisabled, TextSize = 13,
                        Font = Theme.FontBold, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 8), Parent = info })
                    local titleLbl = Label({ Text = o.EmptyText or "Nothing selected", TextColor3 = Theme.Accent,
                        TextSize = Theme.TextSize + 2, Font = Theme.FontBold,
                        Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 26),
                        TextTruncate = Enum.TextTruncate.AtEnd, Parent = info })
                    local eq = New("Frame", { Size = UDim2.fromOffset(76, 24), Position = UDim2.fromOffset(0, 56),
                        BackgroundTransparency = 1, Parent = info }, {
                        New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal,
                            VerticalAlignment = Enum.VerticalAlignment.Bottom, SortOrder = Enum.SortOrder.LayoutOrder,
                            Padding = UDim.new(0, 5) }) })
                    local bars = {}
                    for i = 1, 7 do
                        bars[i] = New("Frame", { Size = UDim2.new(0, 6, 0, 4), LayoutOrder = i,
                            BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.20,
                            BorderSizePixel = 0, Parent = eq }, { Corner(2) })
                    end

                    task.spawn(function()
                        local angle, t = 0, 0
                        while rotor.Parent do
                            if isShown(disc) then
                                local dt = task.wait(0.03)
                                local playing = o.IsPlaying and o.IsPlaying() or false
                                t += dt
                                angle = (angle + (playing and (o.SpinSpeed or 190) or (o.IdleSpeed or 28)) * dt) % 360
                                rotor.Rotation = angle
                                for i, bar in ipairs(bars) do
                                    local target = playing and (5 + math.abs(math.sin(t * 9 + i * 0.85)) * 22) or 3
                                    bar.Size = UDim2.new(0, 6, 0, target)
                                end
                            else
                                task.wait(0.3)
                            end
                        end
                    end)
                    task.spawn(function()
                        local last
                        while titleLbl.Parent do
                            if isShown(disc) then
                                local txt = (o.Title and o.Title()) or ""
                                if txt ~= last then
                                    last = txt
                                    titleLbl.Text = (txt ~= "" and txt or (o.EmptyText or "Nothing selected"))
                                end
                                task.wait(0.15)
                            else
                                task.wait(0.3)
                            end
                        end
                    end)
                    return disc
                end

                -- Animation showcase: a wide glass card that reads out the worn
                -- animation and drives a flowing "motion" meter (a row of accent
                -- bars that travel) while it plays. A distinct, non-circular
                -- stand-in for the music reel, used by the animation studio.
                function G:AddMotion(o)
                    o = o or {}
                    local h = o.Height or 112
                    local r = row(h, o.Name)
                    local card = New("Frame", {
                        Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, ClipsDescendants = true, Parent = r,
                    }, { Corner(14) })
                    glassPanel(card, 14)
                    New("Frame", {
                        Size = UDim2.new(1, -28, 0, 2), Position = UDim2.fromOffset(14, 0),
                        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.25, BorderSizePixel = 0, Parent = card,
                    }, { Corner(100) })
                    Label({ Text = o.Caption or "NOW PLAYING", TextColor3 = Theme.TextDisabled, TextSize = 13,
                        Font = Theme.FontBold, Size = UDim2.new(1, -28, 0, 16), Position = UDim2.fromOffset(14, 12),
                        TextXAlignment = Enum.TextXAlignment.Left, Parent = card })
                    local titleLbl = Label({ Text = o.EmptyText or "Nothing selected", TextColor3 = Theme.Accent,
                        TextSize = Theme.TextSize + 3, Font = Theme.FontBold,
                        Size = UDim2.new(1, -28, 0, 26), Position = UDim2.fromOffset(14, 32),
                        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card })
                    themedGradient({ Rotation = 0, Parent = titleLbl }, function()
                        local a = Theme.Accent
                        return ColorSequence.new({
                            ColorSequenceKeypoint.new(0.0, Color3.new(1, 1, 1)),
                            ColorSequenceKeypoint.new(1.0, a),
                        })
                    end)
                    -- Flowing "motion" meter along the foot of the card.
                    local meter = New("Frame", { Size = UDim2.new(1, -28, 0, 22), Position = UDim2.new(0, 14, 1, -30),
                        BackgroundTransparency = 1, Parent = card }, {
                        New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal,
                            VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
                            Padding = UDim.new(0, 4) }) })
                    local bars = {}
                    for i = 1, 16 do
                        bars[i] = New("Frame", { Size = UDim2.new(0, 6, 0, 4), LayoutOrder = i,
                            BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.35, BorderSizePixel = 0, Parent = meter },
                            { Corner(2) })
                    end
                    task.spawn(function()
                        local t = 0
                        while card.Parent do
                            if isShown(card) then
                                local dt = task.wait(0.05)
                                local playing = o.IsPlaying and o.IsPlaying() or false
                                t += dt * (playing and 1 or 0.28)
                                for i, bar in ipairs(bars) do
                                    local wave = (math.sin(t * 5 - i * 0.6) + 1) * 0.5
                                    bar.Size = UDim2.new(0, 6, 0, 4 + wave * (playing and 16 or 5))
                                    bar.BackgroundTransparency = 0.6 - wave * 0.5
                                end
                            else
                                task.wait(0.3)
                            end
                        end
                    end)
                    task.spawn(function()
                        local last
                        while titleLbl.Parent do
                            if isShown(card) then
                                local txt = (o.Title and o.Title()) or ""
                                if txt ~= last then
                                    last = txt
                                    titleLbl.Text = (txt ~= "" and txt or (o.EmptyText or "Nothing selected"))
                                end
                                task.wait(0.15)
                            else
                                task.wait(0.3)
                            end
                        end
                    end)
                    return card
                end

                return G
            end

            -- Standard column group.
            function Sub:AddGroup(gname, gicon, side, height)
                local col = (side == "Right") and Sub.Right or Sub.Left
                -- Groups never scroll: each panel is exactly as tall as the
                -- content inside it, so panels stack tightly with no empty gaps.
                -- (`height` is kept for call-site compatibility but ignored.)
                local holder = New("Frame", {
                    Size = UDim2.fromOffset(COL_W, 0), BackgroundTransparency = 1,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    LayoutOrder = #col:GetChildren(), Parent = col,
                })
                return buildGroup(holder, gname, gicon, COL_W)
            end

            -- Name-less (or titled) panel that spans BOTH columns. Its height fits
            -- its content automatically, so it is used for wide boards such as the
            -- full-width "Global Chat". The columns below simply keep their place.
            function Sub:AddWide(gname, gicon)
                local holder = New("Frame", {
                    Size = UDim2.new(1, 0, 0, 0), Position = UDim2.fromOffset(0, fullH),
                    AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
                    ZIndex = 3, Parent = page,
                })
                return buildGroup(holder, gname, gicon, CONTENT_W)
            end

            -- Name-less panel that spans BOTH columns. Built as a rich identity
            -- header: a huge avatar bubble on the left edge, the display name
            -- (bold), the @username and the game-id bubble stacked next to it,
            -- and a live player-count bubble pinned to the right edge.
            function Sub:AddHeader(o)
                o = o or {}
                local H = o.Height or 96
                local holder = New("Frame", {
                    Size = UDim2.fromOffset(CONTENT_W, H), Position = UDim2.fromOffset(0, fullH),
                    BackgroundTransparency = 1, ZIndex = 3, Parent = page,
                })
                fullH += H + 8
                Sub.Left.Position  = UDim2.fromOffset(0, fullH)
                Sub.Right.Position = UDim2.fromOffset(COL_W + 8, fullH)
                local ch = math.max(0, 377 - fullH)
                Sub.Left.Size  = UDim2.fromOffset(COL_W, ch)
                Sub.Right.Size = UDim2.fromOffset(COL_W, ch)
                -- A header pushes both columns down, so the rail reflow must keep
                -- this vertical offset when it widens the columns.
                Sub._colY = fullH

                local headStroke = Stroke(Theme.Border, 0.85)
                local box = New("Frame", {
                    Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.WindowBg,
                    BackgroundTransparency = 0.40, BorderSizePixel = 0, Parent = holder,
                }, { Corner(16), headStroke })
                makeGlow(headStroke)
                table.insert(boxPulses, headStroke)
                glassSheen(box, 16, 118)

                local pad = 10
                local avSize = H - pad * 2

                -- Huge profile picture bubble on the very left edge. It wears a
                -- red ring whose bright highlight keeps spinning around the
                -- picture, so the avatar reads as alive.
                local avStroke = Stroke(Theme.Accent, 0.25)
                avStroke.Thickness = 2
                local avBubble = New("Frame", {
                    Size = UDim2.fromOffset(avSize, avSize), Position = UDim2.fromOffset(pad, pad),
                    BackgroundColor3 = Theme.Button, Parent = box,
                }, { Corner(100), avStroke })
                -- The ring's gradient has to be rebuilt on every theme change
                -- (a plain UIGradient keeps its creation colour, so the ring
                -- stayed crimson after switching themes).
                local function avRingColors()
                    local a = Theme.Accent
                    return ColorSequence.new({
                        ColorSequenceKeypoint.new(0.00, a),
                        ColorSequenceKeypoint.new(0.18, a:Lerp(Color3.new(1, 1, 1), 0.85)),
                        ColorSequenceKeypoint.new(0.36, a),
                        ColorSequenceKeypoint.new(1.00, a),
                    })
                end
                local avRing = themedGradient({
                    Rotation = 0,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0.00, 0.5),
                        NumberSequenceKeypoint.new(0.18, 0.0),
                        NumberSequenceKeypoint.new(0.36, 0.5),
                        NumberSequenceKeypoint.new(1.00, 0.5),
                    }),
                    Parent = avStroke,
                }, avRingColors)
                local avImg = New("ImageLabel", {
                    Size = UDim2.new(1, -8, 1, -8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                    BackgroundColor3 = Theme.FrameActive, Image = o.Avatar or "", Parent = avBubble,
                }, { Corner(100) })

                -- Crown that only shows while the picture is spinning.
                local avCrown = New("ImageLabel", {
                    Size = UDim2.fromOffset(avSize * 0.6, avSize * 0.6), AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromOffset(pad + avSize * 0.5, pad + avSize * 0.5), ScaleType = Enum.ScaleType.Fit,
                    BackgroundTransparency = 1, Image = Icons.crown, ImageColor3 = Theme.Accent,
                    ImageTransparency = 1, ZIndex = 6, Parent = box,
                })

                -- Tap the picture: pop the crown in and spin the bubble (picture
                -- + ring) for a full second, then settle back upright.
                local spinning = false
                local function spinAvatar()
                    if spinning then return end
                    spinning = true
                    avCrown.Size = UDim2.fromOffset(avSize * 0.4, avSize * 0.4)
                    Tween(avCrown, 0.22, { ImageTransparency = 0, Size = UDim2.fromOffset(avSize * 0.6, avSize * 0.6) },
                        Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    task.spawn(function()
                        local start, last, speed = os.clock(), os.clock(), 900
                        while avBubble.Parent and (os.clock() - start) < 1 do
                            local now = os.clock()
                            avBubble.Rotation = (avBubble.Rotation + speed * (now - last)) % 360
                            last = now
                            task.wait()
                        end
                        -- land on the nearest full turn so the picture settles upright
                        Tween(avBubble, 0.25, { Rotation = (avBubble.Rotation > 180) and 360 or 0 }, Enum.EasingStyle.Quint)
                        Tween(avCrown, 0.25, { ImageTransparency = 1 }, Enum.EasingStyle.Quint)
                        task.delay(0.28, function() avBubble.Rotation = 0 end)
                        spinning = false
                    end)
                end

                local avClick = New("TextButton", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
                    AutoButtonColor = false, ZIndex = 5, Parent = avBubble,
                })
                avClick.InputBegan:Connect(function(input)
                    local it = input.UserInputType
                    if it == Enum.UserInputType.MouseButton1 or it == Enum.UserInputType.Touch then
                        spinAvatar()
                        toggleRailLayout()
                    end
                end)

                task.spawn(function()
                    local ok, img = pcall(function()
                        return Players:GetUserThumbnailAsync(o.UserId or LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                    end)
                    if ok and img then avImg.Image = img end
                end)

                -- Live player-count bubble on the right edge.
                local pcW = 132
                local pcBubble = New("Frame", {
                    Size = UDim2.fromOffset(pcW, avSize), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -pad, 0, pad),
                    BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, Parent = box,
                }, { Corner(14), Stroke(Theme.Border, 0.85) })
                Label({ Text = "PLAYERS", Font = Theme.Font, TextSize = 12, TextColor3 = Theme.TextDisabled,
                    Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 10),
                    TextXAlignment = Enum.TextXAlignment.Center, Parent = pcBubble })
                local pcValue = Label({ Text = "0", Font = Theme.FontBold, TextSize = 30, TextColor3 = Theme.Accent,
                    Size = UDim2.new(1, 0, 0, 34), Position = UDim2.new(0, 0, 0, 26),
                    TextXAlignment = Enum.TextXAlignment.Center, Parent = pcBubble })

                -- Display name (bold/blocky) + @username + game-id bubble.
                local textX = pad + avSize + 14
                -- When the stat graph is requested it takes the middle strip, so the
                -- name/username block is narrowed to leave room for it.
                local graphOn = o.StatGraph or o.Lifeline
                local textW = graphOn and 150 or (CONTENT_W - textX - pcW - 24)
                local nameLbl = Label({ Text = o.DisplayName or LocalPlayer.DisplayName, Font = Theme.FontBold, TextSize = 26,
                    TextColor3 = Theme.Text, Size = UDim2.new(0, textW, 0, 30), TextTruncate = Enum.TextTruncate.AtEnd,
                    Position = UDim2.fromOffset(textX, pad + 2), Parent = box })
                -- Gradient sheen + thin outline so the name pops off the panel.
                themedGradient({ Rotation = 0, Parent = nameLbl }, function()
                    local a = Theme.Accent
                    return ColorSequence.new({
                        ColorSequenceKeypoint.new(0.00, Color3.new(1, 1, 1)),
                        ColorSequenceKeypoint.new(0.45, a:Lerp(Color3.new(1, 1, 1), 0.45)),
                        ColorSequenceKeypoint.new(1.00, a:Lerp(Color3.new(1, 1, 1), 0.12)),
                    })
                end)
                New("UIStroke", { Color = Theme.Accent, Transparency = 0.55, Thickness = 1, Parent = nameLbl })
                -- The @username rides in a little rounded chip under the name.
                local userChip = New("Frame", {
                    Position = UDim2.fromOffset(textX, pad + 38), AutomaticSize = Enum.AutomaticSize.X,
                    Size = UDim2.fromOffset(0, 18), BackgroundColor3 = Theme.WindowBg,
                    BackgroundTransparency = 0.40, BorderSizePixel = 0, Parent = box,
                }, {
                    Corner(9),
                    New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
                })
                Label({ Text = "@" .. (o.Username or LocalPlayer.Name), Font = Theme.Font, TextSize = 13,
                    TextColor3 = Theme.TextDisabled, Size = UDim2.fromOffset(0, 18), AutomaticSize = Enum.AutomaticSize.X,
                    Parent = userChip })
                local idBubble = New("Frame", {
                    Size = UDim2.fromOffset(132, 22), Position = UDim2.fromOffset(textX, pad + 58),
                    BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, Parent = box,
                }, { Corner(11), Stroke(Theme.Border, 0.85) })
                Label({ Text = "ID  " .. tostring(o.GameId or LocalPlayer.UserId), Font = Theme.Font, TextSize = 12,
                    TextColor3 = Theme.TextDisabled, Size = UDim2.fromScale(1, 1),
                    TextXAlignment = Enum.TextXAlignment.Center, Parent = idBubble })

                -- Optional live monitor sitting between the identity block and the
                -- player-count bubble. With Lifeline set it draws the cosmetic ECG
                -- heartbeat (the header's original look); with StatGraph it draws the
                -- FPS / ping read-out. Its width spans the leftover space, so it grows
                -- when the rail is at the top and the page widens (rebuilt at the new
                -- width on every rail change).
                if graphOn then
                    local lifeX = textX + textW + 14
                    local lifeStroke = Stroke(Theme.Border, 0.85)
                    local wantLife = o.Lifeline ~= nil and o.Lifeline ~= false
                    local lifeBubble = New("Frame", {
                        Position = UDim2.fromOffset(lifeX, pad),
                        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, Parent = box,
                    }, { Corner(14), lifeStroke })
                    local function sizeLife(colW)
                        local lifeW = math.max((colW * 2 + 8) - (lifeX + pad + pcW + 14), 90)
                        lifeBubble.Size = UDim2.fromOffset(lifeW, avSize)
                        -- Rebuild the content so it fills the new width; the previous
                        -- screen's sampling loop ends once it is destroyed.
                        local old = lifeBubble:FindFirstChild("Lifeline") or lifeBubble:FindFirstChild("StatGraph")
                        if old then old:Destroy() end
                        local graph = New("Frame", {
                            Name = wantLife and "Lifeline" or "StatGraph", Size = UDim2.new(1, -16, 1, -16),
                            Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, ClipsDescendants = true, Parent = lifeBubble,
                        })
                        if wantLife then
                            buildLifeline(graph, lifeW - 16, avSize - 16, { Padding = 10 })
                        else
                            buildStatGraph(graph, lifeW - 16, avSize - 16, { Padding = 8, Points = 40 })
                        end
                    end
                    sizeLife(COL_W)
                    Sub._headers = Sub._headers or {}
                    table.insert(Sub._headers, { holder = holder, sizeLife = sizeLife })
                end

                local function refresh()
                    local n = 0
                    for _ in ipairs(Players:GetPlayers()) do n += 1 end
                    pcValue.Text = tostring(n)
                end
                refresh()
                Players.PlayerAdded:Connect(refresh)
                Players.PlayerRemoving:Connect(refresh)
                return { Frame = box, Avatar = avImg, SetPlayerCount = refresh }
            end

            -- Full-width "Player Search" board. A search field sits at the top and
            -- a live, scrollable roster of the whole server fills the rest of the
            -- panel. Every row carries the player's avatar, display name, studs,
            -- a spectate / teleport / favourite action set and a health bar.
            -- The host feeds it through callbacks (GetPlayers / GetStats /
            -- OnSpectate / OnTeleport / OnFavourite) so the library stays
            -- game-agnostic; favourites (pinning) are owned here.
            function Sub:AddPlayerSearch(o)
                o = o or {}
                local pad = 12
                local H = o.Height or 377

                -- Full-width holder that pushes the (unused) columns below it,
                -- exactly like AddHeader does. Its width tracks the page so the
                -- rail flip needs no extra reflow bookkeeping.
                local holder = New("Frame", {
                    Size = UDim2.new(1, 0, 0, H), Position = UDim2.fromOffset(0, fullH),
                    BackgroundTransparency = 1, ZIndex = 3, Parent = page,
                })
                fullH += H + 8
                Sub.Left.Position  = UDim2.fromOffset(0, fullH)
                Sub.Right.Position = UDim2.fromOffset(COL_W + 8, fullH)
                local ch = math.max(0, 377 - fullH)
                Sub.Left.Size  = UDim2.fromOffset(COL_W, ch)
                Sub.Right.Size = UDim2.fromOffset(COL_W, ch)
                Sub._colY = fullH

                local boardStroke = Stroke(Theme.Border, 0.85)
                local box = New("Frame", {
                    Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.WindowBg,
                    BackgroundTransparency = 0.40, BorderSizePixel = 0, Parent = holder,
                }, { Corner(16), boardStroke })
                makeGlow(boardStroke)
                table.insert(boxPulses, boardStroke)
                glassSheen(box, 16, 118)

                Label({ Text = string.upper(o.Title or "PLAYER SEARCH"), Font = Theme.FontBold, TextSize = 15,
                    TextColor3 = Theme.Text, TextTransparency = 0.2,
                    Size = UDim2.new(1, -pad * 2, 0, 16), Position = UDim2.fromOffset(pad, 7), Parent = box })
                local countLabel = Label({ Text = "0 ONLINE", Font = Theme.Font, TextSize = 12, TextColor3 = Theme.Accent,
                    Size = UDim2.new(1, -pad * 2, 0, 16), Position = UDim2.fromOffset(pad, 8),
                    TextXAlignment = Enum.TextXAlignment.Right, Parent = box })

                -- ---------- search field ----------
                local searchH = 44
                local barStroke = Stroke(Theme.Border, 0.85)
                local searchBar = New("Frame", {
                    Size = UDim2.new(1, -pad * 2, 0, searchH), Position = UDim2.fromOffset(pad, 30),
                    BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.40, BorderSizePixel = 0, Parent = box,
                }, { Corner(12), barStroke })
                -- Drawn magnifier glyph (no asset dependency).
                local mag = New("Frame", { Size = UDim2.fromOffset(searchH, searchH), BackgroundTransparency = 1, Parent = searchBar })
                local magRing = New("Frame", { Size = UDim2.fromOffset(15, 15), AnchorPoint = Vector2.new(.5, .5),
                    Position = UDim2.fromOffset(searchH * 0.5, searchH * 0.5 - 2), BackgroundTransparency = 1, Parent = mag },
                    { Corner(100), Stroke(Theme.TextDisabled, 0.2) })
                do local s = magRing:FindFirstChildOfClass("UIStroke"); if s then s.Thickness = 2 end end
                New("Frame", { Size = UDim2.fromOffset(8, 2), AnchorPoint = Vector2.new(.5, .5), Rotation = 45,
                    Position = UDim2.fromOffset(searchH * 0.5 + 8, searchH * 0.5 + 7), BackgroundColor3 = Theme.TextDisabled,
                    BackgroundTransparency = 0.2, BorderSizePixel = 0, Parent = mag }, { Corner(100) })
                local input = New("TextBox", {
                    Size = UDim2.new(1, -(searchH + 10), 1, -8), Position = UDim2.fromOffset(searchH + 2, 4),
                    BackgroundTransparency = 1, Font = Theme.Font, TextSize = 16, TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Left, Text = "", ClearTextOnFocus = false,
                    PlaceholderText = o.Placeholder or "Search players...", PlaceholderColor3 = Theme.TextDisabled,
                    Parent = searchBar,
                })
                -- ---------- roster ----------
                local listY = 30 + searchH + 10
                local list = New("ScrollingFrame", {
                    Size = UDim2.new(1, -pad * 2, 1, -(listY + pad)), Position = UDim2.fromOffset(pad, listY),
                    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
                    ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = box,
                }, {
                    New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
                })

                local rowH, btnS, gapB, padR = 72, 38, 8, 10
                local avSize = 52
                local hpW, studsW, idW, pingW = 110, 76, 108, 58
                -- Space the right-hand cluster eats, measured from the row edge
                -- (ping bubble, id bubble, studs, star, teleport, eye, health) so
                -- the name can be sized against what is left.
                local clusterR = padR + hpW + gapB + (btnS + gapB) * 3
                local btnR = padR + hpW + gapB          -- right edge of the star (leftmost action button)
                local reserve = clusterR + studsW + gapB + idW + gapB + pingW
                local nameX = 12 + avSize + 12
                local avatarCache = {}
                -- Colour sequence for the avatar ring: a single bright band on top of
                -- the accent, so spinning its gradient looks like a streak chasing
                -- around the profile picture.
                local function ringColors()
                    local a = Theme.Accent
                    return ColorSequence.new({
                        ColorSequenceKeypoint.new(0.00, a),
                        ColorSequenceKeypoint.new(0.18, a:Lerp(Color3.new(1, 1, 1), 0.85)),
                        ColorSequenceKeypoint.new(0.36, a),
                        ColorSequenceKeypoint.new(1.00, a),
                    })
                end

                local pinned, rows, query, ordered = {}, {}, "", {}
                -- Registry of avatar rings driven by the single shared loop below.
                local rings = {}
                -- Pin state can be owned by the host (so favourites persist across
                -- sessions); when o.IsPinned is supplied we defer to it, otherwise
                -- the panel keeps its own set.
                local function isPinned(entry)
                    if o.IsPinned then return o.IsPinned(entry) and true or false end
                    return pinned[entry.UserId or entry.Name] and true or false
                end

                local function drawEye(btn)
                    local ring = New("Frame", { Size = UDim2.fromOffset(19, 12), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.fromScale(.5, .5), BackgroundTransparency = 1, Parent = btn }, { Corner(100), Stroke(Theme.Text, 0.1) })
                    local st = ring:FindFirstChildOfClass("UIStroke"); if st then st.Thickness = 2 end
                    New("Frame", { Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.fromScale(.5, .5), BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Parent = ring }, { Corner(100) })
                end
                local function drawArrow(btn)
                    New("Frame", { Size = UDim2.fromOffset(13, 2), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.fromScale(.5, .5), BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Parent = btn }, { Corner(100) })
                    New("Frame", { Size = UDim2.fromOffset(8, 2), AnchorPoint = Vector2.new(.5, .5), Rotation = 45,
                        Position = UDim2.new(.5, 6, .5, -3), BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Parent = btn }, { Corner(100) })
                    New("Frame", { Size = UDim2.fromOffset(8, 2), AnchorPoint = Vector2.new(.5, .5), Rotation = -45,
                        Position = UDim2.new(.5, 6, .5, 3), BackgroundColor3 = Theme.Text, BorderSizePixel = 0, Parent = btn }, { Corner(100) })
                end
                local function drawStar(btn, color)
                    local fade = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
                    })
                    New("Frame", { Size = UDim2.fromOffset(3, 18), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.fromScale(.5, .5), BackgroundColor3 = color, BorderSizePixel = 0, Parent = btn },
                        { Corner(100), New("UIGradient", { Rotation = 90, Transparency = fade }) })
                    New("Frame", { Size = UDim2.fromOffset(18, 3), AnchorPoint = Vector2.new(.5, .5),
                        Position = UDim2.fromScale(.5, .5), BackgroundColor3 = color, BorderSizePixel = 0, Parent = btn },
                        { Corner(100), New("UIGradient", { Rotation = 0, Transparency = fade }) })
                end
                local function pulse(obj)
                    local sc = obj:FindFirstChildOfClass("UIScale") or New("UIScale", { Scale = 1, Parent = obj })
                    sc.Scale = 0.8
                    -- 5th arg is an EasingDirection, not an EasingStyle. Passing
                    -- Enum.EasingStyle.Out threw here, so every row button errored
                    -- out before its action (spectate / teleport / pin) could run.
                    Tween(sc, 0.2, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                end

                -- ================================================================
                -- Built-in spectate + teleport engine.
                --
                -- The eye / arrow buttons drive these directly: spectating and
                -- teleporting no longer depend on the host script (the old
                -- Interactions -> Spectate / Teleport controls were removed). The
                -- host may still override either action through the OnSpectate /
                -- OnTeleport options, in which case its callback wins.
                -- ================================================================
                local notify = function(text, titleTxt)
                    if Window and Window.Notify then pcall(function() Window:Notify(text, titleTxt) end) end
                end
                local ReplicatedStorage = game:GetService("ReplicatedStorage")

                -- ---------- spectate ----------
                local specTarget, specFollow, specFreezeConn
                local spectate, stopSpectate, showHUD, hideHUD

                local function waitHumanoid(plr, timeout)
                    local t0 = os.clock()
                    while os.clock() - t0 < (timeout or 3) do
                        local char = plr.Character
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        if hum then return hum end
                        task.wait(0.1)
                    end
                    return nil
                end

                -- While spectating, the camera leaves our own character behind.
                -- Roblox can stop locally simulating a character the camera is no
                -- longer near, so it drops straight through platforms -- parking it
                -- (zero its velocity and anchor every part) keeps it standing where
                -- it was, and everything is restored the moment spectating stops.
                local frozenParts = {}
                local function freezeLocal()
                    local char = LocalPlayer.Character
                    if not char then return end
                    for _, part in ipairs(char:GetDescendants()) do
                        if part:IsA("BasePart") and not part.Anchored then
                            frozenParts[#frozenParts + 1] = part
                            part.AssemblyLinearVelocity = Vector3.zero
                            part.AssemblyAngularVelocity = Vector3.zero
                            part.Anchored = true
                        end
                    end
                end
                local function unfreezeLocal()
                    for _, part in ipairs(frozenParts) do
                        if part and part.Parent then part.Anchored = false end
                    end
                    frozenParts = {}
                end

                -- ---------- spectate HUD (Previous / Next / Stop) ----------
                -- Floats over the game while a spectate is active and is hidden the
                -- moment spectating stops. Next / Previous walk the same order the
                -- board shows (pinned first, then display name), so the two stay in
                -- sync.
                local hud
                do
                    hud = New("Frame", {
                        Name = "PlayerSearchHUD", Size = UDim2.fromOffset(280, 46), AnchorPoint = Vector2.new(0.5, 1),
                        Position = UDim2.new(0.5, 0, 1, -30), BackgroundColor3 = Theme.WindowBg,
                        BackgroundTransparency = 0.40, BorderSizePixel = 0, Visible = false, ZIndex = 100,
                        Parent = Window.Gui,
                    }, { Corner(14), Stroke(Theme.Border, 0.85) })
                    New("Frame", {
                        Size = UDim2.new(0, 3, 1, -16), AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 9, 0.5, 0), BackgroundColor3 = Theme.Accent,
                        BorderSizePixel = 0, ZIndex = 101, Parent = hud,
                    }, { Corner(100) })
                    Label({ Text = "SPECTATING", Font = Theme.Font, TextSize = 9, TextColor3 = Theme.TextDisabled,
                        Size = UDim2.new(1, -170, 0, 11), Position = UDim2.fromOffset(18, 9),
                        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 101, Parent = hud })
                    local who = Label({ Text = "-", Font = Theme.FontBold, TextSize = 13, TextColor3 = Theme.Text,
                        Size = UDim2.new(1, -170, 0, 16), Position = UDim2.fromOffset(18, 21),
                        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 101, Parent = hud })

                    local function hudButton(rightOffset, labelText)
                        local b = New("TextButton", {
                            Size = UDim2.fromOffset(44, 28), AnchorPoint = Vector2.new(1, 0.5),
                            Position = UDim2.new(1, -rightOffset, 0.5, 0), BackgroundColor3 = Theme.Accent,
                            BackgroundTransparency = 0.78, AutoButtonColor = false, Text = labelText,
                            Font = Theme.FontBold, TextSize = 11, TextColor3 = Theme.Text, ZIndex = 101, Parent = hud,
                        }, { Corner(100), Stroke(Theme.Accent, 0.6) })
                        b.MouseEnter:Connect(function() Tween(b, .15, { BackgroundTransparency = 0.62 }) end)
                        b.MouseLeave:Connect(function() Tween(b, .15, { BackgroundTransparency = 0.78 }) end)
                        return b
                    end
                    local stopBtn = hudButton(10, "Stop"); stopBtn.TextColor3 = Theme.Text
                    local nextBtn = hudButton(10 + 44 + 5, "Next")
                    local prevBtn = hudButton(10 + (44 + 5) * 2, "Prev")

                    local function bindHud(btn, fn)
                        btn.InputBegan:Connect(function(inp)
                            local t = inp.UserInputType
                            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then fn() end
                        end)
                    end

                    -- Current roster in board order, restricted to players still present.
                    local function orderedPlayers()
                        local out = {}
                        for _, e in ipairs(ordered) do
                            local plr = e.Player or (e.Name and Players:FindFirstChild(e.Name))
                            if plr and plr.Parent and plr ~= LocalPlayer then out[#out + 1] = plr end
                        end
                        if #out == 0 then
                            for _, p in ipairs(Players:GetPlayers()) do
                                if p ~= LocalPlayer then out[#out + 1] = p end
                            end
                        end
                        return out
                    end

                    local function stepSpectate(dir)
                        local roster = orderedPlayers()
                        if #roster == 0 then return end
                        local idx = 0
                        for i, p in ipairs(roster) do if p == specTarget then idx = i break end end
                        local target
                        if idx == 0 then
                            target = (dir > 0) and roster[1] or roster[#roster]
                        else
                            target = roster[((idx - 1 + dir) % #roster) + 1]
                        end
                        if target and target ~= specTarget then spectate(target) end
                    end

                    bindHud(prevBtn, function() stepSpectate(-1) end)
                    bindHud(nextBtn, function() stepSpectate(1) end)
                    bindHud(stopBtn, function() stopSpectate() end)

                    showHUD = function(plr) who.Text = (plr and plr.Name) or "-"; hud.Visible = true end
                    hideHUD = function() hud.Visible = false end
                end

                -- Put the camera back on our own character and clear the follow target.
                stopSpectate = function(silent)
                    specTarget = nil
                    if specFollow then specFollow:Disconnect(); specFollow = nil end
                    if specFreezeConn then specFreezeConn:Disconnect(); specFreezeConn = nil end
                    unfreezeLocal()
                    local cam = workspace.CurrentCamera
                    if cam then
                        local char = LocalPlayer.Character
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        pcall(function()
                            if cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end
                            if hum then cam.CameraSubject = hum end
                        end)
                    end
                    hideHUD()
                    if not silent then notify("Stopped spectating.", "Spectate") end
                end
                spectate = function(plr)
                    if not plr then return end
                    -- Tapping the same eye again stops the spectate.
                    if specTarget == plr then stopSpectate(); return end
                    local hum = waitHumanoid(plr)
                    local cam = workspace.CurrentCamera
                    if not (cam and hum) then notify("Player not loaded yet.", "Spectate"); return end
                    -- Games often leave the camera in Scriptable mode; without flipping
                    -- it back to Custom the CameraSubject assignment is ignored.
                    pcall(function() if cam.CameraType ~= Enum.CameraType.Custom then cam.CameraType = Enum.CameraType.Custom end end)
                    cam.CameraSubject = hum
                    specTarget = plr
                    showHUD(plr)
                    freezeLocal()
                    if specFreezeConn then specFreezeConn:Disconnect() end
                    specFreezeConn = LocalPlayer.CharacterAdded:Connect(function()
                        -- Respawned mid-spectate: park the fresh character as well so
                        -- it does not drop through the map while we are still watching.
                        task.wait(0.2)
                        if specTarget then freezeLocal() end
                    end)
                    notify("Spectating " .. plr.Name .. ".", "Spectate")
                    if specFollow then specFollow:Disconnect() end
                    specFollow = RunService.Heartbeat:Connect(function()
                        if not specTarget then return end
                        -- Target left / despawned: drop the follow and hand the camera back.
                        if not specTarget.Parent then stopSpectate(true); return end
                        local c = workspace.CurrentCamera
                        local ch = specTarget.Character
                        local h = ch and ch:FindFirstChildOfClass("Humanoid")
                        if c and h then
                            if c.CameraType ~= Enum.CameraType.Custom then c.CameraType = Enum.CameraType.Custom end
                            if c.CameraSubject ~= h then c.CameraSubject = h end
                        end
                    end)
                end

                -- ---------- teleport ----------
                -- Prefer the game's reset remote when it exists so the move survives
                -- server-side position validation, then fall back to moving the root.
                local function teleportCF(plr, side, dist)
                    local char = plr.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if not hrp then return nil end
                    local cf = hrp.CFrame
                    local dir
                    if side == "Front" then dir = cf.LookVector
                    elseif side == "Left" then dir = -cf.RightVector
                    elseif side == "Right" then dir = cf.RightVector
                    else dir = -cf.LookVector end
                    local pos = cf.Position + dir * dist
                    return CFrame.new(pos, pos - dir)
                end
                local function applyTeleport(plr, side, dist)
                    local c = LocalPlayer.Character
                    local root = c and c:FindFirstChild("HumanoidRootPart")
                    local cf = teleportCF(plr, side, dist)
                    if root and cf then
                        root.CFrame = cf
                        root.AssemblyLinearVelocity = Vector3.zero
                        notify("Teleported to " .. plr.Name .. ".", "Teleport")
                        return true
                    end
                    return false
                end
                local function teleportTo(plr)
                    if not plr then return end
                    local t0 = os.clock()
                    while os.clock() - t0 < 3 do
                        local ch = plr.Character
                        if ch and ch:FindFirstChild("HumanoidRootPart") then break end
                        task.wait(0.1)
                    end
                    local ch = plr.Character
                    if not (ch and ch:FindFirstChild("HumanoidRootPart")) then
                        notify("Player not streamed in yet.", "Teleport"); return
                    end
                    local side = (Library.Flags and Library.Flags.mn_tp_side) or "Behind"
                    local dist = tonumber(Library.Flags and Library.Flags.mn_tp_dist) or 30
                    local remoteInterface = ReplicatedStorage:FindFirstChild("remoteInterface")
                    local charFolder = remoteInterface and remoteInterface:FindFirstChild("character")
                    local resetRemote = charFolder and charFolder:FindFirstChild("reset")
                    if resetRemote then
                        local pending = true
                        local conn
                        conn = LocalPlayer.CharacterAdded:Connect(function()
                            if not pending then return end
                            pending = false
                            if conn then conn:Disconnect() end
                            task.wait(1)
                            applyTeleport(plr, side, dist)
                        end)
                        local ok = pcall(function() resetRemote:InvokeServer() end)
                        if ok then return end
                        pending = false; if conn then conn:Disconnect() end
                    end
                    applyTeleport(plr, side, dist)
                end

                local buildRow, Rebuild

                buildRow = function(entry)
                    local key = entry.UserId or entry.Name
                    local pinnedNow = isPinned(entry)
                    local row = New("Frame", {
                        Name = "Row", Size = UDim2.new(1, -6, 0, rowH), BackgroundColor3 = Theme.WindowBg,
                        BackgroundTransparency = 0.40, BorderSizePixel = 0, Parent = list,
                    }, { Corner(12), Stroke(Theme.Border, 0.85) })

                    -- avatar with a ring whose gradient is spun, so a bright streak
                    -- keeps chasing around the profile picture.
                    local avStroke = Stroke(Theme.Accent, 0.25)
                    avStroke.Thickness = 2
                    local av = New("Frame", {
                        Size = UDim2.fromOffset(avSize, avSize), Position = UDim2.fromOffset(12, (rowH - avSize) / 2),
                        BackgroundColor3 = Theme.Button, Parent = row,
                    }, { Corner(100), avStroke })
                    local avRing = New("UIGradient", {
                        Color = ringColors(),
                        Rotation = 0,
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0.00, 0.5),
                            NumberSequenceKeypoint.new(0.18, 0.0),
                            NumberSequenceKeypoint.new(0.36, 0.5),
                            NumberSequenceKeypoint.new(1.00, 0.5),
                        }),
                        Parent = avStroke,
                    })
                    -- The ring is spun by ONE shared loop for the whole board (see
                    -- below) instead of a task.spawn per row: a full server used to run
                    -- dozens of threads here. That loop only touches the rings whose row
                    -- is on screen, and only while the board itself is shown, and it
                    -- re-reads Theme.Accent so it still follows theme changes. It is NOT
                    -- registered in themeGradients (rows rebuild constantly, which would
                    -- grow that list without bound).
                    local ringEntry = { ring = avRing, frame = row, phase = math.random() * 360 }
                    rings[ringEntry] = true
                    row.Destroying:Connect(function() rings[ringEntry] = nil end)
                    local avImg = New("ImageLabel", {
                        Size = UDim2.new(1, -3, 1, -3), AnchorPoint = Vector2.new(.5, .5), Position = UDim2.fromScale(.5, .5),
                        BackgroundTransparency = 1, Image = "", Parent = av,
                    }, { Corner(100) })
                    local uid = entry.UserId
                    if uid then
                        if avatarCache[uid] then
                            avImg.Image = avatarCache[uid]
                        else
                            task.spawn(function()
                                local ok, img = pcall(function()
                                    return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                                end)
                                if ok and img then avatarCache[uid] = img; avImg.Image = img end
                            end)
                        end
                    end

                    -- name / @username
                    Label({ Text = entry.DisplayName or entry.Name or "?", Font = Theme.FontBold, TextSize = 16,
                        TextColor3 = Theme.Text, Size = UDim2.new(1, -(nameX + reserve), 0, 19),
                        Position = UDim2.fromOffset(nameX, 12), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })
                    Label({ Text = "@" .. tostring(entry.Name or "?"), Font = Theme.Font, TextSize = 13,
                        TextColor3 = Theme.TextDisabled, Size = UDim2.new(1, -(nameX + reserve), 0, 15),
                        Position = UDim2.fromOffset(nameX, 34), TextTruncate = Enum.TextTruncate.AtEnd, Parent = row })

                    -- player-id bubble: sits at the left edge of the right-hand cluster,
                    -- i.e. right beside the name. Tapping it copies the id.
                    local idBubble = New("TextButton", {
                        Size = UDim2.fromOffset(idW, 24), AnchorPoint = Vector2.new(1, .5),
                        Position = UDim2.new(1, -(clusterR + studsW + gapB), .5, 0),
                        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.78,
                        AutoButtonColor = false, Text = "", Parent = row,
                    }, { Corner(100), Stroke(Theme.Accent, 0.55) })
                    local idLbl = Label({ Text = tostring(uid or "?"), Font = Theme.FontBold, TextSize = 12,
                        TextColor3 = Theme.Text, Size = UDim2.fromScale(1, 1),
                        TextXAlignment = Enum.TextXAlignment.Center, Parent = idBubble })

                    -- ping bubble: sits just left of the id bubble. Its value is
                    -- refreshed by the live stats loop below from the player's own
                    -- network ping (shows "-" for offline entries).
                    local pingBubble = New("Frame", {
                        Size = UDim2.fromOffset(pingW, 24), AnchorPoint = Vector2.new(1, .5),
                        Position = UDim2.new(1, -(clusterR + studsW + gapB + idW + gapB), .5, 0),
                        BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.78, BorderSizePixel = 0, Parent = row,
                    }, { Corner(100), Stroke(Theme.Accent, 0.6) })
                    local pingLbl = Label({ Text = "-", Font = Theme.FontBold, TextSize = 12, TextColor3 = Theme.Text,
                        Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Parent = pingBubble })

                    -- studs read-out (right cluster, left of the id bubble)
                    local studs = Label({ Text = "-", Font = Theme.FontBold, TextSize = 15, TextColor3 = Theme.Accent,
                        Size = UDim2.fromOffset(studsW, 18), AnchorPoint = Vector2.new(1, .5),
                        Position = UDim2.new(1, -clusterR, .5, 0),
                        TextXAlignment = Enum.TextXAlignment.Right, Parent = row })

                    -- health bar (far right)
                    local hp = New("Frame", {
                        Size = UDim2.fromOffset(hpW, 14), AnchorPoint = Vector2.new(1, .5),
                        Position = UDim2.new(1, -padR, .5, 0), BackgroundColor3 = Theme.WindowBg,
                        BackgroundTransparency = 0.15, BorderSizePixel = 0, Parent = row,
                    }, { Corner(100), Stroke(Theme.Border, 0.85) })
                    local hpFill = New("Frame", {
                        Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(70, 200, 110),
                        BorderSizePixel = 0, Parent = hp,
                    }, { Corner(100) })
                    local hpTxt = Label({ Text = "-", Font = Theme.FontBold, TextSize = 11, TextColor3 = Theme.Text,
                        Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Parent = hp })

                    local function mkBtn(rightOffset, drawer)
                        local b = New("TextButton", {
                            Size = UDim2.fromOffset(btnS, btnS), AnchorPoint = Vector2.new(1, .5),
                            Position = UDim2.new(1, -rightOffset, .5, 0), BackgroundColor3 = Theme.Accent,
                            BackgroundTransparency = 0.78, AutoButtonColor = false, Text = "", Parent = row,
                        }, { Corner(100), Stroke(Theme.Accent, 0.6) })
                        drawer(b)
                        b.MouseEnter:Connect(function() Tween(b, .15, { BackgroundTransparency = 0.66 }) end)
                        b.MouseLeave:Connect(function() Tween(b, .15, { BackgroundTransparency = 0.78 }) end)
                        return b
                    end
                    -- Row actions fire on the initial press (mouse or touch) rather
                    -- than MouseButton1Click: inside the scrolling roster a tap that
                    -- drifts a single pixel is consumed as a scroll and the click
                    -- never lands, so the eye/arrow/star buttons looked dead.
                    local function bind(btn, fn)
                        btn.InputBegan:Connect(function(input)
                            local t = input.UserInputType
                            if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
                                fn()
                            end
                        end)
                    end
                    local starBtn = mkBtn(btnR, function(b)
                        drawStar(b, pinnedNow and Theme.Accent or Theme.TextDisabled)
                    end)
                    if pinnedNow then starBtn.BackgroundTransparency = 0.55 end
                    local tpBtn  = mkBtn(btnR + (btnS + gapB), drawArrow)
                    local eyeBtn = mkBtn(btnR + (btnS + gapB) * 2, drawEye)

                    idBubble.MouseEnter:Connect(function() Tween(idBubble, .15, { BackgroundTransparency = 0.66 }) end)
                    idBubble.MouseLeave:Connect(function() Tween(idBubble, .15, { BackgroundTransparency = 0.78 }) end)
                    bind(idBubble, function()
                        pulse(idBubble)
                        local clip = setclipboard or toclipboard
                        if uid and clip then
                            pcall(clip, tostring(uid))
                            idLbl.Text = "copied!"
                            idLbl.TextColor3 = Color3.fromRGB(90, 210, 130)
                            task.delay(0.9, function()
                                if idLbl.Parent then
                                    idLbl.Text = tostring(uid)
                                    idLbl.TextColor3 = Theme.Accent
                                end
                            end)
                        end
                    end)

                    -- Spectate / teleport use the host override when supplied, and
                    -- otherwise run the built-in engine above.
                    bind(eyeBtn, function()
                        pulse(eyeBtn)
                        if o.OnSpectate then task.spawn(o.OnSpectate, entry)
                        elseif entry.Player then task.spawn(spectate, entry.Player) end
                    end)
                    bind(tpBtn, function()
                        pulse(tpBtn)
                        if o.OnTeleport then task.spawn(o.OnTeleport, entry)
                        elseif entry.Player then task.spawn(teleportTo, entry.Player) end
                    end)
                    bind(starBtn, function()
                        pulse(starBtn)
                        if o.IsPinned then
                            if o.OnFavourite then pcall(o.OnFavourite, entry, not isPinned(entry)) end
                        else
                            pinned[key] = (not pinned[key]) and true or nil
                            if o.OnFavourite then pcall(o.OnFavourite, entry, pinned[key] and true or false) end
                        end
                        Rebuild()
                    end)

                    local r = { frame = row, entry = entry }
                    r.SetStats = function(studsV, health, maxHealth)
                        if studsV ~= nil then studs.Text = tostring(studsV) end
                        local h = tonumber(health) or 0
                        local m = tonumber(maxHealth) or 0
                        local frac = (m > 0) and math.clamp(h / m, 0, 1) or 0
                        hpFill.Size = UDim2.new(frac, 0, 1, 0)
                        hpFill.BackgroundColor3 = Color3.fromRGB(220, 45, 45):Lerp(Color3.fromRGB(70, 200, 110), frac)
                        hpTxt.Text = string.format("%d", math.floor(h + 0.5))
                    end
                    -- ms is the player's round-trip ping, or nil when they are gone.
                    r.SetPing = function(ms)
                        if ms then
                            pingLbl.Text = string.format("%d ms", ms)
                            pingLbl.TextColor3 = Theme.Text
                        else
                            pingLbl.Text = "-"
                            pingLbl.TextColor3 = Theme.TextDisabled
                        end
                    end
                    return r
                end

                local function matches(entry)
                    if query == "" then return true end
                    local n = string.lower(tostring(entry.Name or ""))
                    local d = string.lower(tostring(entry.DisplayName or ""))
                    return string.find(n, query, 1, true) ~= nil or string.find(d, query, 1, true) ~= nil
                end

                local function applyFilter()
                    local shown = 0
                    for _, r in pairs(rows) do
                        local v = matches(r.entry)
                        r.frame.Visible = v
                        if v then shown += 1 end
                    end
                    countLabel.Text = shown .. " ONLINE"
                end

                Rebuild = function()
                    for _, r in pairs(rows) do r.frame:Destroy() end
                    rows = {}
                    local players = (o.GetPlayers and o.GetPlayers()) or {}
                    table.sort(players, function(a, b)
                        local pa = isPinned(a) and 0 or 1
                        local pb = isPinned(b) and 0 or 1
                        if pa ~= pb then return pa < pb end
                        return string.lower(tostring(a.DisplayName or a.Name or "")) < string.lower(tostring(b.DisplayName or b.Name or ""))
                    end)
                    ordered = players
                    local order = 0
                    for _, entry in ipairs(players) do
                        order += 1
                        local r = buildRow(entry)
                        r.frame.LayoutOrder = order
                        rows[entry.UserId or entry.Name] = r
                    end
                    applyFilter()
                end

                input:GetPropertyChangedSignal("Text"):Connect(function()
                    query = string.lower(input.Text or "")
                    applyFilter()
                end)
                Players.PlayerAdded:Connect(function() task.defer(Rebuild) end)
                -- Rebuild destroys every row and re-reads the roster, so the leaving
                -- player's row must NOT be dropped from `rows` first. Doing that
                -- orphaned the frame inside the list, so a rejoin showed them twice.
                Players.PlayerRemoving:Connect(function() task.defer(Rebuild) end)

                -- Live stat refresh (studs / health / ping) without rebuilding rows.
                task.spawn(function()
                    while box.Parent do
                        for _, r in pairs(rows) do
                            if o.GetStats then
                                local ok, st = pcall(o.GetStats, r.entry)
                                if ok and st then r.SetStats(st.Studs, st.Health, st.MaxHealth) end
                            end
                            -- Ping of the player behind this row (nil when they left).
                            local plr = r.entry.Player
                            local ms
                            if plr then
                                local ok2, ping = pcall(function() return plr:GetNetworkPing() end)
                                if ok2 and type(ping) == "number" then ms = math.floor(ping * 1000 + 0.5) end
                            end
                            r.SetPing(ms)
                        end
                        task.wait(0.25)
                    end
                end)

                -- Single shared avatar-ring driver. One loop serves the whole board
                -- instead of a thread per row, and it does nothing at all unless the
                -- board is on screen (tab selected, subtab shown, menu open) and it only
                -- advances the rings that are inside the scroll viewport. Inactive or
                -- backgrounded, this costs one idle task.wait per tick.
                task.spawn(function()
                    local ringAccent, rot = Theme.Accent, 0
                    local function boardShown()
                        local o = box
                        while o and o ~= Window.Gui do
                            if o:IsA("GuiObject") and not o.Visible then return false end
                            o = o.Parent
                        end
                        return o == Window.Gui and Window.Gui.Enabled
                    end
                    while box.Parent do
                        if boardShown() then
                            if Theme.Accent ~= ringAccent then
                                ringAccent = Theme.Accent
                                for e in pairs(rings) do e.ring.Color = ringColors() end
                            end
                            local top = list.AbsolutePosition.Y
                            local bottom = top + list.AbsoluteWindowSize.Y
                            for e in pairs(rings) do
                                local y = e.frame.AbsolutePosition.Y
                                if y + e.frame.AbsoluteSize.Y > top and y < bottom then
                                    e.ring.Rotation = rot + e.phase
                                end
                            end
                            rot = (rot + 3.2) % 360
                        end
                        task.wait(0.03)
                    end
                end)

                Rebuild()
                -- GetOrdered returns the roster in the exact order the board shows it
                -- (pinned first, then display name) so external callers such as the
                -- spectate HUD can step through players the same way.
                return { Frame = box, Refresh = Rebuild, GetOrdered = function() return ordered end }
            end

            table.insert(Tab.Subtabs, Sub)
            layoutSubs()
            if Window.CurrentTab == Tab and not Tab.Current then Sub:Select() end
            -- The library ships a ready-made "Misc" section (the music player and
            -- the animation studio). It is dropped in right after the "Settings"
            -- section so it sits ahead of "Interactions", without the host script
            -- having to build anything.
            if not Tab._miscAdded and string.lower(tostring(sname)) == "settings" then
                Tab._miscAdded = true
                local miscSub = Tab:AddSubtab("Misc")
                buildBgmMenu(miscSub)
                buildAnimMenu(miscSub)
            end
            return Sub
        end

        function Tab:AddGroup(...)
            Tab._default = Tab._default or Tab:AddSubtab("General")
            return Tab._default:AddGroup(...)
        end

        table.insert(Window.Tabs, Tab)
        applyGroups(false)
        if not Window.CurrentTab then Tab:Select() end
        return Tab
    end

    function Window:Destroy()
        gui:Destroy()
    end

    -- Launch loader: a huge "URIEL" splash on top of everything, shown for ~2 seconds
    do
        -- Pick a striking display font for the wordmark (with safe fallbacks)
        local function sysFont(name)
            local ok, f = pcall(function() return Enum.Font[name] end)
            return ok and f or nil
        end
        local splashFont = sysFont("Michroma") or sysFont("SciFi") or sysFont("GothamBlack") or Theme.FontBold

        local splash = New("CanvasGroup", {
            Name = "LaunchSplash", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(720, 200), BackgroundTransparency = 1, GroupTransparency = 1,
            ZIndex = 200, Parent = gui,
        })
        local splashScale = New("UIScale", { Scale = 0.85, Parent = splash })
        local row = New("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = splash,
        }, {
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 2),
            }),
        })

        -- Each letter is its own wrapper so it can fly in, spin and scale on its
        -- own. Letters alternate above / below the line and snap upright with a
        -- springy Back ease, so the wordmark assembles as a bouncing wave.
        local letters = {}
        local word = "URIEL"
        for i = 1, #word do
            local wrap = New("Frame", {
                Size = UDim2.fromOffset(112, 170), BackgroundTransparency = 1,
                LayoutOrder = i, ZIndex = 200, Parent = row,
            })
            local ch = Label({
                Text = string.sub(word, i, i), Font = splashFont, TextSize = 120, TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center,
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(1, 1), TextTransparency = 1, ZIndex = 201, Parent = wrap,
            })
            New("UIStroke", { Color = Theme.Accent, Transparency = 0.2, Thickness = 2, Parent = ch })
            local chGrad = New("UIGradient", { Color = glowSequence(Theme.Accent), Rotation = 0, Parent = ch })
            local chScale = New("UIScale", { Scale = 0.25, Parent = wrap })
            -- Seed the fly-in pose: odd letters dive from above, even from below.
            local dir = (i % 2 == 0) and 1 or -1
            ch.Position = UDim2.new(0.5, dir * 30, 0.5, dir * 150)
            ch.Rotation = -dir * 85
            table.insert(letters, { ch = ch, scale = chScale, grad = chGrad, dir = dir })
        end

        -- Curtain opens as the letters dive into place.
        Tween(splash, 0.4, { GroupTransparency = 0 }, Enum.EasingStyle.Quint)
        Tween(splashScale, 0.8, { Scale = 1 }, Enum.EasingStyle.Quint)
        for i, L in ipairs(letters) do
            task.delay((i - 1) * 0.08, function()
                Tween(L.ch, 0.65, { TextTransparency = 0, Position = UDim2.fromScale(0.5, 0.5), Rotation = 0 },
                    Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                Tween(L.scale, 0.7, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            end)
        end

        -- A bright band travels left-to-right through the wordmark, each letter
        -- slightly out of phase so the highlight ripples across the row.
        task.spawn(function()
            local t = 0
            while splash.Parent do
                t += task.wait(0.03)
                for i, L in ipairs(letters) do
                    L.grad.Offset = Vector2.new(((t * 0.7 + i * 0.16) % 1.6) - 0.3, 0)
                end
            end
        end)

        -- Hold briefly, then the wordmark implodes: letters spin down and shrink
        -- toward the centre while the whole group fades out.
        task.delay(2, function()
            for i, L in ipairs(letters) do
                task.delay((i - 1) * 0.05, function()
                    Tween(L.ch, 0.45, { TextTransparency = 1, Rotation = L.dir * 200,
                        Position = UDim2.new(0.5, -L.dir * 20, 0.5, -L.dir * 60) },
                        Enum.EasingStyle.Back, Enum.EasingDirection.In)
                    Tween(L.scale, 0.45, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
                end)
            end
            Tween(splash, 0.55, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(splashScale, 0.55, { Scale = 1.15 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.wait(0.7)
            splash:Destroy()
        end)
    end

    task.defer(function() setMenu(true) end)

    return Window
end


-- ==== Built-in ESP (Player / Environment / Performance) =================
-- Ported out of the host script so the whole ESP feature ships with the UI
-- library. The host builds the "ESP" tab and hands it to Library.BuildESP,
-- which fills it in and wires up the render + world logic.
local ESP = {}
Library.ESP = ESP

local function buildESP(Window, Tab, IconSet)
    IconSet = IconSet or Icons
    local Lighting        = game:GetService("Lighting")
    local TeleportService = game:GetService("TeleportService")
    local HttpService     = game:GetService("HttpService")
    local GuiService      = game:GetService("GuiService")

    -- The camera measures everything below the top bar (WorldToViewportPoint and
    -- ViewportSize both start at the top of the viewport), while the Drawing
    -- overlay starts at the true top-left of the window. Adding that inset back
    -- keeps every box / tracer / dot glued to the players and lands the crosshair
    -- dead centre on the screen instead of a top-bar's width off.
    local function guiInset()
        local ok, topLeft = pcall(function() return GuiService:GetGuiInset() end)
        if ok and typeof(topLeft) == "Vector2" then return topLeft end
        return Vector2.zero
    end

    -- Callbacks stay inert until the whole UI exists; the element
    -- constructors fire Set() (and therefore Callback) while building.
    local ready = false

    -- ---------- one Heartbeat loop shared by every ESP sub-feature ----------
    local ESP_subs, ESP_loop, ESP_sid = {}, nil, 0
    local function LoopConnect(fn)
        ESP_sid += 1
        local id = ESP_sid
        ESP_subs[id] = fn
        if not ESP_loop then
            ESP_loop = RunService.Heartbeat:Connect(function(dt)
                for _, sub in pairs(ESP_subs) do if sub then sub(dt) end end
            end)
        end
        return {
            Disconnect = function()
                ESP_subs[id] = nil
                if next(ESP_subs) == nil and ESP_loop then
                    ESP_loop:Disconnect(); ESP_loop = nil
                end
            end,
        }
    end

    -- ---------- connections ----------
    local Connections = {}
    local function track(name, connection) Connections[name] = connection end
    local function disconnect(name)
        if Connections[name] then Connections[name]:Disconnect(); Connections[name] = nil end
    end

    local function getRootPart()
        local char = LocalPlayer.Character
        return char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
    end
    local function flagVal(n) return Library.Flags[n] end
    local function flagColor(n, def)
        local v = Library.Flags[n]
        if typeof(v) == "Color3" then return v end
        return def
    end
    local function toast(text, title) pcall(function() Window:Notify(text, title) end) end

    -- ---------- shared player list ----------
    local PlayerList = {}
    local function refreshPlayerList()
        local list = {}
        local players = Players:GetPlayers()
        for i = 1, #players do list[i] = players[i] end
        PlayerList = list
    end

    -- ---------- ESP folder (holds the billboards) ----------
    local espFolder
    local function getESPFolder()
        if espFolder and espFolder.Parent then return espFolder end
        local parent
        if typeof(gethui) == "function" then
            local ok, hui = pcall(gethui)
            if ok and hui then parent = hui end
        end
        if not parent and typeof(CoreGui) == "Instance" then parent = CoreGui end
        if not parent then
            local ok, core = pcall(function() return game:GetService("CoreGui") end)
            if ok and core then parent = core end
        end
        if not parent then parent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or workspace end
        local folder = Instance.new("Folder")
        folder.Name = "NEVERLOSE_ESP"
        folder.Parent = parent
        espFolder = folder
        return folder
    end

    -- ---------- Player ESP (lightweight) ----------
    -- One BillboardGui per player holds the name (and an optional distance)
    -- label. The Drawing-based overlays (box / filled / corners / tracers /
    -- dots / health bar) live on their own throttled loop and cost nothing
    -- while their option is off.
    local ESP_FONT = Enum.Font.Jura        -- ESP font (matches the menu); swap freely
    local ESP_NAME_SIZE = 13
    local ESP_DIST_SIZE = 12

    local espObjects = {}
    local espCharCons = {}
    local hasDrawing = (typeof(Drawing) == "table" and typeof(Drawing.new) == "function")

    local function newSquare(color, filled, transparency)
        if not hasDrawing then return nil end
        local o
        local ok = pcall(function()
            o = Drawing.new("Square")
            o.Thickness = 1
            o.Filled = filled == true
            o.Transparency = transparency or 1
            o.Visible = false
            o.Color = color or Color3.fromRGB(255, 255, 255)
        end)
        return ok and o or nil
    end
    local function newLine(color)
        if not hasDrawing then return nil end
        local o
        local ok = pcall(function()
            o = Drawing.new("Line")
            o.Thickness = 1
            o.Transparency = 1
            o.Visible = false
            o.Color = color or Color3.fromRGB(255, 255, 255)
        end)
        return ok and o or nil
    end
    local function newCircle(color)
        if not hasDrawing then return nil end
        local o
        local ok = pcall(function()
            o = Drawing.new("Circle")
            o.Thickness = 1
            o.NumSides = 24
            o.Radius = 4
            o.Filled = true
            o.Transparency = 1
            o.Visible = false
            o.Color = color or Color3.fromRGB(255, 255, 255)
        end)
        return ok and o or nil
    end

    -- Bone pairs per rig type for the skeleton ESP. Returns a list of {partA, partB}
    -- tables that exist on the given character (R15 first, then R6).
    local function skeletonPairs(character)
        local function part(n) return character:FindFirstChild(n) end
        local list = {}
        local function link(a, b)
            local pa, pb = part(a), part(b)
            if pa and pb then list[#list + 1] = { pa, pb } end
        end
        if part("UpperTorso") then
            link("Head", "UpperTorso")
            link("UpperTorso", "LowerTorso")
            link("UpperTorso", "LeftUpperArm"); link("LeftUpperArm", "LeftLowerArm"); link("LeftLowerArm", "LeftHand")
            link("UpperTorso", "RightUpperArm"); link("RightUpperArm", "RightLowerArm"); link("RightLowerArm", "RightHand")
            link("LowerTorso", "LeftUpperLeg"); link("LeftUpperLeg", "LeftLowerLeg"); link("LeftLowerLeg", "LeftFoot")
            link("LowerTorso", "RightUpperLeg"); link("RightUpperLeg", "RightLowerLeg"); link("RightLowerLeg", "RightFoot")
        elseif part("Torso") then
            link("Head", "Torso")
            link("Torso", "Left Arm"); link("Torso", "Right Arm")
            link("Torso", "Left Leg"); link("Torso", "Right Leg")
        end
        return list
    end

    local function destroyDrawings(entry)
        local function kill(o) if o then pcall(function() o:Destroy() end) end end
        kill(entry.box); kill(entry.tracer)
        kill(entry.dot); kill(entry.hbBg); kill(entry.hbFill)
        if entry.corners then for _, l in ipairs(entry.corners) do kill(l) end end
        if entry.bones then for _, l in ipairs(entry.bones) do kill(l) end end
    end
    local function hideDrawings(entry)
        if not entry then return end
        local function off(o) if o and o.Visible then o.Visible = false end end
        off(entry.box); off(entry.tracer)
        off(entry.dot); off(entry.hbBg); off(entry.hbFill)
        if entry.corners then for _, l in ipairs(entry.corners) do off(l) end end
        if entry.bones then for _, l in ipairs(entry.bones) do off(l) end end
    end

    local function removePlayerESP(player)
        local entry = espObjects[player]
        if entry then
            if entry.billboard then pcall(function() entry.billboard:Destroy() end) end
            destroyDrawings(entry)
            espObjects[player] = nil
        end
        local con = espCharCons[player]
        if con then pcall(function() con:Disconnect() end); espCharCons[player] = nil end
    end

    local function clearESP()
        for player in pairs(espObjects) do removePlayerESP(player) end
        for player, con in pairs(espCharCons) do
            pcall(function() con:Disconnect() end)
            espCharCons[player] = nil
        end
        table.clear(espObjects)
        if espFolder then pcall(function() espFolder:ClearAllChildren() end) end
    end

    -- Build the name/distance billboard for a player. The engine hides the
    -- billboard on its own once the player is past MaxDistance, so the update
    -- loop never projects to the screen or touches far-away players.
    local function getOrCreateESP(player)
        if player == LocalPlayer then return nil end
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 then
            local entry = espObjects[player]
            if entry then
                if entry.billboard then entry.billboard.Enabled = false end
                hideDrawings(entry)
            end
            return nil
        end

        local entry = espObjects[player]
        if entry and entry.character == character then
            entry.root = root
            entry.hum = hum
            if entry.billboard and entry.billboard.Adornee ~= root then entry.billboard.Adornee = root end
            return entry
        end

        -- First sighting, or the player respawned: (re)build clean.
        if entry then
            if entry.billboard then pcall(function() entry.billboard:Destroy() end) end
            destroyDrawings(entry)
        end

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "NEVERLOSE_Billboard"
        billboard.Size = UDim2.fromOffset(150, 30)
        billboard.StudsOffset = Vector3.new(0, 3.2, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = root
        billboard.MaxDistance = flagVal("esp_maxdist") or 500
        billboard.Enabled = flagVal("esp_player") == true
        billboard.Parent = getESPFolder()

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Name = "NameLabel"
        nameLabel.Size = UDim2.new(1, 0, 0, 16)
        nameLabel.BackgroundTransparency = 1
        nameLabel.TextColor3 = flagColor("esp_player_col", Color3.fromRGB(255, 255, 255))
        nameLabel.TextStrokeTransparency = 0.2
        nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        nameLabel.Font = ESP_FONT
        nameLabel.TextSize = ESP_NAME_SIZE
        nameLabel.Text = player.Name
        nameLabel.Parent = billboard

        local distLabel = Instance.new("TextLabel")
        distLabel.Name = "DistLabel"
        distLabel.Size = UDim2.new(1, 0, 0, 14)
        distLabel.Position = UDim2.new(0, 0, 0, 16)
        distLabel.BackgroundTransparency = 1
        distLabel.TextColor3 = flagColor("esp_dist_col", Color3.fromRGB(255, 255, 255))
        distLabel.TextStrokeTransparency = 0.3
        distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        distLabel.Font = ESP_FONT
        distLabel.TextSize = ESP_DIST_SIZE
        distLabel.Text = ""
        distLabel.Visible = flagVal("esp_dist") == true
        distLabel.Parent = billboard

        entry = {
            player = player, character = character, root = root, hum = hum,
            billboard = billboard, nameLabel = nameLabel, distLabel = distLabel,
            lastDist = -1,
        }
        espObjects[player] = entry
        return entry
    end

    -- Label pass: refresh name colour, distance text and MaxDistance ~10x a sec.
    local espLabelPrev = 0
    local function updateAllESP()
        if flagVal("esp_player") ~= true then return end
        local now = tick()
        if now - espLabelPrev < 0.1 then return end
        espLabelPrev = now

        local myRoot = getRootPart()
        local myPos = myRoot and myRoot.Position
        local maxDist = flagVal("esp_maxdist") or 500
        local showDist = flagVal("esp_dist") == true
        local pColor = flagColor("esp_player_col", Color3.fromRGB(255, 255, 255))
        local dColor = flagColor("esp_dist_col", Color3.fromRGB(255, 255, 255))

        for _, player in ipairs(PlayerList) do
            if player ~= LocalPlayer then
                local entry = espObjects[player]
                if entry and entry.billboard and entry.root and entry.root.Parent then
                    local billboard = entry.billboard
                    if not billboard.Enabled then billboard.Enabled = true end
                    if billboard.MaxDistance ~= maxDist then billboard.MaxDistance = maxDist end

                    local nameLabel = entry.nameLabel
                    if nameLabel then
                        if nameLabel.TextColor3 ~= pColor then nameLabel.TextColor3 = pColor end
                        if nameLabel.Text ~= player.Name then nameLabel.Text = player.Name end
                    end

                    local distLabel = entry.distLabel
                    if distLabel then
                        if showDist then
                            local dist = myPos and math.floor((myPos - entry.root.Position).Magnitude) or 0
                            if entry.lastDist ~= dist then
                                entry.lastDist = dist
                                distLabel.Text = dist .. "m"
                            end
                            if not distLabel.Visible then distLabel.Visible = true end
                            if distLabel.TextColor3 ~= dColor then distLabel.TextColor3 = dColor end
                        elseif distLabel.Visible then
                            distLabel.Visible = false
                        end
                    end
                end
            end
        end
    end

    -- Drawing pass: box, corner box, tracers, dots and the health bar.
    -- Viewport projection only, so it runs on its own ~30fps loop and
    -- does nothing while every drawing option is off.
    local espDrawPrev = 0
    local function updateESPDrawings()
        if not hasDrawing then return end
        local wantBox    = flagVal("esp_box") == true
        local wantCorner = flagVal("esp_corner") == true
        local wantTracer = flagVal("esp_tracer") == true
        local wantDot    = flagVal("esp_dot") == true
        local wantHealth = flagVal("esp_health") == true
        local wantSkeleton = flagVal("esp_skeleton") == true
        local anyOn = wantBox or wantCorner or wantTracer or wantDot or wantHealth or wantSkeleton
        if not anyOn or flagVal("esp_player") ~= true then
            for _, entry in pairs(espObjects) do hideDrawings(entry) end
            return
        end
        local now = tick()
        if now - espDrawPrev < 0.03 then return end
        espDrawPrev = now

        local cam = workspace.CurrentCamera
        if not cam then return end
        local viewport = cam.ViewportSize
        local inset = guiInset()
        local myRoot = getRootPart()
        local myPos = myRoot and myRoot.Position
        local maxDist = flagVal("esp_maxdist") or 500
        local thick = flagVal("esp_box_thick") or 1

        local boxColor    = flagColor("esp_box_col", Color3.fromRGB(255, 255, 255))
        local cornerColor = flagColor("esp_corner_col", Color3.fromRGB(255, 255, 255))
        local tracerColor = flagColor("esp_tracer_col", Color3.fromRGB(255, 255, 255))
        local dotColor    = flagColor("esp_dot_col", Color3.fromRGB(255, 255, 255))
        local healthColor = flagColor("esp_health_col", Color3.fromRGB(0, 255, 0))
        local skeletonColor = flagColor("esp_skeleton_col", Color3.fromRGB(255, 255, 255))

        for _, player in ipairs(PlayerList) do
            if player ~= LocalPlayer then
                local entry = espObjects[player]
                if entry and entry.root and entry.root.Parent then
                    local inRange = (not myPos) or (myPos - entry.root.Position).Magnitude <= maxDist
                    local head = entry.character and entry.character:FindFirstChild("Head")
                    local hum = entry.hum
                    local rootView, onScreen = cam:WorldToViewportPoint(entry.root.Position)
                    local rootScreen = Vector2.new(rootView.X + inset.X, rootView.Y + inset.Y)
                    if inRange and onScreen and head then
                        local topY = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0)).Y + inset.Y
                        local legY = cam:WorldToViewportPoint(entry.root.Position - Vector3.new(0, 3, 0)).Y + inset.Y
                        local height = math.abs(topY - legY)
                        local width = height * 0.6
                        local leftX = rootScreen.X - width / 2

                        -- Box
                        if wantBox then
                            if not entry.box then entry.box = newSquare(boxColor, false, 1) end
                            local box = entry.box
                            if box then
                                box.Size = Vector2.new(width, height)
                                box.Position = Vector2.new(leftX, topY)
                                box.Color = boxColor
                                box.Thickness = thick
                                box.Visible = true
                            end
                        elseif entry.box and entry.box.Visible then entry.box.Visible = false end

                        -- Corner box
                        if wantCorner then
                            if not entry.corners then
                                local t = {}
                                for i = 1, 8 do t[i] = newLine(cornerColor) end
                                entry.corners = t
                            end
                            local c = entry.corners
                            local seg = math.max(math.min(width, height) * 0.25, 6)
                            local x1, y1 = leftX, topY
                            local x2, y2 = leftX + width, topY + height
                            c[1].From = Vector2.new(x1, y1); c[1].To = Vector2.new(x1 + seg, y1)
                            c[2].From = Vector2.new(x1, y1); c[2].To = Vector2.new(x1, y1 + seg)
                            c[3].From = Vector2.new(x2, y1); c[3].To = Vector2.new(x2 - seg, y1)
                            c[4].From = Vector2.new(x2, y1); c[4].To = Vector2.new(x2, y1 + seg)
                            c[5].From = Vector2.new(x1, y2); c[5].To = Vector2.new(x1 + seg, y2)
                            c[6].From = Vector2.new(x1, y2); c[6].To = Vector2.new(x1, y2 - seg)
                            c[7].From = Vector2.new(x2, y2); c[7].To = Vector2.new(x2 - seg, y2)
                            c[8].From = Vector2.new(x2, y2); c[8].To = Vector2.new(x2, y2 - seg)
                            for i = 1, 8 do
                                c[i].Color = cornerColor; c[i].Thickness = thick; c[i].Visible = true
                            end
                        elseif entry.corners then
                            for i = 1, 8 do if entry.corners[i] then entry.corners[i].Visible = false end end
                        end

                        -- Skeleton (bone lines between the rig's body parts)
                        if wantSkeleton and entry.character then
                            local pairsList = skeletonPairs(entry.character)
                            if not entry.bones then entry.bones = {} end
                            local bones = entry.bones
                            for i = #bones + 1, #pairsList do bones[i] = newLine(skeletonColor) end
                            for i = 1, #pairsList do
                                local line = bones[i]
                                if line then
                                    local a, b = pairsList[i][1], pairsList[i][2]
                                    local pa, oa = cam:WorldToViewportPoint(a.Position)
                                    local pb, ob = cam:WorldToViewportPoint(b.Position)
                                    if oa and ob then
                                        line.From = Vector2.new(pa.X + inset.X, pa.Y + inset.Y)
                                        line.To = Vector2.new(pb.X + inset.X, pb.Y + inset.Y)
                                        line.Color = skeletonColor
                                        line.Thickness = thick
                                        line.Visible = true
                                    elseif line.Visible then
                                        line.Visible = false
                                    end
                                end
                            end
                            for i = #pairsList + 1, #bones do
                                if bones[i] and bones[i].Visible then bones[i].Visible = false end
                            end
                        elseif entry.bones then
                            for _, l in ipairs(entry.bones) do if l.Visible then l.Visible = false end end
                        end

                        -- Tracer (from the bottom-centre of the screen)
                        if wantTracer then
                            if not entry.tracer then entry.tracer = newLine(tracerColor) end
                            local tr = entry.tracer
                            if tr then
                                tr.From = Vector2.new(viewport.X / 2 + inset.X, viewport.Y + inset.Y)
                                tr.To = Vector2.new(rootScreen.X, rootScreen.Y)
                                tr.Color = tracerColor
                                tr.Thickness = thick
                                tr.Visible = true
                            end
                        elseif entry.tracer and entry.tracer.Visible then entry.tracer.Visible = false end

                        -- Dot
                        if wantDot then
                            if not entry.dot then entry.dot = newCircle(dotColor) end
                            local dot = entry.dot
                            if dot then
                                dot.Position = Vector2.new(rootScreen.X, topY)
                                dot.Color = dotColor
                                dot.Visible = true
                            end
                        elseif entry.dot and entry.dot.Visible then entry.dot.Visible = false end

                        -- Health bar (left of the box)
                        if wantHealth and hum then
                            if not entry.hbBg then entry.hbBg = newSquare(Color3.fromRGB(0, 0, 0), true, 0.55) end
                            if not entry.hbFill then entry.hbFill = newSquare(healthColor, true, 0.15) end
                            local barW = math.max(width * 0.12, 3)
                            local barX = leftX - barW - 2
                            local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                            if entry.hbBg then
                                entry.hbBg.Size = Vector2.new(barW, height)
                                entry.hbBg.Position = Vector2.new(barX, topY)
                                entry.hbBg.Visible = true
                            end
                            if entry.hbFill then
                                local fh = height * frac
                                entry.hbFill.Size = Vector2.new(barW, fh)
                                entry.hbFill.Position = Vector2.new(barX, topY + (height - fh))
                                entry.hbFill.Color = healthColor
                                entry.hbFill.Visible = true
                            end
                        else
                            if entry.hbBg and entry.hbBg.Visible then entry.hbBg.Visible = false end
                            if entry.hbFill and entry.hbFill.Visible then entry.hbFill.Visible = false end
                        end
                    else
                        hideDrawings(entry)
                    end
                elseif entry then
                    hideDrawings(entry)
                end
            end
        end
    end

    local function togglePlayerESP(on)
        disconnect("ESP_Loop")
        disconnect("ESP_DrawLoop")
        disconnect("ESP_Removing")
        if not on then
            clearESP()
            return
        end
        refreshPlayerList()
        track("ESP_Loop", LoopConnect(updateAllESP))
        track("ESP_DrawLoop", LoopConnect(updateESPDrawings))
        track("ESP_Removing", Players.PlayerRemoving:Connect(removePlayerESP))
        for _, player in ipairs(PlayerList) do
            if player ~= LocalPlayer then
                if player.Character then getOrCreateESP(player) end
                local con = espCharCons[player]
                if con then con:Disconnect() end
                espCharCons[player] = player.CharacterAdded:Connect(function()
                    task.wait(0.2)
                    if flagVal("esp_player") == true then getOrCreateESP(player) end
                end)
            end
        end
        updateAllESP()
    end

    -- ---------- Admin Check FX ----------
    -- Four stacked, slightly-transparent black boxes above every player's head:
    --   1) Shielding?   YES / NO   (YES green, NO red)
    --   2) Swimming?    YES / NO   (YES green, NO red)
    --   3) Max Spd:     <fastest horizontal speed ever seen>  (white, red past 22.4)
    --   4) Approx Spd:  <current horizontal speed>            (white label, green/red number)
    local ADMIN_SPEED_LIMIT = 22.4
    local ADMIN_ROWS    = 4                            -- number of stacked boxes
    local ADMIN_ROW_H   = 16                           -- box height (px at full size)
    local ADMIN_GAP     = 3                            -- space between the boxes
    local ADMIN_WIDTH   = 93                           -- box width (px at full size)
    local ADMIN_PAD_L   = 0.07                         -- left inset (fraction of box width)
    local ADMIN_TEXT    = 12                           -- text size (px at full size)
    local ADMIN_BOX_TR  = 0.45                         -- "slightly transparent" black
    local ADMIN_MAX_DIST = 70                          -- only shown within this range (studs)
    local ADMIN_REF_DIST = 22                          -- size scale is 1.0 at this range
    local ADMIN_MIN_F    = 0.3                         -- smallest size scale (far away)
    local ADMIN_MAX_F    = 1.5                         -- largest size scale (right up close)
    -- Semi-bold Jura for the rows. Falls back to the regular ESP font if the
    -- Font API isn't available.
    local ADMIN_FONT = (function()
        local ok, f = pcall(Font.fromName, "Jura", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        return ok and f or nil
    end)()
    local ADMIN_GREEN  = Color3.fromRGB(0, 230, 90)
    local ADMIN_RED    = Color3.fromRGB(255, 60, 60)
    local ADMIN_WHITE  = Color3.fromRGB(255, 255, 255)

    local adminESPs = {}
    -- Fastest horizontal speed ever seen, kept per player so it survives death
    -- and respawn (entries are rebuilt when the character changes, so it can't
    -- live on the entry itself).
    local adminMaxSpeed = {}
    local adminPrev = 0

    -- Cache the shield-hold animation ids from our own PlayerScripts; remote
    -- players play the same assets, so we can match them by AnimationId.
    local adminShieldIds
    local function getShieldAnimIds()
        if adminShieldIds then return adminShieldIds end
        local set = {}
        local ps = LocalPlayer:FindFirstChild("PlayerScripts")
        if ps then
            for _, name in ipairs({ "HoldShield", "HoldKatanaShield" }) do
                local anim = ps:FindFirstChild(name, true)
                if anim and anim:IsA("Animation") and anim.AnimationId ~= "" then
                    set[anim.AnimationId] = true
                end
            end
        end
        adminShieldIds = set
        return set
    end

    local ADMIN_SHIELD_ATTRS = { "Shielding", "IsShielding", "isShielding", "shielding", "IsShieldingClient" }
    local function isPlayerShielding(player, char)
        if player:GetAttribute("IsShieldingClient") == true then return true end
        if not char then return false end
        for _, attr in ipairs(ADMIN_SHIELD_ATTRS) do
            if char:GetAttribute(attr) == true then return true end
        end
        local ids = getShieldAnimIds()
        if next(ids) then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local animator = hum and hum:FindFirstChildOfClass("Animator")
            if animator then
                local shielding = false
                pcall(function()
                    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                        local anim = track.Animation
                        if anim and ids[anim.AnimationId] then shielding = true; break end
                    end
                end)
                if shielding then return true end
            end
        end
        return false
    end

    local function isPlayerSwimming(char, hum)
        if hum and hum:GetState() == Enum.HumanoidStateType.Swimming then return true end
        if char and char:GetAttribute("inWater") then return true end
        return false
    end

    local function adminYesNo(on)
        if on then return '<font color="rgb(0,230,90)">YES</font>' end
        return '<font color="rgb(255,60,60)">NO</font>'
    end

    local function removeAdminEntry(player)
        local entry = adminESPs[player]
        if entry then
            if entry.billboard then pcall(function() entry.billboard:Destroy() end) end
            adminESPs[player] = nil
        end
    end

    -- Called only when a player actually leaves the server (not on respawn, so
    -- the recorded max speed is preserved across deaths).
    local function onAdminPlayerRemoving(player)
        removeAdminEntry(player)
        adminMaxSpeed[player] = nil
    end

    local function clearAdminCheck()
        for player in pairs(adminESPs) do removeAdminEntry(player) end
        table.clear(adminESPs)
        table.clear(adminMaxSpeed)
    end

    local function makeAdminRow(parent, index)
        local row = Instance.new("TextLabel")
        row.Name = "Row" .. index
        row.Size = UDim2.fromOffset(ADMIN_WIDTH, ADMIN_ROW_H)
        row.Position = UDim2.fromOffset(0, (index - 1) * (ADMIN_ROW_H + ADMIN_GAP))
        row.BackgroundColor3 = Color3.new(0, 0, 0)
        row.BackgroundTransparency = ADMIN_BOX_TR
        row.BorderSizePixel = 0
        row.RichText = true
        row.Text = ""
        row.TextColor3 = ADMIN_WHITE
        row.TextStrokeTransparency = 0.4
        row.TextStrokeColor3 = Color3.new(0, 0, 0)
        row.Font = ESP_FONT
        if ADMIN_FONT then row.FontFace = ADMIN_FONT end
        row.TextSize = ADMIN_TEXT
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.TextYAlignment = Enum.TextYAlignment.Center
        -- Left inset so the text isn't flush against the box edge. Scale-based,
        -- so it shrinks in step with the distance scaling in applyAdminLayout.
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(ADMIN_PAD_L, 0)
        pad.Parent = row
        row.Parent = parent
        return row
    end

    -- BillboardGuis sized entirely with Offset keep a fixed *pixel* size, which
    -- makes them look oversized next to a distant (tiny) player. Scale the whole
    -- stack down with distance so it gets small when far and bigger up close,
    -- text included.
    local function applyAdminLayout(entry, factor)
        local w   = ADMIN_WIDTH * factor
        local rh  = ADMIN_ROW_H * factor
        local gap = ADMIN_GAP * factor
        local ts  = math.max(2, math.floor(ADMIN_TEXT * factor + 0.5))
        local total = rh * ADMIN_ROWS + gap * (ADMIN_ROWS - 1)
        local bb = entry.billboard
        local bsize = UDim2.fromOffset(w, total)
        if bb.Size ~= bsize then bb.Size = bsize end
        local rows = entry.rows
        for i = 1, ADMIN_ROWS do
            local row = rows[i]
            local pos = UDim2.fromOffset(0, (i - 1) * (rh + gap))
            local rsz = UDim2.fromOffset(w, rh)
            if row.Position ~= pos then row.Position = pos end
            if row.Size ~= rsz then row.Size = rsz end
            if row.TextSize ~= ts then row.TextSize = ts end
        end
    end

    local function getOrCreateAdmin(player)
        if player == LocalPlayer then return nil end
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum or hum.Health <= 0 then
            local stale = adminESPs[player]
            if stale and stale.billboard and stale.billboard.Enabled then stale.billboard.Enabled = false end
            return nil
        end

        local entry = adminESPs[player]
        if entry and entry.character == char and entry.root == root then
            return entry
        end
        if entry then removeAdminEntry(player) end

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "NEVERLOSE_AdminCheck"
        billboard.Size = UDim2.fromOffset(ADMIN_WIDTH, ADMIN_ROW_H * ADMIN_ROWS + ADMIN_GAP * (ADMIN_ROWS - 1))
        -- Sits above the Player ESP name tag (which uses StudsOffset 3.2).
        billboard.StudsOffset = Vector3.new(0, 6.8, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = root
        billboard.MaxDistance = ADMIN_MAX_DIST
        billboard.Parent = getESPFolder()

        local rows = {}
        for i = 1, ADMIN_ROWS do rows[i] = makeAdminRow(billboard, i) end

        entry = {
            player = player, character = char, root = root, hum = hum,
            billboard = billboard,
            rows = rows,
        }
        adminESPs[player] = entry
        return entry
    end

    local function setAdminRow(row, text, color)
        if row.Text ~= text then row.Text = text end
        if color and row.TextColor3 ~= color then row.TextColor3 = color end
    end

    local function updateAdminCheck()
        if flagVal("esp_admincheck") ~= true then return end
        local now = tick()
        if now - adminPrev < 0.1 then return end
        adminPrev = now

        local myRoot = getRootPart()
        local myPos = myRoot and myRoot.Position
        local maxDist = ADMIN_MAX_DIST

        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local entry = getOrCreateAdmin(player)
                if entry then
                    local root = entry.root
                    if entry.billboard.MaxDistance ~= maxDist then entry.billboard.MaxDistance = maxDist end
                    local dist = myPos and (root.Position - myPos).Magnitude or 0
                    local inRange = dist <= maxDist
                    if entry.billboard.Enabled ~= inRange then entry.billboard.Enabled = inRange end
                    if inRange then
                        local factor = math.clamp(ADMIN_REF_DIST / math.max(dist, 1), ADMIN_MIN_F, ADMIN_MAX_F)
                        applyAdminLayout(entry, factor)

                        local v = root.AssemblyLinearVelocity
                        local speed = math.sqrt(v.X * v.X + v.Z * v.Z)
                        local maxSpeed = adminMaxSpeed[player] or 0
                        if speed > maxSpeed then maxSpeed = speed; adminMaxSpeed[player] = maxSpeed end

                        local rows = entry.rows
                        setAdminRow(rows[1], "Shielding? " .. adminYesNo(isPlayerShielding(player, entry.character)), ADMIN_WHITE)
                        setAdminRow(rows[2], "Swimming? " .. adminYesNo(isPlayerSwimming(entry.character, entry.hum)), ADMIN_WHITE)
                        setAdminRow(rows[3], string.format("Max Spd: %.1f", maxSpeed),
                            maxSpeed > ADMIN_SPEED_LIMIT and ADMIN_RED or ADMIN_WHITE)
                        local spdRgb = speed > ADMIN_SPEED_LIMIT and "255,60,60" or "0,230,90"
                        setAdminRow(rows[4], string.format('Approx Spd: <font color="rgb(%s)">%.1f</font>', spdRgb, speed), ADMIN_WHITE)
                    end
                end
            end
        end
    end

    local function toggleAdminCheck(on)
        disconnect("AdminCheck_Loop")
        disconnect("AdminCheck_Removing")
        if not on then
            clearAdminCheck()
            return
        end
        track("AdminCheck_Loop", LoopConnect(updateAdminCheck))
        track("AdminCheck_Removing", Players.PlayerRemoving:Connect(onAdminPlayerRemoving))
        updateAdminCheck()
    end

    -- ---------- Cursor / crosshair ----------
    -- A centered HUD drawn with the Drawing API: dot, cross, X, ring, arrowhead
    -- and cross-with-dot. It runs on its own loop so it shows regardless of the
    -- Player ESP toggle.
    local crossLines, crossCircles = {}, {}
    local function getCrossLine(i)
        if not crossLines[i] then crossLines[i] = newLine(Color3.fromRGB(255, 255, 255)) end
        return crossLines[i]
    end
    local function getCrossCircle(i)
        if not crossCircles[i] then crossCircles[i] = newCircle(Color3.fromRGB(255, 255, 255)) end
        return crossCircles[i]
    end
    local function hideCrosshair()
        for _, l in pairs(crossLines) do if l and l.Visible then l.Visible = false end end
        for _, c in pairs(crossCircles) do if c and c.Visible then c.Visible = false end end
    end

    local function updateCrosshair()
        if not hasDrawing then return end
        local cam = workspace.CurrentCamera
        if flagVal("esp_cross") ~= true or not cam then
            hideCrosshair()
            return
        end
        local vp = cam.ViewportSize
        local inset = guiInset()
        local cx, cy = vp.X / 2 + inset.X, vp.Y / 2 + inset.Y
        local style = flagVal("esp_cross_style") or "Cross"
        local color = flagColor("esp_cross_col", Color3.fromRGB(255, 255, 255))
        local size  = math.max(1, flagVal("esp_cross_size") or 8)
        local gap   = math.max(0, flagVal("esp_cross_gap") or 4)
        local thick = math.max(1, flagVal("esp_cross_thick") or 1)

        local lI, cI = 0, 0
        local function addLine(x1, y1, x2, y2)
            lI += 1
            local l = getCrossLine(lI)
            if l then
                l.From = Vector2.new(x1, y1)
                l.To = Vector2.new(x2, y2)
                l.Color = color
                l.Thickness = thick
                l.Visible = true
            end
        end
        local function addCircle(radius, filled)
            cI += 1
            local c = getCrossCircle(cI)
            if c then
                c.Position = Vector2.new(cx, cy)
                c.Radius = math.max(1, radius)
                c.Color = color
                c.Thickness = thick
                c.Filled = filled == true
                c.Visible = true
            end
        end

        local u = 0.70710678
        if style == "Dot" then
            addCircle(math.max(1, size * 0.4), true)
        elseif style == "Circle" then
            addCircle(size, false)
        elseif style == "Circle + Dot" then
            addCircle(size, false)
            addCircle(math.max(1, size * 0.25), true)
        elseif style == "X" then
            addLine(cx - (gap + size) * u, cy - (gap + size) * u, cx - gap * u, cy - gap * u)
            addLine(cx + gap * u, cy + gap * u, cx + (gap + size) * u, cy + (gap + size) * u)
            addLine(cx + (gap + size) * u, cy - (gap + size) * u, cx + gap * u, cy - gap * u)
            addLine(cx - gap * u, cy + gap * u, cx - (gap + size) * u, cy + (gap + size) * u)
        elseif style == "Arrow" then
            addLine(cx - size, cy + size, cx, cy - size)
            addLine(cx, cy - size, cx + size, cy + size)
        elseif style == "Chevron" then
            addLine(cx - size, cy + size * 0.6, cx, cy - size * 0.6)
            addLine(cx, cy - size * 0.6, cx + size, cy + size * 0.6)
        elseif style == "Square" then
            local s = gap + size
            addLine(cx - s, cy - s, cx + s, cy - s)
            addLine(cx + s, cy - s, cx + s, cy + s)
            addLine(cx + s, cy + s, cx - s, cy + s)
            addLine(cx - s, cy + s, cx - s, cy - s)
        elseif style == "Diamond" then
            local s = gap + size
            addLine(cx, cy - s, cx + s, cy)
            addLine(cx + s, cy, cx, cy + s)
            addLine(cx, cy + s, cx - s, cy)
            addLine(cx - s, cy, cx, cy - s)
        elseif style == "Brackets" then
            local s = gap + size
            local t = math.max(2, size * 0.5)
            addLine(cx - s, cy - s, cx - s + t, cy - s)
            addLine(cx - s, cy - s, cx - s, cy - s + t)
            addLine(cx + s, cy - s, cx + s - t, cy - s)
            addLine(cx + s, cy - s, cx + s, cy - s + t)
            addLine(cx - s, cy + s, cx - s + t, cy + s)
            addLine(cx - s, cy + s, cx - s, cy + s - t)
            addLine(cx + s, cy + s, cx + s - t, cy + s)
            addLine(cx + s, cy + s, cx + s, cy + s - t)
        elseif style == "T-Style" then
            addLine(cx - size, cy - gap - size, cx + size, cy - gap - size)
            addLine(cx, cy - gap - size, cx, cy + gap + size)
        elseif style == "Cross + Circle" then
            addLine(cx, cy - gap - size, cx, cy - gap)
            addLine(cx, cy + gap, cx, cy + gap + size)
            addLine(cx - gap - size, cy, cx - gap, cy)
            addLine(cx + gap, cy, cx + gap + size, cy)
            addCircle(size, false)
        elseif style == "Cross + Dot" then
            addLine(cx, cy - gap - size, cx, cy - gap)
            addLine(cx, cy + gap, cx, cy + gap + size)
            addLine(cx - gap - size, cy, cx - gap, cy)
            addLine(cx + gap, cy, cx + gap + size, cy)
            addCircle(math.max(1, size * 0.25), true)
        else
            addLine(cx, cy - gap - size, cx, cy - gap)
            addLine(cx, cy + gap, cx, cy + gap + size)
            addLine(cx - gap - size, cy, cx - gap, cy)
            addLine(cx + gap, cy, cx + gap + size, cy)
        end

        for i = lI + 1, #crossLines do
            if crossLines[i] and crossLines[i].Visible then crossLines[i].Visible = false end
        end
        for i = cI + 1, #crossCircles do
            if crossCircles[i] and crossCircles[i].Visible then crossCircles[i].Visible = false end
        end
    end

    local function toggleCrosshair(on)
        disconnect("ESP_CrossLoop")
        if not on then
            updateCrosshair()
            return
        end
        if not hasDrawing then
            toast("Cursor needs the Drawing API (unsupported executor)", "Cursor")
            return
        end
        track("ESP_CrossLoop", LoopConnect(updateCrosshair))
    end

    -- ---------- Kill Character (fires once, from the host's button) ----------
    -- Exposed so the host script's Kill Character button (Players tab -> Player)
    -- can drive it without duplicating the kill logic.
    local function killLocalCharacter()
        local char = LocalPlayer.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        if hum.Health > 0 then
            pcall(function() hum.Health = 0 end)
            pcall(function() hum:TakeDamage(hum.MaxHealth + 1) end)
        end
        if hum.Health > 0 then
            pcall(function() char:BreakJoints() end)
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("Motor6D") then pcall(function() d:Destroy() end) end
            end
        end
    end
    Library.KillCharacter = killLocalCharacter

    -- ---------- Show Speed ----------
    local SPEED_LIMIT = 22.4
    local speedESPs = {}
    local lastSpeedUpdate = 0

    local function destroySpeedEntry(player)
        local entry = speedESPs[player]
        if entry then
            if entry.billboard then pcall(function() entry.billboard:Destroy() end) end
            speedESPs[player] = nil
        end
    end

    local function clearSpeedESP()
        for player in pairs(speedESPs) do destroySpeedEntry(player) end
    end

    local function createSpeedEntry(player, root)
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "NEVERLOSE_Speed"
        billboard.Size = UDim2.fromOffset(170, 16)
        billboard.StudsOffset = Vector3.new(0, 4.4, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = root
        billboard.Parent = getESPFolder()

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(0, 255, 0)
        label.TextStrokeTransparency = 0.25
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.Font = ESP_FONT
        label.TextSize = ESP_NAME_SIZE
        label.Text = "0 studs/s"
        label.Parent = billboard

        local entry = { player = player, root = root, billboard = billboard, label = label, lastSpeed = -1, lastFlagged = false }
        speedESPs[player] = entry
        return entry
    end

    local function updateSpeedESP()
        if flagVal("esp_speed") ~= true then return end
        local now = tick()
        if now - lastSpeedUpdate < 0.1 then return end
        lastSpeedUpdate = now

        local myRoot = getRootPart()
        local myPos = myRoot and myRoot.Position
        local maxDist = flagVal("esp_maxdist") or 500

        for _, player in ipairs(PlayerList) do
            if player ~= LocalPlayer then
                local entry = speedESPs[player]
                local char = player.Character
                local root, hum
                if entry and entry.char == char and entry.root and entry.root.Parent then
                    root = entry.root; hum = entry.hum
                else
                    root = char and char:FindFirstChild("HumanoidRootPart")
                    hum = char and char:FindFirstChildOfClass("Humanoid")
                end
                if not root or not hum or hum.Health <= 0 or not (char and char.Parent) then
                    if entry and entry.billboard.Enabled then entry.billboard.Enabled = false end
                else
                    if not entry or entry.root ~= root or not entry.billboard.Parent then
                        destroySpeedEntry(player); entry = createSpeedEntry(player, root)
                    end
                    entry.char = char; entry.root = root; entry.hum = hum
                    local dist = myPos and (root.Position - myPos).Magnitude or 0
                    local inRange = dist <= maxDist
                    if entry.billboard.Enabled ~= inRange then entry.billboard.Enabled = inRange end
                    if inRange then
                        local v = root.AssemblyLinearVelocity
                        local speed = math.floor(math.sqrt(v.X * v.X + v.Z * v.Z) + 0.5)
                        local flagged = speed > SPEED_LIMIT
                        if entry.lastSpeed ~= speed or entry.lastFlagged ~= flagged then
                            entry.lastSpeed = speed; entry.lastFlagged = flagged
                            if flagged then
                                entry.label.Text = tostring(speed) .. " studs/s (FAST)"
                                entry.label.TextColor3 = Color3.fromRGB(255, 60, 60)
                            else
                                entry.label.Text = tostring(speed) .. " studs/s"
                                entry.label.TextColor3 = Color3.fromRGB(0, 255, 0)
                            end
                        end
                    end
                end
            end
        end
    end

    local function toggleSpeedESP(on)
        disconnect("SpeedESP_Loop")
        if not on then clearSpeedESP(); return end
        track("SpeedESP_Loop", LoopConnect(updateSpeedESP))
        updateSpeedESP()
    end

    -- ---------- Reach ESP ----------
    -- When a player hits us we measure how far away they were (in studs) and
    -- float the number over their head: green for a normal hit, red once the
    -- reach passes REACH_LIMIT. Our view of their position lags by roughly our
    -- own ping, so before judging the reach we shave off the distance they could
    -- have covered during that delay (ping compensation).
    local REACH_LIMIT = 10        -- studs; a hit past this is flagged red
    local REACH_HOLD = 3          -- seconds a reading stays on screen
    local REACH_VIEW = 60         -- only credit attackers this close
    local REACH_PING_SPEED = 20   -- studs/s assumed while compensating for ping
    local reachESPs = {}
    local reachHealthCon = nil

    local function destroyReachEntry(player)
        local entry = reachESPs[player]
        if entry then
            if entry.billboard then pcall(function() entry.billboard:Destroy() end) end
            reachESPs[player] = nil
        end
    end

    local function clearReachESP()
        for player in pairs(reachESPs) do destroyReachEntry(player) end
        if reachHealthCon then pcall(function() reachHealthCon:Disconnect() end); reachHealthCon = nil end
    end

    local function createReachEntry(player, root)
        local billboard = Instance.new("BillboardGui")
        billboard.Name = "NEVERLOSE_Reach"
        billboard.Size = UDim2.fromOffset(150, 16)
        billboard.StudsOffset = Vector3.new(0, 5.6, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = root
        billboard.Enabled = false
        billboard.Parent = getESPFolder()

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(0, 255, 0)
        label.TextStrokeTransparency = 0.2
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.Font = ESP_FONT
        label.TextSize = ESP_NAME_SIZE
        label.Text = ""
        label.Parent = billboard

        local entry = { player = player, root = root, billboard = billboard, label = label, expires = 0 }
        reachESPs[player] = entry
        return entry
    end

    -- our own ping in milliseconds (client -> server round trip)
    local function myPingMs()
        local ok, ping = pcall(function() return LocalPlayer:GetNetworkPing() end)
        if ok and type(ping) == "number" then return ping * 1000 end
        return 0
    end

    local function onReachHit()
        if flagVal("esp_reach") ~= true then return end
        local myRoot = getRootPart()
        if not myRoot then return end
        local myPos = myRoot.Position

        -- whoever hit us is the nearest other player still standing
        local bestPlayer, bestDist
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local char = player.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if root and hum and hum.Health > 0 then
                    local d = (root.Position - myPos).Magnitude
                    if d <= REACH_VIEW and (not bestDist or d < bestDist) then bestPlayer, bestDist = player, d end
                end
            end
        end
        if not bestPlayer then return end

        -- during our ping the attacker's real position can be up to
        -- (ping * speed) studs off from the one we can see, so subtract that
        local lagStuds = (myPingMs() / 1000) * REACH_PING_SPEED
        local reach = math.max(0, bestDist - lagStuds)
        local flagged = reach > REACH_LIMIT

        local root = bestPlayer.Character and bestPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local entry = reachESPs[bestPlayer]
        if not entry or entry.root ~= root or not entry.billboard.Parent then
            destroyReachEntry(bestPlayer); entry = createReachEntry(bestPlayer, root)
        end
        entry.root = root
        entry.billboard.Adornee = root
        entry.billboard.Enabled = true
        entry.expires = tick() + REACH_HOLD
        entry.label.Text = string.format("%.1f studs%s", reach, flagged and "  REACH" or "")
        entry.label.TextColor3 = flagged and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(0, 255, 0)
    end

    -- switches readings off once they expire
    local function updateReachESP()
        local now = tick()
        for player, entry in pairs(reachESPs) do
            if entry.billboard and entry.billboard.Parent then
                if now >= entry.expires and entry.billboard.Enabled then entry.billboard.Enabled = false end
            else
                reachESPs[player] = nil
            end
        end
    end

    local function hookReachHealth()
        if reachHealthCon then reachHealthCon:Disconnect(); reachHealthCon = nil end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        local last = hum.Health
        reachHealthCon = hum.HealthChanged:Connect(function(h)
            if h < last then onReachHit() end
            last = h
        end)
    end

    local function toggleReachESP(on)
        disconnect("ReachESP_Loop")
        disconnect("ReachESP_Char")
        if not on then
            clearReachESP()
            return
        end
        hookReachHealth()
        track("ReachESP_Char", LocalPlayer.CharacterAdded:Connect(function()
            task.wait(0.3)
            if flagVal("esp_reach") == true then hookReachHealth() end
        end))
        track("ReachESP_Loop", LoopConnect(updateReachESP))
    end

    -- ---------- Admin detection ----------
    local ADMIN_NAMES = {
        ["porkchop12309"]   = "Porkchop12309",
        ["darkmageofjerome"] = "DarkMageOfJerome",
        ["lukedamand4"]     = "Lukedamand4",
        ["goturskull"]      = "GotUrSkull",
        ["liedyou"]         = "LiedYou",
    }
    local function isAdmin(plr)
        if not plr then return false end
        local lower = string.lower(plr.Name)
        if ADMIN_NAMES[lower] then return true end
        if plr.DisplayName and ADMIN_NAMES[string.lower(plr.DisplayName)] then return true end
        return false
    end
    local function getAdminName(plr)
        if not plr then return "Admin" end
        local lower = string.lower(plr.Name)
        if ADMIN_NAMES[lower] then return ADMIN_NAMES[lower] end
        if plr.DisplayName and ADMIN_NAMES[string.lower(plr.DisplayName)] then return ADMIN_NAMES[string.lower(plr.DisplayName)] end
        return plr.Name
    end

    local adminChamActive = false
    local function removeCham(character)
        if not character then return end
        for _, n in ipairs({ "NEVERLOSE_AdminCham", "NEVERLOSE_AdminTag" }) do
            local o = character:FindFirstChild(n)
            if o then pcall(function() o:Destroy() end) end
        end
    end
    local function applyCham(character)
        if not adminChamActive or not character or not character.Parent then return end
        local root = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
        if not root or character:FindFirstChild("NEVERLOSE_AdminCham") then return end

        local highlight = Instance.new("Highlight")
        highlight.Name = "NEVERLOSE_AdminCham"
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
        highlight.FillTransparency = 0.5
        highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Adornee = character
        highlight.Parent = character

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "NEVERLOSE_AdminTag"
        billboard.Size = UDim2.fromOffset(80, 24)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = root
        billboard.Parent = character

        local label = Instance.new("TextLabel")
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.TextSize = 14
        label.TextColor3 = Color3.fromRGB(255, 0, 0)
        label.TextStrokeTransparency = 0.2
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.Text = "Mod"
        label.Parent = billboard
    end

    local function setAdminCham(on)
        adminChamActive = on
        disconnect("AdminChamJoin")
        if not on then
            for _, plr in ipairs(PlayerList) do removeCham(plr.Character) end
            return
        end
        for _, plr in ipairs(PlayerList) do
            if isAdmin(plr) and plr.Character then applyCham(plr.Character) end
        end
        track("AdminChamJoin", Players.PlayerAdded:Connect(function(plr)
            if isAdmin(plr) and adminChamActive then
                plr.CharacterAdded:Connect(function(char) task.wait(0.1); applyCham(char) end)
                if plr.Character then applyCham(plr.Character) end
            end
        end))
    end

    local function valueReferencesMe(value)
        if typeof(value) == "Instance" then
            return value == LocalPlayer or (LocalPlayer.Character ~= nil and value == LocalPlayer.Character)
        elseif type(value) == "string" then
            return value == LocalPlayer.Name or value == tostring(LocalPlayer.UserId)
        elseif type(value) == "number" then
            return value == LocalPlayer.UserId
        end
        return false
    end

    local function getAdminSpectatingMe()
        for _, admin in ipairs(PlayerList) do
            if admin ~= LocalPlayer and isAdmin(admin) then
                local ok, attrs = pcall(function() return admin:GetAttributes() end)
                if ok and type(attrs) == "table" then
                    for _, v in pairs(attrs) do
                        if valueReferencesMe(v) then return getAdminName(admin) end
                    end
                end
                for _, obj in ipairs(admin:GetDescendants()) do
                    if obj:IsA("ObjectValue") or obj:IsA("StringValue") or obj:IsA("NumberValue") or obj:IsA("IntValue") then
                        if valueReferencesMe(obj.Value) then return getAdminName(admin) end
                    end
                end
            end
        end
        return nil
    end

    local spectateAlertActive, spectateLastAlert = false, 0
    local function setSpectateAlert(on)
        spectateAlertActive = on
        disconnect("AdminSpectate_Loop")
        if not on then return end
        spectateLastAlert = 0
        track("AdminSpectate_Loop", LoopConnect(function()
            if not spectateAlertActive then return end
            local now = tick()
            if now - spectateLastAlert < 4 then return end
            local ok, who = pcall(getAdminSpectatingMe)
            if ok and who then
                spectateLastAlert = now
                toast(who .. " may be spectating you!", "SPECTATE ALERT")
            end
        end))
    end

    local function joinLowPingServer()
        local placeId, jobId = game.PlaceId, game.JobId
        local ok, result = pcall(function()
            return game:HttpGet("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?limit=100")
        end)
        if not ok or not result then toast("Failed to fetch server list.", "Switch Server"); return end
        local ok2, decoded = pcall(function() return HttpService:JSONDecode(result) end)
        if not ok2 or type(decoded) ~= "table" or not decoded.data then
            toast("Failed to parse server list.", "Switch Server"); return
        end
        local servers = {}
        for _, s in ipairs(decoded.data) do
            if type(s) == "table" and s.id and s.id ~= jobId and s.playing and s.maxPlayers then
                if s.playing < s.maxPlayers and s.playing > 0 then table.insert(servers, s) end
            end
        end
        if #servers == 0 then toast("No alternative servers found.", "Switch Server"); return end
        table.sort(servers, function(a, b) return (a.ping or 999) < (b.ping or 999) end)
        local best = servers[1]
        toast("Teleporting to a new server...", "Switch Server")
        task.wait(0.5)
        pcall(function() TeleportService:TeleportToPlaceInstance(placeId, best.id, LocalPlayer) end)
    end

    local function setServerHop(on)
        disconnect("AdminHopJoin")
        if not on then return end
        for _, plr in ipairs(PlayerList) do
            if plr ~= LocalPlayer and isAdmin(plr) then
                toast(getAdminName(plr) .. " is already in the server!", "ADMIN PRESENT")
                task.spawn(joinLowPingServer)
                break
            end
        end
        track("AdminHopJoin", Players.PlayerAdded:Connect(function(plr)
            if isAdmin(plr) and flagVal("esp_admin_hop") == true then
                task.spawn(joinLowPingServer)
            end
        end))
    end

    -- ---------- Environment ----------
    local targetClockTime
    local function applyClockTime(newTime)
        targetClockTime = newTime
        disconnect("EnvironmentTime")
        if newTime == nil then return end
        pcall(function() Lighting.ClockTime = newTime end)
        track("EnvironmentTime", Lighting:GetPropertyChangedSignal("ClockTime"):Connect(function()
            if targetClockTime ~= nil and Lighting.ClockTime ~= targetClockTime then
                pcall(function() Lighting.ClockTime = targetClockTime end)
            end
        end))
    end

    local function applySelectTime(value)
        if value == "Always Day" then applyClockTime(14)
        elseif value == "Midday" then applyClockTime(12)
        elseif value == "Always Night" then applyClockTime(0)
        else applyClockTime(nil) end
    end

    local function applyFullBright(state)
        pcall(function()
            if state then
                Lighting.Brightness = 1.5
                Lighting.Ambient = Color3.new(0.7, 0.7, 0.7)
                Lighting.OutdoorAmbient = Color3.new(0.8, 0.8, 0.8)
            else
                Lighting.Brightness = 1
                Lighting.Ambient = Color3.new(0.4, 0.4, 0.4)
                Lighting.OutdoorAmbient = Color3.new(0.6, 0.6, 0.6)
            end
        end)
    end

    -- Batched instance watcher: one workspace.DescendantAdded connection shared
    -- by every "snap a property on instances that appear later" feature.
    local InstHandlers, InstQueue, InstScheduled, InstConn = {}, {}, false, nil
    local function instFlush()
        InstScheduled = false
        if #InstQueue == 0 then return end
        local batch = InstQueue
        InstQueue = {}
        local handlers = {}
        for _, h in pairs(InstHandlers) do handlers[#handlers + 1] = h end
        for i = 1, #batch do
            local inst = batch[i]
            for j = 1, #handlers do handlers[j](inst) end
        end
    end
    local function InstRegister(id, handler)
        InstHandlers[id] = handler
        if not InstConn then
            InstConn = workspace.DescendantAdded:Connect(function(inst)
                InstQueue[#InstQueue + 1] = inst
                if not InstScheduled then
                    InstScheduled = true
                    task.defer(instFlush)
                end
            end)
        end
    end
    local function InstUnregister(id)
        InstHandlers[id] = nil
        if next(InstHandlers) == nil then
            if InstConn then InstConn:Disconnect(); InstConn = nil end
            table.clear(InstQueue)
        end
    end

    local function weatherNameMatch(name)
        name = name:lower()
        return name:find("rain") or name:find("snow") or name:find("storm")
            or name:find("fog") or name:find("cloud") or name:find("weather") or name:find("drop")
    end

    local function applyClearWeather(state)
        InstUnregister("ClearWeather")
        local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        local clouds = terrain and terrain:FindFirstChildOfClass("Clouds")

        if state then
            if atmo then pcall(function() atmo.Density = 0; atmo.Haze = 0; atmo.Glare = 0 end) end
            if clouds then pcall(function() clouds.Enabled = false end) end
            pcall(function() Lighting.FogEnd = 100000; Lighting.FogStart = 0 end)
            local function disableIn(parent)
                if not parent then return end
                for _, obj in ipairs(parent:GetDescendants()) do
                    if obj:IsA("ParticleEmitter") and weatherNameMatch(obj.Name) then
                        pcall(function() obj.Enabled = false end)
                    end
                end
            end
            disableIn(workspace)
            disableIn(workspace.CurrentCamera)
            InstRegister("ClearWeather", function(desc)
                if flagVal("espenv_clearweather") == true and desc:IsA("ParticleEmitter") and weatherNameMatch(desc.Name) then
                    pcall(function() desc.Enabled = false end)
                end
            end)
        else
            if atmo then pcall(function() atmo.Density = 0.3; atmo.Haze = 0 end) end
            if clouds then pcall(function() clouds.Enabled = true end) end
        end
    end

    -- ============================================================
    -- Performance / lag helpers (ported from URIEL's Visuals tab)
    -- ============================================================

    -- Master performance switch (Boost Performance / Throttle Updates).
    local function LowGraphics()
        if flagVal("nl_throttle") == true then return true end
        return flagVal("perf_lowgraphics") == true
    end

    -- ---------- lighting authority ----------
    local LightOrig, PostOrig, PostGuards, RefreshingLighting = nil, setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" }), false
    local HEAVY_POST = {
        DepthOfFieldEffect = true, SunRaysEffect = true, BloomEffect = true,
        ColorCorrectionEffect = true, MotionBlurEffect = true,
    }
    local function RefreshLighting()
        if RefreshingLighting then return end
        RefreshingLighting = true
        if not LightOrig then
            LightOrig = {
                GlobalShadows = Lighting.GlobalShadows,
                EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
                EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
            }
        end
        local boost = LowGraphics() == true
        local killAll = flagVal("perf_disableeffects") == true
        local killHeavy = flagVal("nl_killheavy") == true
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") then
                local wantOff = boost or killAll or (killHeavy and HEAVY_POST[v.ClassName] == true)
                if wantOff then
                    if PostOrig[v] == nil then PostOrig[v] = v.Enabled end
                    if v.Enabled then pcall(function() v.Enabled = false end) end
                    if not PostGuards[v] then
                        PostGuards[v] = v:GetPropertyChangedSignal("Enabled"):Connect(function()
                            if v.Enabled then RefreshLighting() end
                        end)
                    end
                else
                    local original = PostOrig[v]
                    if original ~= nil then
                        PostOrig[v] = nil
                        pcall(function() v.Enabled = original end)
                    end
                    local guard = PostGuards[v]
                    if guard then guard:Disconnect(); PostGuards[v] = nil end
                end
            end
        end
        local noShadows = flagVal("perf_noshadows") == true
        local noFog = flagVal("perf_nofog") == true
        local fullbright = flagVal("espenv_fullbright") == true
        Lighting.GlobalShadows = (not (boost or noShadows or noFog or fullbright)) and LightOrig.GlobalShadows or false
        Lighting.EnvironmentDiffuseScale = boost and 0 or LightOrig.EnvironmentDiffuseScale
        Lighting.EnvironmentSpecularScale = boost and 0 or LightOrig.EnvironmentSpecularScale
        RefreshingLighting = false
    end

    local function ApplyCharacterShadows(character, castShadow)
        if not character then return end
        pcall(function()
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then part.CastShadow = castShadow end
            end
        end)
    end
    local function setPlayerShadows(castShadow)
        for _, player in ipairs(PlayerList) do ApplyCharacterShadows(player.Character, castShadow) end
    end

    -- ---------- Uncap FPS ----------
    local function setUncapFPS(on)
        -- Uncapping a phone to 240 fps just cooks the SoC until it thermally
        -- throttles back down into stutter, so mobile tops out at 120 instead.
        local mobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
        local cap = on and (mobile and 120 or 240) or 60
        pcall(function()
            if typeof(setfpscap) == "function" then setfpscap(cap)
            elseif typeof(set_fps_cap) == "function" then set_fps_cap(cap)
            elseif typeof(setfps) == "function" then setfps(cap) end
        end)
        pcall(function() setfflag("TaskSchedulerTargetFps", tostring(cap)) end)
    end

    -- ---------- Disable Render Fog ----------
    local function setDisableFog(state)
        RefreshLighting()
        pcall(function()
            if state then
                Lighting.FogEnd = 100000
                Lighting.FogStart = 0
                Lighting.FogColor = Color3.new(1, 1, 1)
            else
                Lighting.FogEnd = 1000
                Lighting.FogStart = 50
                Lighting.FogColor = Color3.new(0.5, 0.6, 0.7)
            end
        end)
        disconnect("DisableRenderFog_PlayerAdded")
        for name in pairs(Connections) do
            if typeof(name) == "string" and name:match("^DisableRenderFog_CharAdded") then disconnect(name) end
        end
        if state then
            setPlayerShadows(false)
            local function hookPlayerShadows(player)
                if not player then return end
                local connName = "DisableRenderFog_CharAdded_" .. tostring(player.UserId or player.Name)
                disconnect(connName)
                track(connName, player.CharacterAdded:Connect(function(char)
                    if flagVal("perf_nofog") == true then ApplyCharacterShadows(char, false) end
                end))
            end
            track("DisableRenderFog_PlayerAdded", Players.PlayerAdded:Connect(hookPlayerShadows))
            for _, player in ipairs(PlayerList) do hookPlayerShadows(player) end
        else
            setPlayerShadows(true)
        end
    end

    -- ---------- Disable All Shadows ----------
    local ShadowRestore = setmetatable({}, { __mode = "k" })
    local function setDisableShadows(state)
        InstUnregister("DisableShadows")
        RefreshLighting()
        local function killShadow(v)
            if v:IsA("BasePart") then
                ShadowRestore[v] = v.CastShadow
                pcall(function() v.CastShadow = false end)
            elseif v:IsA("Light") then
                ShadowRestore[v] = v.Shadows
                pcall(function() v.Shadows = false end)
            end
        end
        if state then
            task.spawn(function()
                local descendants = workspace:GetDescendants()
                for i = 1, #descendants do
                    if flagVal("perf_noshadows") ~= true then break end
                    killShadow(descendants[i])
                    if i % 1024 == 0 then task.wait() end
                end
            end)
            InstRegister("DisableShadows", function(v)
                if flagVal("perf_noshadows") ~= true then return end
                killShadow(v)
            end)
        else
            for part, original in pairs(ShadowRestore) do
                pcall(function()
                    if part and part.Parent then
                        if part:IsA("BasePart") then part.CastShadow = original
                        elseif part:IsA("Light") then part.Shadows = original end
                    end
                end)
            end
            table.clear(ShadowRestore)
        end
    end

    local function setDisableEffects() RefreshLighting() end
    local function setBoost() RefreshLighting() end
    local function setKillHeavy() RefreshLighting() end

    -- ---------- Flat Materials / Low Textures ----------
    local MatTexQuality, MatTexMesh, MatTexDecoration = nil, nil, nil
    local MatTexClasses = { MeshPart = true, Part = true, WedgePart = true, CornerWedgePart = true, TrussPart = true }
    local MatTexStrip = { SurfaceAppearance = true, Texture = true, Decal = true }
    local function MatTexSimplify(v)
        if not v or not v.Parent then return end
        local c = v.ClassName
        if MatTexClasses[c] then
            if v.Material ~= Enum.Material.Plastic then
                pcall(function() v.Material = Enum.Material.Plastic; v.Reflectance = 0 end)
            end
        elseif MatTexStrip[c] then
            pcall(v.Destroy, v)
        end
    end
    local function MatTexApply(state)
        InstUnregister("MatTex")
        pcall(function()
            if state then
                if MatTexQuality == nil then MatTexQuality = settings().Rendering.QualityLevel end
                if MatTexMesh == nil then MatTexMesh = settings().Rendering.MeshPartDetailLevel end
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
                settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level00
            else
                settings().Rendering.QualityLevel = MatTexQuality or Enum.QualityLevel.Automatic
                settings().Rendering.MeshPartDetailLevel = MatTexMesh or Enum.MeshPartDetailLevel.Automatic
                MatTexQuality, MatTexMesh = nil, nil
            end
        end)
        pcall(function()
            local terrain = workspace:FindFirstChildOfClass("Terrain")
            if terrain and sethiddenproperty then
                if state then
                    if MatTexDecoration == nil then
                        local ok, val = pcall(function() return terrain.Decoration end)
                        MatTexDecoration = ok and val or true
                    end
                    sethiddenproperty(terrain, "Decoration", false)
                elseif MatTexDecoration ~= nil then
                    sethiddenproperty(terrain, "Decoration", MatTexDecoration)
                    MatTexDecoration = nil
                end
            end
        end)
        if not state then return end
        task.spawn(function()
            local descendants = workspace:GetDescendants()
            for i = 1, #descendants do
                if flagVal("perf_mattex") ~= true then break end
                MatTexSimplify(descendants[i])
                if i % 1024 == 0 then task.wait() end
            end
        end)
        InstRegister("MatTex", function(v)
            if flagVal("perf_mattex") ~= true then return end
            local c = v.ClassName
            if MatTexClasses[c] or MatTexStrip[c] then MatTexSimplify(v) end
        end)
    end

    -- ---------- No Water Blur ----------
    local function setNoWaterBlur(state)
        disconnect("NoWaterBlur_ChildAdded")
        disconnect("NoWaterBlur_BlurChanged")
        local waterBlur = Lighting:FindFirstChild("waterBlur")
        if state then
            local function disableBlur(child)
                if child and child.Name == "waterBlur" then
                    pcall(function() child.Enabled = false end)
                    disconnect("NoWaterBlur_BlurChanged")
                    track("NoWaterBlur_BlurChanged", child:GetPropertyChangedSignal("Enabled"):Connect(function()
                        if flagVal("perf_nowaterblur") == true and child.Enabled then
                            pcall(function() child.Enabled = false end)
                        end
                    end))
                end
            end
            if waterBlur then disableBlur(waterBlur) end
            track("NoWaterBlur_ChildAdded", Lighting.ChildAdded:Connect(disableBlur))
        elseif waterBlur then
            pcall(function() waterBlur.Enabled = true end)
        end
    end

    -- ---------- No Grass ----------
    local function setNoGrass(state)
        if state then
            pcall(function()
                local terrain = workspace:FindFirstChildOfClass("Terrain")
                if not terrain then
                    repeat task.wait() until workspace:FindFirstChildOfClass("Terrain")
                    terrain = workspace:FindFirstChildOfClass("Terrain")
                end
                if sethiddenproperty then sethiddenproperty(terrain, "Decoration", false) end
            end)
        else
            pcall(function()
                local terrain = workspace:FindFirstChildOfClass("Terrain")
                if terrain then
                    if sethiddenproperty then sethiddenproperty(terrain, "Decoration", true)
                    else terrain.Decoration = true end
                end
            end)
        end
    end

    -- ---------- Disable Fire Effects ----------
    local FIRE_CLASSES = { Fire = true, Sparkles = true, Smoke = true }
    local fireOrig = setmetatable({}, { __mode = "k" })
    local fireWatchers, fireArmed = {}, {}
    local REMOVE_PATHS = {
        { game:GetService("ReplicatedStorage"), { "Other" } },
        { game:GetService("ReplicatedStorage"), { "Particles" } },
        { game:GetService("StarterPlayer"), { "StarterPlayerScripts" } },
    }
    local function disableFire(v)
        if not v or not FIRE_CLASSES[v.ClassName] then return end
        if fireOrig[v] == nil then fireOrig[v] = v.Enabled end
        pcall(function() v.Enabled = false end)
    end
    local function resolveFrom(entry)
        local node = entry[1]
        for _, name in ipairs(entry[2]) do
            if not node then return nil end
            node = node:FindFirstChild(name)
        end
        return node
    end
    local function armFireWatchers()
        for i = 1, #REMOVE_PATHS do
            local key = "RemoveEmitters_" .. i
            local container = resolveFrom(REMOVE_PATHS[i])
            if container and not fireArmed[key] then
                for _, child in ipairs(container:GetChildren()) do
                    if FIRE_CLASSES[child.ClassName] then pcall(child.Destroy, child) end
                end
                fireWatchers[key] = container.ChildAdded:Connect(function(child)
                    if flagVal("perf_noemitters") == true and FIRE_CLASSES[child.ClassName] then
                        pcall(child.Destroy, child)
                    end
                end)
                fireArmed[key] = true
            end
        end
    end
    local function setRemoveEmitters(state)
        InstUnregister("RemoveEmitters")
        disconnect("RemoveEmitters_Lighting")
        for key, conn in pairs(fireWatchers) do
            pcall(function() conn:Disconnect() end)
            fireWatchers[key] = nil
        end
        table.clear(fireArmed)
        if state then
            task.spawn(function()
                local containers = { workspace, Lighting }
                for _, container in ipairs(containers) do
                    local descendants = container:GetDescendants()
                    for i = 1, #descendants do
                        if flagVal("perf_noemitters") ~= true then break end
                        disableFire(descendants[i])
                        if i % 1024 == 0 then task.wait() end
                    end
                end
            end)
            InstRegister("RemoveEmitters", function(v)
                if flagVal("perf_noemitters") == true and FIRE_CLASSES[v.ClassName] then disableFire(v) end
            end)
            track("RemoveEmitters_Lighting", Lighting.ChildAdded:Connect(function(v)
                if flagVal("perf_noemitters") == true and FIRE_CLASSES[v.ClassName] then disableFire(v) end
            end))
            armFireWatchers()
        else
            for v, wasEnabled in pairs(fireOrig) do
                if v and v.Parent and wasEnabled then pcall(function() v.Enabled = true end) end
            end
            table.clear(fireOrig)
        end
    end

    -- The Player/Environment/Performance subtabs and their effect helpers live
    -- in their own function: buildESP already declares close to Luau's hard cap
    -- of 200 locals per function, so keeping this tail separate stops the whole
    -- library from failing to compile ("too many local variables").
    local function buildPlayerAndPerfTabs()
    -- ---------- Remove Particles ----------
    local PARTICLE_CLASSES = {
        ParticleEmitter = true, Fire = true, Smoke = true, Sparkles = true, Trail = true, Beam = true,
    }
    local particleOrig = setmetatable({}, { __mode = "k" })
    local function disableParticle(v)
        if not v or not PARTICLE_CLASSES[v.ClassName] then return end
        if particleOrig[v] == nil then
            particleOrig[v] = { Enabled = v.Enabled, Rate = v:IsA("ParticleEmitter") and v.Rate or nil }
        end
        pcall(function()
            v.Enabled = false
            if v:IsA("ParticleEmitter") then v.Rate = 0; v:Clear() end
        end)
    end
    local function setNoParticles(state)
        InstUnregister("RemoveParticles")
        disconnect("RemoveParticles_Lighting")
        if state then
            task.spawn(function()
                local containers = { workspace, Lighting }
                for _, container in ipairs(containers) do
                    local descendants = container:GetDescendants()
                    for i = 1, #descendants do
                        if flagVal("perf_noparticles") ~= true then break end
                        local v = descendants[i]
                        if v and v.Parent and PARTICLE_CLASSES[v.ClassName] then disableParticle(v) end
                        if i % 1024 == 0 then task.wait() end
                    end
                end
            end)
            InstRegister("RemoveParticles", function(v)
                if flagVal("perf_noparticles") == true and PARTICLE_CLASSES[v.ClassName] then disableParticle(v) end
            end)
            track("RemoveParticles_Lighting", Lighting.ChildAdded:Connect(function(v)
                if flagVal("perf_noparticles") == true and PARTICLE_CLASSES[v.ClassName] then disableParticle(v) end
            end))
        else
            for v, info in pairs(particleOrig) do
                if v and v.Parent then
                    pcall(function()
                        if info.Enabled ~= nil then v.Enabled = info.Enabled end
                        if info.Rate ~= nil and v:IsA("ParticleEmitter") then v.Rate = info.Rate end
                    end)
                end
            end
            table.clear(particleOrig)
        end
    end

    -- ---------- Low Quality Level ----------
    local lqQuality, lqMesh = nil, nil
    local function setLowQuality(state)
        pcall(function()
            if state then
                if lqQuality == nil then lqQuality = settings().Rendering.QualityLevel end
                if lqMesh == nil then lqMesh = settings().Rendering.MeshPartDetailLevel end
                settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
                settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level00
            else
                settings().Rendering.QualityLevel = lqQuality or Enum.QualityLevel.Automatic
                settings().Rendering.MeshPartDetailLevel = lqMesh or Enum.MeshPartDetailLevel.Automatic
                lqQuality, lqMesh = nil, nil
            end
        end)
    end

    -- ---------- Block Remote Spam (shares COMBAT's __namecall chain) ----------
    local RemoteSpamWindow, RemoteSpamLimit = {}, 150
    local function RemoteSpamHook(previous, ...)
        local self = ...
        local method = getnamecallmethod()
        if method == "FireServer" or method == "InvokeServer" then
            local now = tick()
            local entry = RemoteSpamWindow[self]
            if not entry or now - entry.t > 1 then
                RemoteSpamWindow[self] = { t = now, n = 1 }
            else
                entry.n += 1
                if entry.n > RemoteSpamLimit then return nil end
            end
        end
        return previous(...)
    end
    local function setBlockRemoteSpam(state)
        if not (type(NamecallAPI) == "table" and NamecallAPI.add) then return end
        if state then NamecallAPI.add(RemoteSpamHook) else NamecallAPI.remove(RemoteSpamHook) end
    end

    -- ---------- Ping Spoofer ----------
    local function setPingSpoofer(state)
        local spoofer = getgenv().PingSpoofer
        if not spoofer then
            spoofer = { SpoofPing = state, StartOfPingSpoofer = 31, EndOfPingSpoofer = 69 }
            getgenv().PingSpoofer = spoofer
        else
            spoofer.SpoofPing = state
        end
        if state and not spoofer.Hooked then
            spoofer.Hooked = true
            pcall(function()
                for _, v in pairs(game.CoreGui.RobloxGui.PerformanceStats:GetChildren()) do
                    if v.Name == "PS_Button" and v.StatsMiniTextPanelClass.TitleLabel.Text == "Ping" then
                        local memory = v.StatsMiniTextPanelClass.ValueLabel
                        memory:GetPropertyChangedSignal("Text"):Connect(function()
                            local active = getgenv().PingSpoofer
                            if active and active.SpoofPing then
                                memory.Text = (math.random(active.StartOfPingSpoofer, active.EndOfPingSpoofer) * 1.23) .. " ms"
                            end
                        end)
                    end
                end
            end)
        end
    end

    -- ---------- Disable Atmosphere (+ flat grey sky) ----------
    local GreySkySaved, GreySkyLight, GreySkyCreated = nil, nil, false
    local function GreySkyOn(lighting)
        local faces = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" }
        local grey = Color3.fromRGB(128, 128, 128)
        local sky = lighting:FindFirstChildOfClass("Sky")
        if not sky then
            sky = Instance.new("Sky")
            sky.Name = "TSG_GreySky"
            sky.Parent = lighting
            GreySkyCreated = true
        end
        local savedFaces = {}
        for _, face in ipairs(faces) do
            savedFaces[face] = sky[face]
            sky[face] = ""
        end
        GreySkySaved = { sky = sky, faces = savedFaces, bodies = sky.CelestialBodiesShown, stars = sky.StarCount }
        sky.CelestialBodiesShown = false
        sky.StarCount = 0
        GreySkyLight = {
            Ambient = lighting.Ambient, OutdoorAmbient = lighting.OutdoorAmbient,
            Top = lighting.ColorShift_Top, Bottom = lighting.ColorShift_Bottom,
        }
        lighting.Ambient = grey
        lighting.OutdoorAmbient = grey
        lighting.ColorShift_Top = grey
        lighting.ColorShift_Bottom = grey
    end
    local function GreySkyOff(lighting)
        local saved = GreySkySaved
        if saved and saved.sky and saved.sky.Parent then
            local sky = saved.sky
            for face, value in pairs(saved.faces) do sky[face] = value end
            sky.CelestialBodiesShown = saved.bodies
            sky.StarCount = saved.stars
        end
        GreySkySaved = nil
        if GreySkyCreated then
            local made = lighting:FindFirstChild("TSG_GreySky")
            if made then made:Destroy() end
            GreySkyCreated = false
        end
        local light = GreySkyLight
        if light then
            lighting.Ambient = light.Ambient
            lighting.OutdoorAmbient = light.OutdoorAmbient
            lighting.ColorShift_Top = light.Top
            lighting.ColorShift_Bottom = light.Bottom
            GreySkyLight = nil
        end
    end
    local savedAtm, savedClouds = nil, nil
    local function setDisableAtmosphere(state)
        pcall(function()
            local atm = Lighting:FindFirstChildOfClass("Atmosphere")
            local clouds = Lighting:FindFirstChildOfClass("Clouds")
            if state then
                if atm then
                    savedAtm = { Density = atm.Density, Haze = atm.Haze, Glare = atm.Glare, Offset = atm.Offset }
                    atm.Density = 0; atm.Haze = 0; atm.Glare = 0
                end
                if clouds then savedClouds = clouds.Enabled; clouds.Enabled = false end
                GreySkyOn(Lighting)
            else
                if atm and savedAtm then
                    atm.Density = savedAtm.Density; atm.Haze = savedAtm.Haze
                    atm.Glare = savedAtm.Glare; atm.Offset = savedAtm.Offset
                    savedAtm = nil
                end
                if clouds and savedClouds ~= nil then clouds.Enabled = savedClouds; savedClouds = nil end
                GreySkyOff(Lighting)
            end
        end)
    end

    -- ---------- Reduce Streaming Distance ----------
    local savedStreamRadius = nil
    local function setReduceStreaming(state)
        pcall(function()
            if state then
                savedStreamRadius = workspace.StreamingTargetRadius
                workspace.StreamingTargetRadius = math.min(savedStreamRadius, 256)
            elseif savedStreamRadius then
                workspace.StreamingTargetRadius = savedStreamRadius
                savedStreamRadius = nil
            end
        end)
    end

    -- ---------- Throttle Updates ----------
    local function setThrottle() RefreshLighting() end

    -- ---------- GC Hint ----------
    local gcConn, gcAcc, gcBase = nil, 0, 0
    local GC_CHECK_EVERY = 5     -- seconds between memory samples
    local GC_GROWTH_MB   = 24    -- only collect after this much growth (MB)
    local function setGCHint(state)
        if gcConn then gcConn:Disconnect(); gcConn = nil end
        if not state then return end
        gcAcc = 0
        gcBase = collectgarbage("count") / 1024
        gcConn = LoopConnect(function(dt)
            gcAcc = gcAcc + dt
            if gcAcc < GC_CHECK_EVERY then return end
            gcAcc = 0
            local used = collectgarbage("count") / 1024
            if used - gcBase >= GC_GROWTH_MB then
                pcall(function() collectgarbage("step") end)
                gcBase = used
            end
        end)
    end

    -- ============================================================
    -- UI
    -- ============================================================
    local playerSub = Tab:AddSubtab("Player")
    local espG = playerSub:AddGroup("PLAYER ESP", IconSet.ghost, "Left", 150)
    espG:AddCheckbox({ Name = "Enabled", Flag = "esp_player", Notify = false,
        Color = Color3.fromRGB(255, 255, 255), ColorFlag = "esp_player_col",
        Callback = function(v) if ready then togglePlayerESP(v) end end })
    espG:AddCheckbox({ Name = "Show Distance", Flag = "esp_dist", Notify = false,
        Color = Color3.fromRGB(255, 255, 255), ColorFlag = "esp_dist_col",
        Callback = function(v) if ready then updateAllESP() end end })
    espG:AddCheckbox({ Name = "Box ESP", Flag = "esp_box", Notify = false,
        Color = Color3.fromRGB(255, 255, 255), ColorFlag = "esp_box_col",
        Callback = function(v) if ready then updateESPDrawings() end end })
    espG:AddCheckbox({ Name = "Corner Box", Flag = "esp_corner", Notify = false,
        Color = Color3.fromRGB(255, 255, 255), ColorFlag = "esp_corner_col",
        Callback = function(v) if ready then updateESPDrawings() end end })
    espG:AddCheckbox({ Name = "Skeleton", Flag = "esp_skeleton", Notify = false,
        Color = Color3.fromRGB(255, 255, 255), ColorFlag = "esp_skeleton_col",
        Callback = function(v) if ready then updateESPDrawings() end end })
    espG:AddCheckbox({ Name = "Tracers", Flag = "esp_tracer", Notify = false,
        Color = Color3.fromRGB(255, 255, 255), ColorFlag = "esp_tracer_col",
        Callback = function(v) if ready then updateESPDrawings() end end })
    espG:AddCheckbox({ Name = "Dots", Flag = "esp_dot", Notify = false,
        Color = Color3.fromRGB(255, 255, 255), ColorFlag = "esp_dot_col",
        Callback = function(v) if ready then updateESPDrawings() end end })
    espG:AddCheckbox({ Name = "Health Bar", Flag = "esp_health", Notify = false,
        Color = Color3.fromRGB(0, 255, 0), ColorFlag = "esp_health_col",
        Callback = function(v) if ready then updateESPDrawings() end end })
    espG:AddCheckbox({ Name = "Show Speed", Flag = "esp_speed", Notify = false,
        Callback = function(v) if ready then toggleSpeedESP(v) end end })
    espG:AddCheckbox({ Name = "Admin Check FX", Flag = "esp_admincheck", Notify = false,
        Callback = function(v) if ready then toggleAdminCheck(v) end end })
    espG:AddCheckbox({ Name = "Reach ESP", Flag = "esp_reach", Notify = false,
        Callback = function(v) if ready then toggleReachESP(v) end end })
    espG:AddSlider({ Name = "Box Thickness", Min = 1, Max = 5, Default = 1, Flag = "esp_box_thick",
        Callback = function(v) if ready then updateESPDrawings() end end })

    -- CURSOR (centered crosshair; sits above the Admin alert panel)
    local crossG = playerSub:AddGroup("CURSOR", IconSet.crosshairs, "Right", 220)
    crossG:AddCheckbox({ Name = "Enabled", Flag = "esp_cross", Notify = false,
        Color = Color3.fromRGB(255, 255, 255), ColorFlag = "esp_cross_col",
        Callback = function(v) if ready then toggleCrosshair(v) end end })
    crossG:AddDropdown({ Name = "Style", Items = { "Cross", "Dot", "X", "Circle", "Cross + Dot", "Circle + Dot", "Cross + Circle", "Square", "Diamond", "Brackets", "Chevron", "T-Style" }, Default = "Cross", Flag = "esp_cross_style",
        Callback = function() if ready then updateCrosshair() end end })
    crossG:AddSlider({ Name = "Size", Min = 1, Max = 40, Default = 8, Flag = "esp_cross_size",
        Callback = function() if ready then updateCrosshair() end end })
    crossG:AddSlider({ Name = "Gap", Min = 0, Max = 20, Default = 4, Flag = "esp_cross_gap",
        Callback = function() if ready then updateCrosshair() end end })
    crossG:AddSlider({ Name = "Thickness", Min = 1, Max = 5, Default = 1, Flag = "esp_cross_thick",
        Callback = function() if ready then updateCrosshair() end end })

    -- ADMIN ALERT (sits below the Cursor panel)
    local admG = playerSub:AddGroup("Admin alert", IconSet.crown, "Right", 150)
    admG:AddCheckbox({ Name = "Highlight Admin", Flag = "esp_admin_cham", Notify = false,
        Callback = function(v) if ready then setAdminCham(v) end end })
    admG:AddCheckbox({ Name = "Alert Admin Spectates", Flag = "esp_admin_spectate", Notify = false,
        Callback = function(v) if ready then setSpectateAlert(v) end end })
    admG:AddCheckbox({ Name = "Server Hop on Admin", Flag = "esp_admin_hop", Notify = false,
        Callback = function(v) if ready then setServerHop(v) end end })
    admG:AddSlider({ Name = "Max Distance", Min = 50, Max = 2000, Default = 500, Suffix = "m", Flag = "esp_maxdist" })

    local perfSub = Tab:AddSubtab("Performance")

    local fpsG = perfSub:AddGroup("FPS BOOSTER", IconSet.feather, "Left", 230)
    fpsG:AddCheckbox({ Name = "Flat Materials / Low Textures", Flag = "perf_mattex", Notify = false,
        Callback = function(v) if ready then MatTexApply(v) end end })
    fpsG:AddCheckbox({ Name = "Disable Render Fog", Flag = "perf_nofog", Notify = false,
        Callback = function(v) if ready then setDisableFog(v) end end })
    fpsG:AddCheckbox({ Name = "No Water Blur", Flag = "perf_nowaterblur", Notify = false,
        Callback = function(v) if ready then setNoWaterBlur(v) end end })
    fpsG:AddCheckbox({ Name = "No Grass", Flag = "perf_nograss", Notify = false,
        Callback = function(v) if ready then setNoGrass(v) end end })
    fpsG:AddCheckbox({ Name = "Disable Fire Effects", Flag = "perf_noemitters", Notify = false,
        Callback = function(v) if ready then setRemoveEmitters(v) end end })

    -- ENVIRONMENT (moved here from the Player subtab; sits above Culling)
    local envG = perfSub:AddGroup("ENVIRONMENT", IconSet.pallet, "Right", 260)
    local selectTimeDD
    envG:AddSlider({ Name = "Control The Hours", Min = 0, Max = 24, Default = 12, Decimals = 1, Flag = "espenv_hours",
        Callback = function(v)
            if not ready then return end
            if selectTimeDD then selectTimeDD:Set("Default") end
            applyClockTime(v)
        end })
    envG:AddCheckbox({ Name = "Clear Weather", Flag = "espenv_clearweather", Notify = false,
        Callback = function(v) if ready then applyClearWeather(v) end end })
    envG:AddCheckbox({ Name = "Full Bright", Flag = "espenv_fullbright", Notify = false,
        Callback = function(v) if ready then applyFullBright(v); RefreshLighting() end end })
    selectTimeDD = envG:AddDropdown({ Name = "Select Time", Items = { "Default", "Always Day", "Midday", "Always Night" }, Default = "Default", Flag = "espenv_time",
        Callback = function(v) if ready then applySelectTime(v) end end })

    local cullG = perfSub:AddGroup("CULLING", IconSet.hammer, "Right", 320)
    cullG:AddCheckbox({ Name = "Uncap FPS", Flag = "perf_uncapfps", Notify = false,
        Callback = function(v) if ready then setUncapFPS(v) end end })
    cullG:AddCheckbox({ Name = "Disable Effects", Flag = "perf_disableeffects", Notify = false,
        Callback = function(v) if ready then setDisableEffects() end end })
    cullG:AddCheckbox({ Name = "Disable All Shadows", Flag = "perf_noshadows", Notify = false,
        Callback = function(v) if ready then setDisableShadows(v) end end })
    cullG:AddCheckbox({ Name = "Remove Particles", Flag = "perf_noparticles", Notify = false,
        Callback = function(v) if ready then setNoParticles(v) end end })
    cullG:AddCheckbox({ Name = "Low Quality Level", Flag = "perf_lowquality", Notify = false,
        Callback = function(v) if ready then setLowQuality(v) end end })
    cullG:AddCheckbox({ Name = "Block Remote Spam", Flag = "perf_blockspam", Notify = false,
        Callback = function(v) if ready then setBlockRemoteSpam(v) end end })
    cullG:AddCheckbox({ Name = "Ping Spoofer", Flag = "perf_ping", Notify = false,
        Callback = function(v) if ready then setPingSpoofer(v) end end })

    local nolagG = perfSub:AddGroup("NO LAG CONFIG", IconSet.pallet, "Left", 230)
    nolagG:AddCheckbox({ Name = "Boost Performance", Flag = "perf_lowgraphics", Notify = false,
        Callback = function(v) if ready then setBoost() end end })
    nolagG:AddCheckbox({ Name = "Disable Atmosphere", Flag = "nl_atmosphere", Notify = false,
        Callback = function(v) if ready then setDisableAtmosphere(v) end end })
    nolagG:AddCheckbox({ Name = "Reduce Streaming Distance", Flag = "nl_streaming", Notify = false,
        Callback = function(v) if ready then setReduceStreaming(v) end end })
    nolagG:AddCheckbox({ Name = "Throttle Updates", Flag = "nl_throttle", Notify = false,
        Callback = function(v) if ready then setThrottle() end end })
    nolagG:AddCheckbox({ Name = "GC Hint", Flag = "nl_gc", Notify = false,
        Callback = function(v) if ready then setGCHint(v) end end })
    -- On by default: Bloom / DepthOfField / SunRays / ColorCorrection / MotionBlur
    -- are full-screen shader passes that run every single frame for the whole
    -- session, whether or not the menu is open. They are the one heat source that
    -- never idles, so we strip them unless the user explicitly wants them back.
    nolagG:AddCheckbox({ Name = "Kill Heavy Post FX", Flag = "nl_killheavy", Notify = false, Default = true,
        Callback = function(v) if ready then setKillHeavy() end end })
    end
    buildPlayerAndPerfTabs()

    -- ---------- deferred setup ----------
    refreshPlayerList()
    track("ESP_PlayerAdded", Players.PlayerAdded:Connect(refreshPlayerList))
    track("ESP_PlayerRemoving", Players.PlayerRemoving:Connect(refreshPlayerList))
    track("AdminJoinNotify", Players.PlayerAdded:Connect(function(plr)
        if isAdmin(plr) then toast(getAdminName(plr) .. " joined the server!", "ADMIN JOINED") end
    end))
    track("LightingAuthority_Added", Lighting.ChildAdded:Connect(function(v)
        if v:IsA("PostEffect") then RefreshLighting() end
    end))

    -- Apply the performance flags once now. The checkboxes set their flags
    -- silently during the build above (their callbacks are gated on `ready`), so
    -- without this the default "Kill Heavy Post FX" would only take effect the
    -- first time the user toggled something. Effects that are already in the
    -- place when we join are not reported by Lighting.ChildAdded, so this is the
    -- only chance to strip them at boot.
    RefreshLighting()
    ready = true
end

Library.BuildESP = buildESP


-- ==== Built-in global chat ==============================================
-- A full-width "Global Chat" board (in its own "Chat" section) plus an
-- optional on-screen button + window. Everyone running this script talks over
-- a public ntfy.sh topic, so messages cross servers. The host just calls
-- Library.BuildChat(Window, Tab, IconSet) and hands in the tab to grow on.
local CHAT_EMOJIS = {
    "😀", "😂", "😎", "😭", "😡", "🥶", "🔥", "💀",
    "👍", "👎", "❤️", "🎉", "✨", "⚔️", "🐐", "💯",
}

local function buildChat(Window, Tab, IconSet)
    if not (Window and Tab) then return end
    IconSet = IconSet or Icons

    -- Shared message bus so the in-menu board and the on-screen window always
    -- show the exact same stream. Both ends subscribe here; both publish
    -- through ChatBus.send(...).
    local ChatBus = { subs = {} }
    function ChatBus.subscribe(fn) ChatBus.subs[#ChatBus.subs + 1] = fn; return fn end
    function ChatBus.push(name, text, isSelf)
        for _, fn in ipairs(ChatBus.subs) do pcall(fn, name, text, isSelf) end
    end
    Library.Chat = ChatBus

    -- ---------- transport (ntfy.sh, script-to-script across servers) ----------
    local NTFY  = "https://ntfy.sh"
    local TOPIC = "nl-justgo-chat-4f9a2c7e"   -- <<< change to your own private topic
    local WHO   = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")"

    -- Remember ids we have already shown so a message (including our own instant
    -- echo) never renders twice.
    local seen, seenCount = {}, 0
    local function remember(id)
        if seen[id] then return false end
        seen[id] = true
        seenCount += 1
        if seenCount > 400 then seen, seenCount = {}, 0 end
        return true
    end

    local hasPost = (syn and syn.request) or (http and http.request) or http_request or request or game.HttpPost
    if not hasPost then warn("[Neverlose] chat: no HTTP POST available in this executor - you can read but not send.") end

    -- Publish a line and instantly echo it locally so it shows without a round
    -- trip; the server-assigned id is remembered so the poll skips it.
    function ChatBus.send(text)
        if not text or text == "" then return end
        local req = (syn and syn.request) or (http and http.request) or http_request or request
        local res
        if req then
            local ok, r = pcall(req, {
                Url = NTFY .. "/" .. TOPIC, Method = "POST", Body = text,
                Headers = { Title = WHO, ["X-Tags"] = "speech_balloon" },
            })
            if ok then res = r end
        end
        if not res and game.HttpPost then
            local ok, r = pcall(game.HttpPost, game, NTFY .. "/" .. TOPIC, WHO .. "\t" .. text)
            if ok then res = r end
        end
        local body = type(res) == "table" and res.Body or (type(res) == "string" and res)
        if body then
            local ok, msg = pcall(HttpService.JSONDecode, HttpService, body)
            if ok and type(msg) == "table" and msg.id then remember(msg.id) end
        end
        ChatBus.push(WHO, text, true)
    end

    -- Poll for new messages every few seconds. `since` advances with each batch
    -- so we only ever ask for what is new.
    local since = os.time() - 120
    task.spawn(function()
        while true do
            local ok, body = pcall(game.HttpGet, game, NTFY .. "/" .. TOPIC .. "/json?poll=1&since=" .. since)
            if ok and body and body ~= "" then
                for line in string.gmatch(body, "[^\r\n]+") do
                    local ok2, msg = pcall(HttpService.JSONDecode, HttpService, line)
                    if ok2 and type(msg) == "table" and msg.event == "message" and msg.id and remember(msg.id) then
                        if msg.time and msg.time > since then since = msg.time end
                        local name, txt = msg.title, msg.message
                        if not name and type(txt) == "string" then
                            local a, b = txt:match("^([^\t]*)\t(.*)$")
                            if a then name, txt = a, b end
                        end
                        if txt ~= nil then ChatBus.push(name or "anon", txt, name == WHO) end
                    end
                end
            end
            task.wait(4)
        end
    end)

    -- ---------- in-menu "Chat" section (right of "Misc") ----------
    -- AddWide spans BOTH lanes (left + right).
    local ChatSub = Tab:AddSubtab("Chat")
    local chatSec = ChatSub:AddWide("Global Chat", IconSet.feather)
    local menuChat = chatSec:AddChat({
        Height = 280, Name = "Global Chat", Placeholder = "Message everyone...",
        Emojis = CHAT_EMOJIS, Timestamp = true,
        OnSend = function(text) ChatBus.send(text) end,
    })
    chatSec:AddSeparator()
    chatSec:AddCheckbox({ Name = "On-Screen Chat Button", Flag = "chat_hud" })

    -- Pipe the shared bus into the in-menu board.
    ChatBus.subscribe(function(name, text, isSelf) menuChat:Push(name, text, isSelf) end)

    -- ---------- on-screen button + window ----------
    local function corner(o, r, round)
        return New("UICorner", { CornerRadius = round and UDim.new(1, 0) or UDim.new(0, r), Parent = o })
    end

    local screenGui = New("ScreenGui", {
        Name = "NeverloseChat", IgnoreGuiInset = true, ResetOnSpawn = false,
        DisplayOrder = 9998, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Enabled = true,
        Parent = GetParentGui(),
    })

    -- floating launcher button
    local launch = New("TextButton", {
        Name = "launcher", AutoButtonColor = false, Text = "💬",
        Font = Theme.FontBold, TextSize = 24, TextColor3 = Theme.Text,
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 20, 1, -20),
        Size = UDim2.fromOffset(52, 52), BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.12, Visible = false, Parent = screenGui,
    })
    corner(launch, 0, true)
    local launchStroke = New("UIStroke", {
        Color = Theme.Accent, Thickness = 1.5, Transparency = 0.35,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = launch,
    })
    local badge = New("TextLabel", {
        Name = "badge", BackgroundColor3 = Color3.fromRGB(220, 60, 90), BorderSizePixel = 0,
        Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 4, 0, -4),
        Font = Theme.FontBold, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), Text = "0",
        Visible = false, Parent = launch,
    })
    corner(badge, 0, true)

    -- chat window
    local panel = New("CanvasGroup", {
        Name = "chatpanel", Active = true, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(330, 400),
        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.05,
        GroupTransparency = 1, Visible = false, Parent = screenGui,
    })
    corner(panel, 12)
    local scale = New("UIScale", { Scale = 0.85, Parent = panel })
    local panelStroke = New("UIStroke", {
        Color = Theme.Accent, Thickness = 1.25, Transparency = 0.4,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = panel,
    })
    local topBar = New("Frame", {
        Size = UDim2.new(1, -20, 0, 3), Position = UDim2.fromOffset(10, 6),
        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = panel,
    })
    corner(topBar, 2)
    local title = New("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 12),
        Size = UDim2.new(1, -70, 0, 16), Font = Theme.FontBold, TextSize = 13, TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Left, Text = "GLOBAL CHAT", Parent = panel,
    })
    local closeBtn = New("TextButton", {
        AutoButtonColor = false, Text = "✕", Font = Theme.Font, TextSize = 13, TextColor3 = Theme.Text,
        BackgroundColor3 = Theme.Button, Position = UDim2.new(1, -30, 0, 9),
        Size = UDim2.fromOffset(20, 20), Parent = panel,
    })
    corner(closeBtn, 6)

    -- transcript board
    local log = New("ScrollingFrame", {
        Position = UDim2.fromOffset(10, 36), Size = UDim2.new(1, -20, 1, -(36 + 76 + 10)),
        BackgroundColor3 = Theme.WindowBg, BackgroundTransparency = 0.4, BorderSizePixel = 0,
        ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Accent,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = panel,
    })
    corner(log, 10)
    local transcript = New("Frame", {
        Size = UDim2.new(1, -14, 0, 0), Position = UDim2.fromOffset(7, 0),
        AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = log,
    })
    New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = transcript })
    New("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), Parent = transcript })

    -- emoji strip (above the input)
    local emojiBar = New("Frame", {
        Position = UDim2.new(0, 10, 1, -70), Size = UDim2.new(1, -20, 0, 24),
        BackgroundTransparency = 1, Parent = panel,
    })
    New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4), VerticalAlignment = Enum.VerticalAlignment.Center, Parent = emojiBar })

    -- input row
    local inputField = New("Frame", {
        Position = UDim2.new(0, 10, 1, -40), Size = UDim2.new(1, -74, 0, 30),
        BackgroundColor3 = Theme.Button, BackgroundTransparency = 0.3, Parent = panel,
    })
    corner(inputField, 8)
    local textBox = New("TextBox", {
        Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0),
        BackgroundTransparency = 1, Text = "", ClearTextOnFocus = false, PlaceholderText = "Message everyone...",
        Font = Theme.Font, TextSize = 13, TextColor3 = Theme.Text, PlaceholderColor3 = Theme.TextDisabled,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = inputField,
    })
    local sendBtn = New("TextButton", {
        Position = UDim2.new(1, -60, 1, -40), Size = UDim2.fromOffset(50, 30),
        AutoButtonColor = false, Text = "Send", Font = Theme.FontBold, TextSize = 13,
        TextColor3 = Theme.Text, BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.2, Parent = panel,
    })
    corner(sendBtn, 8)

    for i = 1, math.min(#CHAT_EMOJIS, 10) do
        local e = CHAT_EMOJIS[i]
        local eb = New("TextButton", {
            Size = UDim2.fromOffset(24, 24), LayoutOrder = i, AutoButtonColor = false,
            Text = e, Font = Theme.Font, TextSize = 14, TextColor3 = Theme.Text,
            BackgroundColor3 = Theme.Button, BackgroundTransparency = 0.4, Parent = emojiBar,
        })
        corner(eb, 6)
        eb.MouseButton1Click:Connect(function()
            textBox.Text = textBox.Text .. e
            textBox:CaptureFocus()
        end)
    end

    local function hex(c)
        return string.format("#%02x%02x%02x",
            math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
    end
    local function esc(s)
        return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
    end

    local lines, count, unread = {}, 0, 0
    local open = false
    local function push(name, msg, isSelf)
        count += 1
        local col = isSelf and hex(Theme.Accent) or hex(Theme.Border)
        local line = New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1, Font = Theme.Font, TextSize = 12, TextColor3 = Theme.Text,
            TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = count, Parent = transcript,
        })
        line.Text = string.format('<font color="%s"><b>%s</b></font>  %s', col, esc(name or "?"), esc(msg or ""))
        table.insert(lines, line)
        if #lines > 200 then local old = table.remove(lines, 1); if old then old:Destroy() end end
        task.defer(function() log.CanvasPosition = Vector2.new(0, log.AbsoluteCanvasSize.Y) end)
        if not open and not isSelf then
            unread += 1
            badge.Text = unread > 99 and "99+" or tostring(unread)
            badge.Visible = true
        end
    end

    local function applyTheme()
        local A = Theme.Accent
        panel.BackgroundColor3 = Theme.WindowBg
        panelStroke.Color = A
        title.TextColor3 = A
        topBar.BackgroundColor3 = A
        launch.BackgroundColor3 = A
        launchStroke.Color = A
        closeBtn.BackgroundColor3 = Theme.Button
        closeBtn.TextColor3 = Theme.Text
        log.BackgroundColor3 = Theme.WindowBg
        log.ScrollBarImageColor3 = A
        inputField.BackgroundColor3 = Theme.Button
        textBox.TextColor3 = Theme.Text
        textBox.PlaceholderColor3 = Theme.TextDisabled
        sendBtn.BackgroundColor3 = A
        sendBtn.TextColor3 = Theme.Text
        for _, eb in ipairs(emojiBar:GetChildren()) do
            if eb:IsA("TextButton") then eb.BackgroundColor3 = Theme.Button end
        end
    end

    local setOpen
    setOpen = function(v)
        v = v and true or false
        open = v
        if v then
            unread = 0; badge.Visible = false
            panel.Visible = true
            applyTheme()
            Tween(panel, 0.28, { GroupTransparency = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            Tween(scale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            Tween(panel, 0.18, { GroupTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(scale, 0.18, { Scale = 0.85 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            task.delay(0.2, function() if not open then panel.Visible = false end end)
        end
    end

    launch.MouseButton1Click:Connect(function() setOpen(not open) end)
    closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)

    local function send()
        local text = textBox.Text
        if not text or text == "" then return end
        textBox.Text = ""
        ChatBus.send(text)
    end
    textBox.FocusLost:Connect(function(enter) if enter then send() end end)
    sendBtn.MouseButton1Click:Connect(send)

    -- drag the window by its header strip (title row), skipping the close button
    local dragging, dragStart, frameStart = false, nil, nil
    local function over(gobj, pos)
        local p, s = gobj.AbsolutePosition, gobj.AbsoluteSize
        return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
    end
    panel.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local pos = input.Position
            if pos.Y - panel.AbsolutePosition.Y > 30 then return end
            if over(closeBtn, pos) then return end
            dragging = true; dragStart = pos; frameStart = panel.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            panel.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + d.X, frameStart.Y.Scale, frameStart.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- mirror the shared stream into the on-screen transcript
    ChatBus.subscribe(function(name, text, isSelf) push(name, text, isSelf) end)

    local lastHud, lastAccent, acc = nil, Theme.Accent, 0
    RunService.Heartbeat:Connect(function(dt)
        acc += dt
        if acc < 0.1 then return end
        acc = 0
        local hud = Library.Flags["chat_hud"] and true or false
        if hud ~= lastHud then
            lastHud = hud
            launch.Visible = hud
            if not hud and open then setOpen(false) end
        end
        if Theme.Accent ~= lastAccent then
            lastAccent = Theme.Accent
            applyTheme()
        end
    end)

    applyTheme()
    pcall(function() Window:Notify("On-screen chat ready - enable the button in Chat > On-Screen Chat.", "Global Chat") end)
end

Library.BuildChat = buildChat

return Library
