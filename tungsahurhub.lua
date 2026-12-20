
-- ============================================================
-- CONFIG
-- ============================================================
local CONFIG = {
    notifyDuration = 4,
    baseUrl = "https://raw.githubusercontent.com/peace-prosperity/xxbuildainaixx/main/",
}

-- ============================================================
-- SUPPORTED GAMES
-- Key = place id. `file` is an executor-local file, `url` is a remote one.
-- Several ids can map to the same game (start place vs. running place).
-- ============================================================
local SUPPORTED = {
    [18781997723] = {
        name = "Death in the Box",
        file = "ClaudiusDeathBoxHub.lua",
        url  = "https://raw.githubusercontent.com/peace-prosperity/deathinthebox/main/ClaudiusDeathBoxHub.lua",
    },
    [128176428636000] = {
        name = "Soccer Ball Knowledge",
        file = "ClaudiusSoccerHub.lua",
        url  = "https://raw.githubusercontent.com/peace-prosperity/soccerballknowledge/main/ClaudiusSoccerHub.lua",
    },
    [129024002851453] = {
        name = "Soccer Ball Knowledge",
        file = "ClaudiusSoccerHub.lua",
        url  = "https://raw.githubusercontent.com/peace-prosperity/soccerballknowledge/main/ClaudiusSoccerHub.lua",
    },
    [11942767512] = {
        name = "obby but you shrink every stage",
        file = "ClaudiusObbyStage.lua",
        url  = "https://raw.githubusercontent.com/peace-prosperity/obby/main/ClaudiusObbyStage.lua",
    },
    [126509999114328] = {
        name = "Survive 99 Nights",
        file = "Claudius99NightsHub.lua",
        url  = "https://raw.githubusercontent.com/peace-prosperity/thesuspicious99nights/main/Claudius99NightsHub.lua",
    },
}

-- ============================================================
-- SERVICES
-- ============================================================
local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

-- ============================================================
-- THEME
-- ============================================================
local C = {
    bg      = Color3.fromRGB(18, 18, 22),
    panel   = Color3.fromRGB(26, 26, 32),
    accent  = Color3.fromRGB(0, 120, 215),
    green   = Color3.fromRGB(0, 200, 130),
    red     = Color3.fromRGB(220, 70, 70),
    text    = Color3.fromRGB(230, 230, 235),
    textDim = Color3.fromRGB(140, 140, 155),
}

-- ============================================================
-- NOTIFICATION  (bottom-right toast)
-- ============================================================
local function notify(titleText, bodyText, accent)
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return end

    local old = pg:FindFirstChild("ClaudiusNotify")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name           = "ClaudiusNotify"
    sg.IgnoreGuiInset = true
    sg.ResetOnSpawn   = false
    sg.DisplayOrder   = 999
    sg.Parent         = pg

    local frame = Instance.new("Frame")
    frame.AnchorPoint      = Vector2.new(1, 1)
    frame.Position         = UDim2.new(1, 0, 1, 0) -- start off-screen right
    frame.Size             = UDim2.new(0, 330, 0, 62)
    frame.BackgroundColor3 = C.panel
    frame.BorderSizePixel  = 0
    frame.Parent           = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.bg
    stroke.Thickness = 2
    stroke.Parent = frame

    local accentBar = Instance.new("Frame")
    accentBar.Size = UDim2.new(0, 4, 1, 0)
    accentBar.BackgroundColor3 = accent or C.accent
    accentBar.BorderSizePixel = 0
    accentBar.Parent = frame
    local accentCorner = Instance.new("UICorner")
    accentCorner.CornerRadius = UDim.new(0, 8)
    accentCorner.Parent = accentBar

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.new(0, 16, 0, 10)
    title.Size = UDim2.new(1, -24, 0, 18)
    title.TextColor3 = C.text
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = titleText or "Claudius Hub"
    title.Parent = frame

    local body = Instance.new("TextLabel")
    body.BackgroundTransparency = 1
    body.Position = UDim2.new(0, 16, 0, 30)
    body.Size = UDim2.new(1, -24, 0, 22)
    body.TextColor3 = C.textDim
    body.Font = Enum.Font.Gotham
    body.TextSize = 12
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.Text = bodyText or ""
    body.Parent = frame

    local margin = 20
    local shown = UDim2.new(1, -margin, 1, -margin)
    TweenService:Create(
        frame,
        TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Position = shown }
    ):Play()

    task.delay(CONFIG.notifyDuration, function()
        pcall(function()
            TweenService:Create(
                frame,
                TweenInfo.new(0.3),
                { Position = UDim2.new(1, 0, 1, 0) }
            ):Play()
        end)
        task.wait(0.35)
        pcall(function() sg:Destroy() end)
    end)
end

-- ============================================================
-- LOAD A SUPPORTED HUB
-- ============================================================
local function looksLikeLua(source)
    if type(source) ~= "string" or #source < 20 then return false end
    local head = source:sub(1, 200):lower()
    if head:find("404: not found", 1, true) then return false end
    if head:find("<!doctype", 1, true) or head:find("<html", 1, true) then return false end
    if head:find("not found", 1, true) and not head:find("--", 1, true) then return false end
    return true
end

local function loadHub(entry)
    local source = nil

    -- 1. remote URL (kept up to date on GitHub)
    if entry.url then
        local ok, data = pcall(game.HttpGet, game, entry.url)
        if ok and looksLikeLua(data) then
            source = data
        end
    end

    -- 2. executor-local file fallback
    if not source and entry.file then
        local ok, data = pcall(function()
            if isfile and isfile(entry.file) then
                return readfile(entry.file)
            end
            return nil
        end)
        if ok and looksLikeLua(data) then
            source = data
        end
    end

    if not source then
        return false, "Hub files not uploaded yet."
    end

    local fn, err = loadstring(source)
    if not fn then
        return false, "Load error: " .. tostring(err)
    end

    task.spawn(fn)
    return true
end

-- ============================================================
-- START
-- ============================================================
task.spawn(function()
    local entry = SUPPORTED[game.PlaceId]

    if entry then
        notify("Claudius Hub", "Loading " .. entry.name .. "…", C.accent)

        local ok, err = loadHub(entry)
        if ok then
            task.wait(0.4)
            notify("Claudius Hub", entry.name .. " loaded.", C.green)
        else
            notify("Claudius Hub", tostring(err), C.red)
        end
    else
        notify("Claudius Hub", "Not supported yet.", C.red)
        print("[Claudius] Unsupported place: " .. tostring(game.PlaceId))
    end
end)
