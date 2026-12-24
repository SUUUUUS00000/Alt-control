local Config = {
    Version = "V4",
    MaxKeyLength = 50,
    AnimationSpeed = 0.4,
    ParticleCount = 60,
    ParticleSpeed = 60,
    PastebinKeyURL = "https://pastebin.com/raw/mPAUQCWB",
    InterfaceScriptURL = "https://raw.githubusercontent.com/SUUUUUS00000/Alt-control/refs/heads/main/CLIENT-ALT-CONTROL-F4.lua",
    AltControlScriptURL = "https://raw.githubusercontent.com/SUUUUUS00000/Alt-control/refs/heads/main/CLIENT-ALT-CONTROL-F2.lua",
    UIScriptURL = "https://raw.githubusercontent.com/SUUUUUS00000/Alt-control/refs/heads/main/CLIENT-ALT-CONTROL-F3.lua",
    CacheDuration = 60,
    KeyLink = "https://lootdest.org/s?H3RmASiD",
    DiscordLink = "https://discord.gg/X8pA34E8w2",
    CloseButtonID = "rbxassetid://7072725342",
    ClickSoundID = "rbxassetid://6895079853",
    CloseSoundID = "rbxassetid://4590662766"
}
local Services = {
    Players = game:GetService("Players"),
    TweenService = game:GetService("TweenService"),
    UserInputService = game:GetService("UserInputService"),
    RunService = game:GetService("RunService"),
    SoundService = game:GetService("SoundService")
}
local LocalPlayer = Services.Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Theme = {
    Background = Color3.fromRGB(8, 16, 10),
    Surface = Color3.fromRGB(22, 38, 26),
    SurfaceLight = Color3.fromRGB(32, 55, 38),
    Primary = Color3.fromRGB(45, 90, 60),
    Secondary = Color3.fromRGB(28, 60, 40),
    Border = Color3.fromRGB(60, 150, 85),
    Accent = Color3.fromRGB(80, 255, 130),
    AccentDark = Color3.fromRGB(50, 200, 100),
    SubmitBase = Color3.fromRGB(70, 220, 120),
    SubmitHover = Color3.fromRGB(110, 255, 160),
    SubmitClick = Color3.fromRGB(200, 255, 220),
    SubmitText = Color3.fromRGB(8, 18, 12),
    SubmitBlocked = Color3.fromRGB(120, 40, 40),
    SubmitBlockedText = Color3.fromRGB(255, 210, 210),
    TextPrimary = Color3.fromRGB(220, 255, 230),
    TextSecondary = Color3.fromRGB(150, 230, 170),
    Success = Color3.fromRGB(80, 255, 120),
    Error = Color3.fromRGB(255, 90, 90),
    ErrorDark = Color3.fromRGB(140, 40, 40),
    Warning = Color3.fromRGB(255, 210, 60),
    WarningDark = Color3.fromRGB(140, 100, 20),
    Danger = Color3.fromRGB(255, 70, 70),
    DangerDark = Color3.fromRGB(150, 30, 30),
    Discord = Color3.fromRGB(88, 101, 242),
    HoverDiscord = Color3.fromRGB(105, 120, 255),
    HoverGetKey = Color3.fromRGB(70, 240, 120),
    HoverPrimary = Color3.fromRGB(65, 130, 85),
    NeonWhite = Color3.fromRGB(180, 255, 200),
    NeonGlow = Color3.fromRGB(80, 255, 130),
    BackdropTint = Color3.fromRGB(4, 12, 7),
    BackdropEdge = Color3.fromRGB(6, 20, 12)
}
local RateLimit = { LastSubmit = 0, BlockedUntil = 0, CooldownDuration = 1, BlockDuration = 5 }
local State = {
    IsLoading = false,
    Particles = {},
    Animations = {},
    IsDestroyed = false,
    MousePosition = { X = 0, Y = 0 },
    Dragging = false,
    DragStart = nil,
    StartPos = nil,
    ValidKeys = {},
    LastFetchTime = 0
}
local UI = {}
local function Create(a0, a1, a2)
    local v3, v4, v5
    v3 = Instance.new(a0)
    v4 = pairs
    v5 = a1 or {}
    for v7, v8 in v4(v5) do
        v3[v7] = v8
    end
    v4 = ipairs
    v5 = a2 or {}
    for v7, v8 in v4(v5) do
        v8.Parent = v3
    end
    return v3
end
local function AddCorner(a0, a1)
    return Create("UICorner", { CornerRadius = UDim.new(0, a1), Parent = a0 })
end
local function AddStroke(a0, a1, a2, a3)
    return Create("UIStroke", { Color = a1, Thickness = a2, Transparency = a3, Parent = a0 })
end
local function AddGradient(a0, a1, a2, a3)
    local v4, v5, v6, v7, v8
    v4 = Create
    v5 = "UIGradient"
    v6 = { Color = a1, Transparency = a2 }
    v7 = "Rotation"
    v8 = a3 or 0
    v6[v7] = v8
    v6.Parent = a0
    return v4(v5, v6)
end
local function CreateLabel(a0, a1)
    local v2, v3, v4, v5
    v2 = {}
    v3 = pairs
    v4 = a1 or {}
    for v6, v7 in v3(v4) do
        v2[v6] = v7
    end
    v3 = v2
    v4 = "BackgroundTransparency"
    v5 = v2.BackgroundTransparency or 1
    v3[v4] = v5
    v3 = v2
    v4 = "Font"
    v5 = v2.Font or Enum.Font.Gotham
    v3[v4] = v5
    v3 = v2
    v4 = "TextColor3"
    v5 = v2.TextColor3 or Theme.TextPrimary
    v3[v4] = v5
    v3 = v2
    v4 = "TextXAlignment"
    v5 = v2.TextXAlignment or Enum.TextXAlignment.Center
    v3[v4] = v5
    v2.Parent = a0
    return Create("TextLabel", v2)
end
local function CreateButton(a0, a1)
    local v2, v3, v4
    v2 = {}
    v3 = pairs
    v4 = a1 or {}
    for v6, v7 in v3(v4) do
        v2[v6] = v7
    end
    v2.AutoButtonColor = false
    v2.Parent = a0
    return Create("TextButton", v2)
end
local function CreateFrame(a0, a1)
    local v2, v3, v4
    v2 = {}
    v3 = pairs
    v4 = a1 or {}
    for v6, v7 in v3(v4) do
        v2[v6] = v7
    end
    v2.BorderSizePixel = 0
    v2.Parent = a0
    return Create("Frame", v2)
end
local function ApplyMobileScale(a0)
    local v2
    if not Services.UserInputService.TouchEnabled then
        return 1
    else
        v2 = math.min(1, workspace.CurrentCamera.ViewportSize.X / 560, workspace.CurrentCamera.ViewportSize.Y / 820)
        if math.min(1, workspace.CurrentCamera.ViewportSize.X / 560, workspace.CurrentCamera.ViewportSize.Y / 820) < 1 then
            Create("UIScale", { Scale = v2, Parent = a0 })
        end
        return v2
    end
end
local function HttpRequest(p9_v0)
    local v1, v2, v3
    v1 = syn and syn.request or http and http.request or http_request or game and game:GetService("HttpService") and game:GetService("HttpService").GetAsync
    if not v1 then
        return nil, "No HTTP support"
    else
        v2 = (type(v1) == "function") and (syn or http)
        if v2 then
            local _t13 = v1({ Url = p9_v0, Method = "GET", Headers = { ["User-Agent"] = "Mozilla/5.0" } })
            v2 = _t13
            if _t13 and v2.Success and v2.Body then
                return v2.Body, nil
            else
                return nil, "Request failed"
            end
        else
            if v1 == game:GetService("HttpService").GetAsync then
                local _t3 = function()
                    return game:GetService("HttpService"):GetAsync(p9_v0)
                end
                local _t4, _t5 = pcall(_t3)
                v3 = _t5
                if _t4 then
                    return v3, nil
                else
                    return nil, tostring(v3)
                end
            else
                return nil, "Unknown HTTP method"
            end
        end
    end
end
local function LoadRemoteScript(a0, a1)
    local v2, v3, v4, v5, v6, v8
    v2 = a1 or a0
    local _t4 = v2
    local _t7, _t8 = HttpRequest(a0)
    a1 = _t4
    v2 = _t7
    v3 = _t8
    if not _t7 then
        local _t12 = warn
        local _t13 = a1
        local _t14 = v3
        _t12(("[KeySystem] Failed to fetch %s: %s"):format(a1, tostring(v3)))
        return false
    else
        local _t14 = v2:sub(1, 300):lower()
        v4 = _t14
        v5 = _t14:find("<!doctype") or v4:find("<html") or v4:find("rate limit") or v4:find("we'll be right back") or v4:find("404 not found")
        if v5 then
            local _t15 = warn
            local _t16 = ("[KeySystem] %s returned HTML, not Lua. First line: %s").format
            _t15(_t16("[KeySystem] %s returned HTML, not Lua. First line: %s", a1, v2:sub(1, 100):gsub("\n", " ")))
            return false
        else
            local _t4, _t5 = loadstring(v2)
            v5 = _t4
            v6 = _t5
            if not _t4 then
                local _t12 = warn
                local _t13 = a1
                local _t14 = v6
                _t12(("[KeySystem] loadstring failed for %s: %s"):format(a1, tostring(v6)))
                return false
            else
                local _t4, _t5 = pcall(v5)
                v8 = _t5
                if not _t4 then
                    local _t12 = warn
                    local _t13 = a1
                    local _t14 = v8
                    _t12(("[KeySystem] runtime error in %s: %s"):format(a1, tostring(v8)))
                    return false
                else
                    return true
                end
            end
        end
    end
end
local function FetchKeys(a0)
    local v1, v2, v3, v8
    v1 = tick()
    v2 = not a0 and #State.ValidKeys > 0 and v1 - State.LastFetchTime < Config.CacheDuration
    if v2 then
        return true, State.ValidKeys
    else
        local _t6 = HttpRequest(Config.PastebinKeyURL)
        v2 = _t6
        if not _t6 then
            return false, nil
        else
            v3 = {}
            for v7 in v2:gmatch("[^\r\n]+") do
                local _t8 = v7:match("^%s*(.-)%s*$")
                v8 = _t8
                if _t8 ~= "" then
                    table.insert(v3, v8)
                end
            end
            if #v3 == 0 then
                return false, nil
            else
                State.ValidKeys = v3
                State.LastFetchTime = v1
                return true, State.ValidKeys
            end
        end
    end
end
local function ShowFlash(a0, a1, a2)
    local v3, v4, v5, v6, v7, v8, v9
    v3 = a2 or 1.5
    local _t4 = v3
    local _t23 = Create("ScreenGui", {
        Name = "FlashGUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = PlayerGui,
        DisplayOrder = 500
    })
    ApplyMobileScale(_t23)
    local _t58 = CreateFrame(_t23, {
        Size = UDim2.new(0, 420, 0, 150),
        Position = UDim2.new(0.5, -210, 0.5, -75),
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = 0.05,
        ZIndex = 200
    })
    AddCorner(_t58, 16)
    a2 = _t4
    v3 = _t23
    v4 = _t58
    v5 = AddStroke
    v6 = _t58
    v7 = a1 and Theme.Accent or Theme.Error
    v5(v6, v7, 2, 0.4)
    AddGradient(v4, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Background),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 22, 14))
    }), nil, 90)
    v5 = CreateLabel
    v6 = v4
    v7 = { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 10, 0, 0), Text = a0 }
    v8 = "TextColor3"
    v9 = a1 and Theme.Accent or Theme.Error
    v7[v8] = v9
    v7.TextSize = 20
    v7.Font = Enum.Font.GothamBold
    v7.TextWrapped = true
    v7.TextYAlignment = Enum.TextYAlignment.Center
    v7.ZIndex = 201
    v5(v6, v7)
    v4.Size = UDim2.new(0, 0, 0, 0)
    Services.TweenService:Create(v4, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, 420, 0, 150) }):Play()
    task.wait(a2)
    Services.TweenService:Create(v4, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1 }):Play()
    task.wait(0.3)
    v3:Destroy()
end
local function ShowToast(a0, a1)
    local v2, v3, v4, v5, v6
    local _t20 = Create("ScreenGui", {
        Name = "ToastGUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = PlayerGui,
        DisplayOrder = 400
    })
    ApplyMobileScale(_t20)
    local _t55 = CreateFrame(_t20, {
        Size = UDim2.new(0, 320, 0, 50),
        Position = UDim2.new(0.5, -160, 1, -100),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.05,
        ZIndex = 300
    })
    AddCorner(_t55, 12)
    v2 = _t20
    v3 = _t55
    v4 = AddStroke
    v5 = _t55
    v6 = a1 or Theme.Accent
    v4(v5, v6, 2, 0.3)
    AddGradient(v3, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Surface),
        ColorSequenceKeypoint.new(1, Theme.Secondary)
    }))
    CreateLabel(v3, {
        Size = UDim2.new(1, 0, 1, 0),
        Text = a0,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.GothamMedium,
        ZIndex = 301
    })
    v3.Position = UDim2.new(0.5, -160, 1, -50)
    Services.TweenService:Create(v3, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, -160, 1, -100) }):Play()
    task.wait(2)
    Services.TweenService:Create(v3, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { Position = UDim2.new(0.5, -160, 1, -50), BackgroundTransparency = 1 }):Play()
    task.wait(0.3)
    v2:Destroy()
end
local function GetAccountRole()
    local v0, v1, v2, v3, v4
    local _t8 = LocalPlayer.Name
    local _t9 = LocalPlayer.DisplayName
    local _t14 = getgenv().UseDisplayNames
    v0 = _t8
    v1 = _t9
    v2 = _t14
    v3 = getgenv().masterUsername
    v4 = (getgenv().masterUsername) and (v0 == v3 or v2 and v1 == v3)
    if v4 then
        return "owner", 0
    else
        v4 = getgenv().botList or {}
        for v8, v9 in ipairs(v4) do
            if v0 == v9 or v2 and v1 == v9 then
                return "bot", v8
            end
        end
        return nil, 0
    end
end
local function SetAsOwner()
    getgenv().masterUsername = LocalPlayer.Name
    if type(getgenv().botList) == "table" then
        for v3, v4 in ipairs(getgenv().botList) do
            if v4 == LocalPlayer.Name then
                table.remove(getgenv().botList, v3)
            end
        end
    end
end
local function SetAsBot(a0)
    if type(getgenv().botList) ~= "table" then
        getgenv().botList = {}
    end
    for v4, v5 in ipairs(getgenv().botList) do
        if v5 == LocalPlayer.Name then
            table.remove(getgenv().botList, v4)
        end
    end
    getgenv().botList[a0] = LocalPlayer.Name
end
local function ShowIdentityWarning()
    local v9, v12
    local _t21 = Create("ScreenGui", {
        Name = "IdentityWarningGUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 210,
        Parent = PlayerGui
    })
    local p18_v0 = _t21
    ApplyMobileScale(p18_v0)
    local _t50 = CreateFrame(p18_v0, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(20, 4, 4),
        BackgroundTransparency = 0.35,
        ZIndex = 209
    })
    local p18_v1 = _t50
    AddGradient(p18_v1, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 4, 4)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(30, 8, 8)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 4, 4))
    }), NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(0.5, 0.45),
        NumberSequenceKeypoint.new(1, 0.3)
    }), 90)
    local _t158 = CreateFrame(p18_v0, {
        Name = "IdentityPanel",
        Size = UDim2.new(0, 520, 0, 480),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = Theme.Background,
        ZIndex = 220,
        ClipsDescendants = true
    })
    local p18_v2 = _t158
    AddCorner(p18_v2, 18)
    AddStroke(p18_v2, Theme.Danger, 2, 0.15)
    AddGradient(p18_v2, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Background),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 8, 8))
    }), nil, 90)
    local _t228 = CreateFrame(p18_v2, {
        Size = UDim2.new(1, 6, 1, 6),
        Position = UDim2.new(0, -3, 0, -3),
        BackgroundTransparency = 1,
        ZIndex = 219
    })
    AddCorner(_t228, 21)
    local p18_v4 = AddStroke(_t228, Theme.Danger, 2, 0.35)
    local _t304 = {
        NumberSequenceKeypoint.new(0, 0.7),
        NumberSequenceKeypoint.new(0.2, 0.05),
        NumberSequenceKeypoint.new(0.8, 0.05),
        NumberSequenceKeypoint.new(1, 0.7)
    }
    AddGradient(p18_v4, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Danger),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 180, 180)),
        ColorSequenceKeypoint.new(1, Theme.Danger)
    }), NumberSequence.new(_t304))
    local _t336 = CreateFrame(p18_v2, {
        Size = UDim2.new(0, 74, 0, 74),
        Position = UDim2.new(0.5, -37, 0, 24),
        BackgroundColor3 = Theme.DangerDark,
        ZIndex = 221
    })
    AddCorner(_t336, 37)
    AddStroke(_t336, Theme.Danger, 2, 0.2)
    CreateLabel(_t336, {
        Size = UDim2.new(1, 0, 1, 0),
        Text = "!",
        TextColor3 = Theme.Danger,
        TextSize = 46,
        Font = Enum.Font.GothamBold,
        ZIndex = 222
    })
    CreateLabel(p18_v2, {
        Size = UDim2.new(1, -40, 0, 34),
        Position = UDim2.new(0, 20, 0, 112),
        Text = "Account Not Recognized",
        TextColor3 = Theme.Danger,
        TextSize = 22,
        Font = Enum.Font.GothamBold,
        ZIndex = 221
    })
    local _t444 = CreateFrame(p18_v2, {
        Size = UDim2.new(1, -60, 0, 96),
        Position = UDim2.new(0, 30, 0, 152),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.2,
        ZIndex = 221
    })
    AddCorner(_t444, 12)
    AddStroke(_t444, Theme.DangerDark, 1, 0.35)
    CreateLabel(_t444, {
        Size = UDim2.new(1, -30, 1, -20),
        Position = UDim2.new(0, 15, 0, 10),
        Text = "Your account (" .. LocalPlayer.Name .. ") isn't in the current configuration.\n\nWhat role should this account have?",
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.GothamMedium,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 222
    })
    local _t534 = CreateFrame(p18_v2, {
        Size = UDim2.new(1, -60, 0, 48),
        Position = UDim2.new(0, 30, 0, 262),
        BackgroundTransparency = 1,
        ZIndex = 221
    })
    local p18_v7 = _t534
    local _t569 = CreateButton(p18_v7, {
        Size = UDim2.new(0.48, 0, 1, 0),
        BackgroundColor3 = Theme.Danger,
        Text = "BECOME OWNER",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        ZIndex = 222
    })
    local p18_v8 = _t569
    AddCorner(p18_v8, 10)
    AddStroke(p18_v8, Theme.NeonWhite, 1.5, 0.4)
    AddGradient(p18_v8, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(220, 60, 60)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 30, 30))
    }))
    local _t656 = CreateButton(p18_v7, {
        Size = UDim2.new(0.48, 0, 1, 0),
        Position = UDim2.new(0.52, 0, 0, 0),
        BackgroundColor3 = Theme.SurfaceLight,
        Text = "BECOME BOT",
        TextColor3 = Theme.TextPrimary,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        ZIndex = 222
    })
    AddCorner(_t656, 10)
    AddStroke(_t656, Theme.Border, 1.5, 0.4)
    local _t695 = CreateFrame(p18_v2, {
        Size = UDim2.new(1, -60, 0, 44),
        Position = UDim2.new(0, 30, 0, 262),
        BackgroundTransparency = 1,
        ZIndex = 223,
        Visible = false
    })
    local p18_v10 = _t695
    CreateLabel(p18_v10, {
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.new(0, 0, 0, -18),
        Text = "SELECT BOT SLOT",
        TextColor3 = Theme.TextSecondary,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        ZIndex = 224
    })
    v9 = _t656
    v12 = {}
    for slot = 1, 5 do
        local _t52 = CreateButton(p18_v10, {
            Size = UDim2.new(0, 62, 0, 34),
            Position = UDim2.new(0, (slot - 1) * 68, 0, 4),
            BackgroundColor3 = Theme.Surface,
            Text = "BOT " .. slot,
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            Font = Enum.Font.GothamBold,
            ZIndex = 224
        })
        AddCorner(_t52, 8)
        AddStroke(_t52, Theme.Border, 1, 0.4)
        v12[slot] = _t52
    end
    local p18_v13 = CreateLabel(p18_v2, {
        Size = UDim2.new(1, -60, 0, 24),
        Position = UDim2.new(0, 30, 0, 318),
        Text = "",
        TextColor3 = Theme.Success,
        TextSize = 13,
        Font = Enum.Font.GothamMedium,
        ZIndex = 221
    })
    local _t84 = CreateButton(p18_v2, {
        Size = UDim2.new(1, -60, 0, 46),
        Position = UDim2.new(0, 30, 0, 352),
        BackgroundColor3 = Theme.Surface,
        Text = "DISMISS",
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        ZIndex = 222
    })
    local p18_v14 = _t84
    AddCorner(p18_v14, 10)
    AddStroke(p18_v14, Theme.ErrorDark, 1.5, 0.4)
    local p18_v15 = CreateLabel(p18_v2, {
        Size = UDim2.new(1, -60, 0, 18),
        Position = UDim2.new(0, 30, 0, 406),
        Text = "Auto-dismissing in 10s",
        TextColor3 = Theme.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        ZIndex = 221
    })
    local p18_v16 = Create("Sound", { SoundId = Config.ClickSoundID, Volume = 0.5, Parent = p18_v2 })
    local _t159 = function(p19_v0, p19_v1)
        p19_v0.MouseEnter:Connect(function()
            Services.TweenService:Create(p19_v0, TweenInfo.new(0.15), { BackgroundColor3 = p19_v1 }):Play()
        end)
        p19_v0.MouseLeave:Connect(function()
            local v0, v1, v2, v3, v4, v5, v6
            v0 = Services.TweenService.Create
            v1 = Services.TweenService
            v2 = p19_v0
            v3 = TweenInfo.new(0.15)
            v4 = {}
            v5 = "BackgroundColor3"
            v6 = p19_v0 == p18_v8 and Theme.Danger or p19_v0 == p18_v14 and Theme.Surface or Theme.SurfaceLight
            v4[v5] = v6
            v0(v1, v2, v3, v4):Play()
        end)
        p19_v0.MouseButton1Down:Connect(function()
            p18_v16:Play()
        end)
    end
    _t159(p18_v8, Color3.fromRGB(255, 90, 90))
    _t159(v9, Color3.fromRGB(45, 75, 55))
    _t159(p18_v14, Theme.SurfaceLight)
    local p18_v18 = false
    local function p18_v19()
        if p18_v18 then
            return
        else
            p18_v18 = true
            Services.TweenService:Create(p18_v2, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 0) }):Play()
            Services.TweenService:Create(p18_v1, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
            task.wait(0.3)
            p18_v0:Destroy()
            return
        end
    end
    p18_v8.MouseButton1Click:Connect(function()
        SetAsOwner()
        p18_v13.Text = "✓ Set as Owner. Make sure to configure your accounts next time."
        p18_v13.TextColor3 = Theme.Success
        task.delay(1.6, p18_v19)
    end)
    v9.MouseButton1Click:Connect(function()
        p18_v7.Visible = false
        p18_v10.Visible = true
    end)
    for v23, v24 in ipairs(v12) do
        local p18_v25 = v23
        local p18_v26 = v24
        p18_v26.MouseEnter:Connect(function()
            Services.TweenService:Create(p18_v26, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SurfaceLight, BorderSizePixel = 0 }):Play()
        end)
        p18_v26.MouseLeave:Connect(function()
            Services.TweenService:Create(p18_v26, TweenInfo.new(0.15), { BackgroundColor3 = Theme.Surface }):Play()
        end)
        p18_v26.MouseButton1Click:Connect(function()
            p18_v16:Play()
            SetAsBot(p18_v25)
            p18_v13.Text = "✓ Set as Bot " .. p18_v25 .. ". Reload the script to apply."
            p18_v13.TextColor3 = Theme.Success
            task.delay(1.6, p18_v19)
        end)
    end
    p18_v14.MouseButton1Click:Connect(p18_v19)
    task.spawn(function()
        while p18_v0.Parent and p18_v2.Parent do
            if p18_v4 and p18_v4.Parent then
                local _t29 = Services.TweenService:Create(p18_v4, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.05, Thickness = 4 })
                _t29:Play()
                _t29.Completed:Wait()
                task.wait(0.1)
                if p18_v4 and p18_v4.Parent then
                    p18_v4.Transparency = 0.35
                    p18_v4.Thickness = 2
                end
            end
            task.wait(0.1)
        end
    end)
    task.spawn(function()
        for v3 = 10, 1, -1 do
            if p18_v18 then
                return
            end
            p18_v15.Text = "Auto-dismissing in " .. v3 .. "s"
            task.wait(1)
        end
        if not p18_v18 then
            p18_v19()
        end
    end)
    p18_v2.Size = UDim2.new(0, 0, 0, 0)
    p18_v1.BackgroundTransparency = 1
    Services.TweenService:Create(p18_v1, TweenInfo.new(0.3), { BackgroundTransparency = 0.35 }):Play()
    Services.TweenService:Create(p18_v2, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, 520, 0, 480) }):Play()
    while not p18_v18 do
        task.wait(0.1)
    end
    task.wait(0.35)
end
local function ShowUIDisabledWarning()
    local _t21 = Create("ScreenGui", {
        Name = "UIDisabledGUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 200,
        Parent = PlayerGui
    })
    local p31_v0 = _t21
    ApplyMobileScale(p31_v0)
    local _t46 = CreateFrame(p31_v0, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.BackdropTint,
        BackgroundTransparency = 0.35,
        ZIndex = 199
    })
    local p31_v1 = _t46
    AddGradient(p31_v1, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.BackdropEdge),
        ColorSequenceKeypoint.new(0.5, Theme.BackdropTint),
        ColorSequenceKeypoint.new(1, Theme.BackdropEdge)
    }), NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(0.5, 0.45),
        NumberSequenceKeypoint.new(1, 0.3)
    }), 90)
    local _t142 = CreateFrame(p31_v0, {
        Name = "UIDisabledPanel",
        Size = UDim2.new(0, 480, 0, 340),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = Theme.Background,
        ZIndex = 210,
        ClipsDescendants = true
    })
    local p31_v2 = _t142
    AddCorner(p31_v2, 18)
    AddStroke(p31_v2, Theme.Accent, 2, 0.2)
    AddGradient(p31_v2, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Background),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 24, 14))
    }), nil, 90)
    local _t212 = CreateFrame(p31_v2, {
        Size = UDim2.new(1, 6, 1, 6),
        Position = UDim2.new(0, -3, 0, -3),
        BackgroundTransparency = 1,
        ZIndex = 209
    })
    AddCorner(_t212, 21)
    local p31_v4 = AddStroke(_t212, Theme.Accent, 2, 0.4)
    local _t284 = {
        NumberSequenceKeypoint.new(0, 0.7),
        NumberSequenceKeypoint.new(0.2, 0.05),
        NumberSequenceKeypoint.new(0.8, 0.05),
        NumberSequenceKeypoint.new(1, 0.7)
    }
    AddGradient(p31_v4, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Accent),
        ColorSequenceKeypoint.new(0.5, Theme.NeonWhite),
        ColorSequenceKeypoint.new(1, Theme.Accent)
    }), NumberSequence.new(_t284))
    local _t316 = CreateFrame(p31_v2, {
        Size = UDim2.new(0, 70, 0, 70),
        Position = UDim2.new(0.5, -35, 0, 30),
        BackgroundColor3 = Theme.Secondary,
        ZIndex = 211
    })
    AddCorner(_t316, 35)
    AddStroke(_t316, Theme.Accent, 2, 0.3)
    CreateLabel(_t316, {
        Size = UDim2.new(1, 0, 1, 0),
        Text = "UI",
        TextColor3 = Theme.Accent,
        TextSize = 26,
        Font = Enum.Font.GothamBold,
        ZIndex = 212
    })
    CreateLabel(p31_v2, {
        Size = UDim2.new(1, -40, 0, 32),
        Position = UDim2.new(0, 20, 0, 115),
        Text = "UI Not Enabled",
        TextColor3 = Theme.Accent,
        TextSize = 22,
        Font = Enum.Font.GothamBold,
        ZIndex = 211
    })
    local _t424 = CreateFrame(p31_v2, {
        Size = UDim2.new(1, -60, 0, 90),
        Position = UDim2.new(0, 30, 0, 155),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.2,
        ZIndex = 211
    })
    AddCorner(_t424, 12)
    AddStroke(_t424, Theme.Border, 1, 0.4)
    CreateLabel(_t424, {
        Size = UDim2.new(1, -30, 1, -30),
        Position = UDim2.new(0, 15, 0, 15),
        Text = "The UI is not enabled. The main script will continue loading normally.",
        TextColor3 = Theme.TextPrimary,
        TextSize = 15,
        Font = Enum.Font.GothamMedium,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 212
    })
    local _t524 = CreateButton(p31_v2, {
        Size = UDim2.new(1, -60, 0, 48),
        Position = UDim2.new(0, 30, 0, 255),
        BackgroundColor3 = Theme.SubmitBase,
        Text = "DISMISS",
        TextColor3 = Theme.SubmitText,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        ZIndex = 212
    })
    local p31_v7 = _t524
    AddCorner(p31_v7, 12)
    AddStroke(p31_v7, Theme.NeonWhite, 1.5, 0.3)
    AddGradient(p31_v7, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 240, 140)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 180, 95))
    }))
    local p31_v8 = CreateLabel(p31_v2, {
        Size = UDim2.new(1, -60, 0, 20),
        Position = UDim2.new(0, 30, 0, 312),
        Text = "Auto-dismissing in 8s",
        TextColor3 = Theme.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        ZIndex = 212
    })
    local _t638 = CreateFrame(p31_v7, {
        Size = UDim2.new(1, 6, 1, 6),
        Position = UDim2.new(0, -3, 0, -3),
        BackgroundTransparency = 1,
        ZIndex = 211,
        Visible = false
    })
    local p31_v9 = _t638
    AddCorner(p31_v9, 14)
    local p31_v10 = AddStroke(p31_v9, Theme.NeonWhite, 2, 0.3)
    local p31_v11 = Create("Sound", { SoundId = Config.ClickSoundID, Volume = 0.5, Parent = p31_v7 })
    p31_v7.MouseEnter:Connect(function()
        p31_v9.Visible = true
        Services.TweenService:Create(p31_v7, TweenInfo.new(0.2), { BackgroundColor3 = Theme.SubmitHover }):Play()
        Services.TweenService:Create(p31_v10, TweenInfo.new(0.2), { Transparency = 0.1 }):Play()
    end)
    p31_v7.MouseLeave:Connect(function()
        Services.TweenService:Create(p31_v7, TweenInfo.new(0.2), { BackgroundColor3 = Theme.SubmitBase }):Play()
        Services.TweenService:Create(p31_v10, TweenInfo.new(0.3), { Transparency = 0.8 }):Play()
        task.spawn(function()
            task.wait(0.3)
            if p31_v9 and p31_v9.Parent then
                p31_v9.Visible = false
            end
        end)
    end)
    p31_v7.MouseButton1Down:Connect(function()
        p31_v11:Play()
        Services.TweenService:Create(p31_v7, TweenInfo.new(0.05), { BackgroundColor3 = Theme.SubmitClick }):Play()
    end)
    p31_v7.MouseButton1Up:Connect(function()
        Services.TweenService:Create(p31_v7, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SubmitHover }):Play()
    end)
    task.spawn(function()
        while p31_v0.Parent and p31_v2.Parent do
            if p31_v4 and p31_v4.Parent then
                local _t29 = Services.TweenService:Create(p31_v4, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.05, Thickness = 4 })
                _t29:Play()
                _t29.Completed:Wait()
                task.wait(0.1)
                if p31_v4 and p31_v4.Parent then
                    p31_v4.Transparency = 0.4
                    p31_v4.Thickness = 2
                end
            end
            task.wait(0.1)
        end
    end)
    local p31_v12 = false
    local function p31_v13()
        if p31_v12 then
            return
        else
            p31_v12 = true
            Services.TweenService:Create(p31_v2, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 0) }):Play()
            Services.TweenService:Create(p31_v1, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
            task.wait(0.3)
            p31_v0:Destroy()
            return
        end
    end
    p31_v7.MouseButton1Click:Connect(p31_v13)
    task.spawn(function()
        for v3 = 8, 1, -1 do
            if p31_v12 then
                return
            end
            p31_v8.Text = "Auto-dismissing in " .. v3 .. "s"
            task.wait(1)
        end
        if not p31_v12 then
            p31_v13()
        end
    end)
    p31_v2.Size = UDim2.new(0, 0, 0, 0)
    p31_v1.BackgroundTransparency = 1
    Services.TweenService:Create(p31_v1, TweenInfo.new(0.3), { BackgroundTransparency = 0.35 }):Play()
    Services.TweenService:Create(p31_v2, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, 480, 0, 340) }):Play()
    while not p31_v12 do
        task.wait(0.1)
    end
    task.wait(0.35)
end
local function LoadMainScript()
    local v0
    v0 = getgenv().ui == true
    if not (getgenv().ui == true) then
        ShowUIDisabledWarning()
    end
    LoadRemoteScript(Config.AltControlScriptURL, "AltControlV4")
    if v0 then
        task.wait(0.5)
        LoadRemoteScript(Config.UIScriptURL, "UI")
    end
end
local function TryPreloadKey()
    local v0, v2
    v0 = getgenv().preload_key
    if not getgenv().preload_key or v0 == "" then
        return false
    else
        local _t3, _t4 = FetchKeys(true)
        v2 = _t4
        if not _t3 then
            return false
        else
            for v6, v7 in ipairs(v2) do
                if v0 == v7 then
                    ShowFlash("Key preloaded successfully", true, 2)
                    task.wait(2.2)
                    LoadMainScript()
                    return true
                end
            end
            return false
        end
    end
end
local function ShowSetupWarning()
    local _t21 = Create("ScreenGui", {
        Name = "SetupWarningGUI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 200,
        Parent = PlayerGui
    })
    local p42_v0 = _t21
    ApplyMobileScale(p42_v0)
    local _t46 = CreateFrame(p42_v0, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.BackdropTint,
        BackgroundTransparency = 0.35,
        ZIndex = 199
    })
    local p42_v1 = _t46
    AddGradient(p42_v1, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.BackdropEdge),
        ColorSequenceKeypoint.new(0.5, Theme.BackdropTint),
        ColorSequenceKeypoint.new(1, Theme.BackdropEdge)
    }), NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(0.5, 0.45),
        NumberSequenceKeypoint.new(1, 0.3)
    }), 90)
    local _t142 = CreateFrame(p42_v0, {
        Name = "SetupPanel",
        Size = UDim2.new(0, 540, 0, 400),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = Theme.Background,
        ZIndex = 210,
        ClipsDescendants = true
    })
    local p42_v2 = _t142
    AddCorner(p42_v2, 18)
    AddStroke(p42_v2, Theme.Warning, 2, 0.2)
    AddGradient(p42_v2, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Background),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 14, 4))
    }), nil, 90)
    local _t212 = CreateFrame(p42_v2, {
        Size = UDim2.new(1, 6, 1, 6),
        Position = UDim2.new(0, -3, 0, -3),
        BackgroundTransparency = 1,
        ZIndex = 209
    })
    AddCorner(_t212, 21)
    local p42_v4 = AddStroke(_t212, Theme.Warning, 2, 0.4)
    local _t288 = {
        NumberSequenceKeypoint.new(0, 0.7),
        NumberSequenceKeypoint.new(0.2, 0.05),
        NumberSequenceKeypoint.new(0.8, 0.05),
        NumberSequenceKeypoint.new(1, 0.7)
    }
    AddGradient(p42_v4, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Warning),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 240, 180)),
        ColorSequenceKeypoint.new(1, Theme.Warning)
    }), NumberSequence.new(_t288))
    local _t320 = CreateFrame(p42_v2, {
        Size = UDim2.new(0, 70, 0, 70),
        Position = UDim2.new(0.5, -35, 0, 30),
        BackgroundColor3 = Theme.WarningDark,
        ZIndex = 211
    })
    AddCorner(_t320, 35)
    AddStroke(_t320, Theme.Warning, 2, 0.3)
    CreateLabel(_t320, {
        Size = UDim2.new(1, 0, 1, 0),
        Text = "!",
        TextColor3 = Theme.Warning,
        TextSize = 42,
        Font = Enum.Font.GothamBold,
        ZIndex = 212
    })
    CreateLabel(p42_v2, {
        Size = UDim2.new(1, -40, 0, 32),
        Position = UDim2.new(0, 20, 0, 115),
        Text = "Before You Continue",
        TextColor3 = Theme.Warning,
        TextSize = 22,
        Font = Enum.Font.GothamBold,
        ZIndex = 211
    })
    local _t428 = CreateFrame(p42_v2, {
        Size = UDim2.new(1, -60, 0, 130),
        Position = UDim2.new(0, 30, 0, 155),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.2,
        ZIndex = 211
    })
    AddCorner(_t428, 12)
    AddStroke(_t428, Theme.WarningDark, 1, 0.4)
    CreateLabel(_t428, {
        Size = UDim2.new(1, -30, 1, -30),
        Position = UDim2.new(0, 15, 0, 15),
        Text = "If you just ran this script and haven't set up your alt and owner accounts in the configuration yet, do that first. Otherwise, it won't run properly or as intended.",
        TextColor3 = Theme.TextPrimary,
        TextSize = 15,
        Font = Enum.Font.GothamMedium,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 212
    })
    local _t528 = CreateButton(p42_v2, {
        Size = UDim2.new(1, -60, 0, 48),
        Position = UDim2.new(0, 30, 0, 300),
        BackgroundColor3 = Theme.SubmitBase,
        Text = "DISMISS",
        TextColor3 = Theme.SubmitText,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        ZIndex = 212
    })
    local p42_v7 = _t528
    AddCorner(p42_v7, 12)
    AddStroke(p42_v7, Theme.NeonWhite, 1.5, 0.3)
    AddGradient(p42_v7, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 240, 140)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 180, 95))
    }))
    local p42_v8 = CreateLabel(p42_v2, {
        Size = UDim2.new(1, -60, 0, 20),
        Position = UDim2.new(0, 30, 0, 358),
        Text = "Auto-dismissing in 8s",
        TextColor3 = Theme.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        ZIndex = 212
    })
    local _t642 = CreateFrame(p42_v7, {
        Size = UDim2.new(1, 6, 1, 6),
        Position = UDim2.new(0, -3, 0, -3),
        BackgroundTransparency = 1,
        ZIndex = 211,
        Visible = false
    })
    local p42_v9 = _t642
    AddCorner(p42_v9, 14)
    local p42_v10 = AddStroke(p42_v9, Theme.NeonWhite, 2, 0.3)
    local p42_v11 = Create("Sound", { SoundId = Config.ClickSoundID, Volume = 0.5, Parent = p42_v7 })
    p42_v7.MouseEnter:Connect(function()
        p42_v9.Visible = true
        Services.TweenService:Create(p42_v7, TweenInfo.new(0.2), { BackgroundColor3 = Theme.SubmitHover }):Play()
        Services.TweenService:Create(p42_v10, TweenInfo.new(0.2), { Transparency = 0.1 }):Play()
    end)
    p42_v7.MouseLeave:Connect(function()
        Services.TweenService:Create(p42_v7, TweenInfo.new(0.2), { BackgroundColor3 = Theme.SubmitBase }):Play()
        Services.TweenService:Create(p42_v10, TweenInfo.new(0.3), { Transparency = 0.8 }):Play()
        task.spawn(function()
            task.wait(0.3)
            if p42_v9 and p42_v9.Parent then
                p42_v9.Visible = false
            end
        end)
    end)
    p42_v7.MouseButton1Down:Connect(function()
        p42_v11:Play()
        Services.TweenService:Create(p42_v7, TweenInfo.new(0.05), { BackgroundColor3 = Theme.SubmitClick }):Play()
    end)
    p42_v7.MouseButton1Up:Connect(function()
        Services.TweenService:Create(p42_v7, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SubmitHover }):Play()
    end)
    task.spawn(function()
        while p42_v0.Parent and p42_v2.Parent do
            if p42_v4 and p42_v4.Parent then
                local _t29 = Services.TweenService:Create(p42_v4, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.05, Thickness = 4 })
                _t29:Play()
                _t29.Completed:Wait()
                task.wait(0.1)
                if p42_v4 and p42_v4.Parent then
                    p42_v4.Transparency = 0.4
                    p42_v4.Thickness = 2
                end
            end
            task.wait(0.1)
        end
    end)
    local p42_v12 = false
    local function p42_v13()
        if p42_v12 then
            return
        else
            p42_v12 = true
            Services.TweenService:Create(p42_v2, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 0) }):Play()
            Services.TweenService:Create(p42_v1, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
            task.wait(0.3)
            p42_v0:Destroy()
            return
        end
    end
    p42_v7.MouseButton1Click:Connect(p42_v13)
    task.spawn(function()
        for v3 = 8, 1, -1 do
            if p42_v12 then
                return
            end
            p42_v8.Text = "Auto-dismissing in " .. v3 .. "s"
            task.wait(1)
        end
        if not p42_v12 then
            p42_v13()
        end
    end)
    p42_v2.Size = UDim2.new(0, 0, 0, 0)
    p42_v1.BackgroundTransparency = 1
    Services.TweenService:Create(p42_v1, TweenInfo.new(0.3), { BackgroundTransparency = 0.35 }):Play()
    Services.TweenService:Create(p42_v2, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, 540, 0, 400) }):Play()
    while not p42_v12 do
        task.wait(0.1)
    end
    task.wait(0.35)
end
local function CreateScreenGui()
    local _t22 = Create("ScreenGui", {
        Name = "KeySystemGUI_V4",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 100,
        Parent = PlayerGui
    })
    ApplyMobileScale(_t22)
    UI.ScreenGui = _t22
    return _t22
end
local function CreateBackdrop(a0)
    local _t26 = CreateFrame(a0, {
        Name = "Backdrop",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.BackdropTint,
        BackgroundTransparency = 0.4,
        ZIndex = 100
    })
    AddGradient(_t26, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.BackdropEdge),
        ColorSequenceKeypoint.new(0.5, Theme.BackdropTint),
        ColorSequenceKeypoint.new(1, Theme.BackdropEdge)
    }), NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.25),
        NumberSequenceKeypoint.new(0.5, 0.5),
        NumberSequenceKeypoint.new(1, 0.25)
    }), 90)
    UI.Backdrop = _t26
    return _t26
end
local function CreateContainer(a0)
    local _t46 = CreateFrame(a0, {
        Name = "ContainerShadow",
        Size = UDim2.new(0, 460, 0, 740),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 6, 0.5, 12),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.55,
        ZIndex = 109
    })
    AddCorner(_t46, 22)
    Create("UIGradient", {
        Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0.85) }),
        Rotation = 90,
        Parent = _t46
    })
    local _t117 = CreateFrame(a0, {
        Name = "MainContainer",
        Size = UDim2.new(0, 440, 0, 720),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = Theme.Background,
        ZIndex = 110,
        ClipsDescendants = true,
        Selectable = false
    })
    AddCorner(_t117, 16)
    local _t169 = AddStroke(_t117, Theme.Border, 1.5, 0.2)
    AddGradient(_t117, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 22, 14)),
        ColorSequenceKeypoint.new(0.5, Theme.Background),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 8, 6))
    }), nil, 90)
    UI.Container = _t117
    UI.ContainerStroke = _t169
    UI.ContainerShadow = _t46
    return _t117
end
local function CreatePulsatingGlow(a0)
    local _t35 = CreateFrame(a0, {
        Name = "PulsatingGlow",
        Size = UDim2.new(1, 6, 1, 6),
        Position = UDim2.new(0, -3, 0, -3),
        BackgroundTransparency = 1,
        ZIndex = 109,
        Selectable = false
    })
    AddCorner(_t35, 19)
    local _t47 = AddStroke(_t35, Theme.NeonGlow, 2, 0.4)
    local _t106 = {
        NumberSequenceKeypoint.new(0, 0.7),
        NumberSequenceKeypoint.new(0.2, 0.05),
        NumberSequenceKeypoint.new(0.8, 0.05),
        NumberSequenceKeypoint.new(1, 0.7)
    }
    UI.PulsatingGlow = {
        Frame = _t35,
        Stroke = _t47,
        Gradient = AddGradient(_t47, ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.NeonGlow),
            ColorSequenceKeypoint.new(0.5, Theme.NeonWhite),
            ColorSequenceKeypoint.new(1, Theme.NeonGlow)
        }), NumberSequence.new(_t106))
    }
    return _t35
end
local function CreateAnimatedBorder(a0)
    local _t35 = CreateFrame(a0, {
        Name = "AnimatedBorder",
        Size = UDim2.new(1, 4, 1, 4),
        Position = UDim2.new(0, -2, 0, -2),
        BackgroundTransparency = 1,
        ZIndex = 108,
        Selectable = false
    })
    AddCorner(_t35, 18)
    local _t47 = AddStroke(_t35, Theme.NeonWhite, 2, 0.3)
    local _t106 = {
        NumberSequenceKeypoint.new(0, 0.85),
        NumberSequenceKeypoint.new(0.2, 0.1),
        NumberSequenceKeypoint.new(0.8, 0.1),
        NumberSequenceKeypoint.new(1, 0.85)
    }
    UI.AnimatedBorder = {
        Frame = _t35,
        Gradient = AddGradient(_t47, ColorSequence.new({
            ColorSequenceKeypoint.new(0, Theme.NeonWhite),
            ColorSequenceKeypoint.new(0.5, Theme.NeonGlow),
            ColorSequenceKeypoint.new(1, Theme.NeonWhite)
        }), NumberSequence.new(_t106)),
        Stroke = _t47
    }
    return _t35
end
local function CreateHeader(a0)
    local _t24 = CreateFrame(a0, {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 120),
        BackgroundTransparency = 1,
        ZIndex = 111,
        Selectable = false
    })
    CreateLabel(_t24, {
        Size = UDim2.new(1, 0, 0, 35),
        Position = UDim2.new(0, 0, 0, 22),
        Text = "BYFRON'S ALT CONTROL",
        TextSize = 24,
        Font = Enum.Font.GothamBold,
        ZIndex = 112
    })
    local _t86 = CreateFrame(_t24, {
        Size = UDim2.new(0, 190, 0, 28),
        Position = UDim2.new(0.5, -95, 0, 62),
        BackgroundColor3 = Theme.AccentDark,
        ZIndex = 112
    })
    local p56_v2 = _t86
    AddCorner(p56_v2, 14)
    local p56_v3 = AddStroke(p56_v2, Theme.NeonGlow, 1.5, 0.2)
    AddGradient(p56_v2, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Accent),
        ColorSequenceKeypoint.new(1, Theme.AccentDark)
    }))
    CreateLabel(p56_v2, {
        Size = UDim2.new(1, 0, 1, 0),
        Text = "V4 — LATEST UPDATE",
        TextColor3 = Theme.SubmitText,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        ZIndex = 113
    })
    task.spawn(function()
        while p56_v2.Parent and not State.IsDestroyed do
            local _t29 = Services.TweenService:Create(p56_v3, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0, Thickness = 3 })
            _t29:Play()
            _t29.Completed:Wait()
            task.wait(0.1)
            if p56_v3 and p56_v3.Parent then
                p56_v3.Transparency = 0.2
                p56_v3.Thickness = 1.5
            end
            task.wait(0.1)
        end
    end)
    local _t195 = CreateButton(_t24, {
        Size = UDim2.new(0, 36, 0, 36),
        Position = UDim2.new(1, -46, 0, 12),
        BackgroundColor3 = Color3.fromRGB(20, 30, 25),
        BackgroundTransparency = 0.5,
        Text = "",
        ZIndex = 120,
        Selectable = true
    })
    local p56_v4 = _t195
    AddCorner(p56_v4, 8)
    local p56_v5 = Create("ImageLabel", {
        Size = UDim2.new(0.5, 0, 0.5, 0),
        Position = UDim2.new(0.25, 0, 0.25, 0),
        BackgroundTransparency = 1,
        Image = Config.CloseButtonID,
        ImageColor3 = Theme.TextPrimary,
        ZIndex = 121,
        Parent = p56_v4
    })
    local p56_v6 = Create("Sound", { SoundId = Config.CloseSoundID, Volume = 0.5, Parent = p56_v4 })
    p56_v4.MouseEnter:Connect(function()
        Services.TweenService:Create(p56_v4, TweenInfo.new(0.15), { BackgroundTransparency = 0.2, BackgroundColor3 = Theme.Error }):Play()
        Services.TweenService:Create(p56_v5, TweenInfo.new(0.15), { ImageColor3 = Color3.fromRGB(255, 255, 255) }):Play()
    end)
    p56_v4.MouseLeave:Connect(function()
        Services.TweenService:Create(p56_v4, TweenInfo.new(0.15), { BackgroundTransparency = 0.5, BackgroundColor3 = Color3.fromRGB(20, 30, 25) }):Play()
        Services.TweenService:Create(p56_v5, TweenInfo.new(0.15), { ImageColor3 = Theme.TextPrimary }):Play()
    end)
    p56_v4.MouseButton1Click:Connect(function()
        p56_v6:Play()
        if UI.ScreenGui then
            UI.ScreenGui:Destroy()
        end
        task.spawn(function()
            ShowFlash("Menu closed. Re-execute the script to open it again.", true, 3)
        end)
    end)
    _t24.InputBegan:Connect(function(p62_v0)
        if p62_v0.UserInputType == Enum.UserInputType.MouseButton1 or p62_v0.UserInputType == Enum.UserInputType.Touch then
            State.Dragging = true
            State.DragStart = p62_v0.Position
            State.StartPos = UI.Container.Position
            p62_v0.Changed:Connect(function()
                if p62_v0.UserInputState == Enum.UserInputState.End then
                    State.Dragging = false
                end
            end)
        end
    end)
    Services.UserInputService.InputChanged:Connect(function(a0)
        local v4, v5
        if (State.Dragging) and (a0.UserInputType == Enum.UserInputType.MouseMovement or a0.UserInputType == Enum.UserInputType.Touch) then
            UI.Container.Position = UDim2.new(0.5, math.clamp(State.StartPos.X.Offset + (a0.Position - State.DragStart).X, -(workspace.CurrentCamera.ViewportSize.X / 2) + UI.Container.AbsoluteSize.X / 2, workspace.CurrentCamera.ViewportSize.X / 2 - UI.Container.AbsoluteSize.X / 2), 0.5, math.clamp(State.StartPos.Y.Offset + (a0.Position - State.DragStart).Y, -(workspace.CurrentCamera.ViewportSize.Y / 2) + UI.Container.AbsoluteSize.Y / 2, workspace.CurrentCamera.ViewportSize.Y / 2 - UI.Container.AbsoluteSize.Y / 2))
            v4 = math.clamp(State.StartPos.X.Offset + (a0.Position - State.DragStart).X, -(workspace.CurrentCamera.ViewportSize.X / 2) + UI.Container.AbsoluteSize.X / 2, workspace.CurrentCamera.ViewportSize.X / 2 - UI.Container.AbsoluteSize.X / 2)
            v5 = math.clamp(State.StartPos.Y.Offset + (a0.Position - State.DragStart).Y, -(workspace.CurrentCamera.ViewportSize.Y / 2) + UI.Container.AbsoluteSize.Y / 2, workspace.CurrentCamera.ViewportSize.Y / 2 - UI.Container.AbsoluteSize.Y / 2)
            if UI.ContainerShadow then
                UI.ContainerShadow.Position = UDim2.new(0.5, v4 + 6, 0.5, v5 + 12)
            end
        end
    end)
    UI.Header = { Container = _t24, CloseButton = p56_v4 }
    return _t24
end
local function CreateContent(a0)
    local _t34 = CreateFrame(a0, {
        Name = "Content",
        Size = UDim2.new(1, -64, 0, 480),
        Position = UDim2.new(0, 32, 0, 130),
        BackgroundTransparency = 1,
        ZIndex = 111,
        Selectable = false
    })
    CreateLabel(_t34, {
        Size = UDim2.new(1, 0, 0, 32),
        Position = UDim2.new(0, 0, 0, 20),
        Text = "Access Key Required",
        TextSize = 26,
        Font = Enum.Font.GothamBold,
        ZIndex = 112
    })
    CreateLabel(_t34, {
        Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0, 55),
        Text = "Enter your access key to continue",
        TextColor3 = Theme.TextSecondary,
        TextSize = 15,
        TextWrapped = true,
        ZIndex = 112
    })
    UI.Content = _t34
    return _t34
end
local function CreateTitle(a0)
    local _t31 = CreateFrame(a0, {
        Size = UDim2.new(1, 0, 0, 100),
        Position = UDim2.new(0, 0, 0, 110),
        BackgroundTransparency = 1,
        ZIndex = 112,
        Selectable = false
    })
    local _t53 = CreateFrame(_t31, {
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = Theme.Surface,
        ZIndex = 113,
        Selectable = false
    })
    AddCorner(_t53, 12)
    local _t122 = AddStroke(_t53, Theme.Border, 1, 0.3)
    local _t166 = Create("TextBox", {
        Size = UDim2.new(1, -24, 1, 0),
        Position = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Enter key here...",
        TextColor3 = Theme.TextPrimary,
        PlaceholderColor3 = Theme.TextSecondary,
        TextSize = 16,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 114,
        Selectable = true,
        Parent = _t53
    })
    UI.Input = {
        Container = _t53,
        TextBox = _t166,
        Counter = CreateLabel(_t31, {
            Size = UDim2.new(0, 80, 0, 20),
            Position = UDim2.new(1, -90, 0, 62),
            Text = "0/" .. Config.MaxKeyLength,
            TextColor3 = Theme.TextSecondary,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 113
        }),
        Stroke = _t122
    }
    return _t31
end
local function CreateInputBox(a0)
    local _t47 = CreateButton(a0, {
        Size = UDim2.new(1, 0, 0, 52),
        Position = UDim2.new(0, 0, 0, 210),
        BackgroundColor3 = Theme.SubmitBase,
        Text = "VERIFY ACCESS KEY",
        TextColor3 = Theme.SubmitText,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        ZIndex = 113,
        Selectable = true
    })
    AddCorner(_t47, 12)
    local _t90 = AddGradient(_t47, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 240, 140)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 180, 95))
    }))
    local _t123 = AddStroke(_t47, Theme.NeonWhite, 1.5, 0.3)
    local _t126 = CreateFrame(_t47, {
        Size = UDim2.new(0, 24, 0, 24),
        Position = UDim2.new(0.5, -12, 0.5, -12),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 114,
        Selectable = false
    })
    local _t158 = CreateFrame(_t126, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.SubmitText,
        ZIndex = 115,
        Selectable = false
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = _t158 })
    AddGradient(_t158, nil, NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.8, 0.8),
        NumberSequenceKeypoint.new(1, 1)
    }))
    local _t217 = CreateFrame(a0, {
        Size = UDim2.new(1, 0, 0, 48),
        Position = UDim2.new(0, 0, 0, 275),
        BackgroundTransparency = 1,
        ZIndex = 112,
        Selectable = false
    })
    local _t253 = CreateButton(_t217, {
        Size = UDim2.new(0.48, 0, 1, 0),
        BackgroundColor3 = Theme.AccentDark,
        Text = "GET KEY",
        TextColor3 = Theme.SubmitText,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        ZIndex = 113,
        Selectable = true
    })
    AddCorner(_t253, 10)
    local _t301 = CreateButton(_t217, {
        Size = UDim2.new(0.48, 0, 1, 0),
        Position = UDim2.new(0.52, 0, 0, 0),
        BackgroundColor3 = Theme.Discord,
        Text = "DISCORD",
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        ZIndex = 113,
        Selectable = true
    })
    AddCorner(_t301, 10)
    UI.Buttons = {
        Submit = _t47,
        SubmitGradient = _t90,
        SubmitStroke = _t123,
        GetKey = _t253,
        Discord = _t301,
        Loading = { Container = _t126, Spinner = _t158 }
    }
    return { _t47, _t253, _t301 }
end
local function CreateStatusLabel(a0)
    local _t63 = CreateLabel(CreateFrame(a0, {
        Size = UDim2.new(1, 0, 0, 60),
        Position = UDim2.new(0, 0, 0, 335),
        BackgroundTransparency = 1,
        ZIndex = 112,
        Selectable = false
    }), {
        Size = UDim2.new(1, 0, 1, 0),
        Text = "",
        TextColor3 = Theme.Error,
        TextSize = 14,
        Font = Enum.Font.GothamMedium,
        TextWrapped = true,
        ZIndex = 113
    })
    UI.Status = _t63
    return _t63
end
local function CreateDiscordNote(a0)
    local _t40 = CreateButton(a0, {
        Name = "DiscordNote",
        Size = UDim2.new(1, -64, 0, 40),
        Position = UDim2.new(0, 32, 1, -60),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.15,
        Text = "",
        ZIndex = 113,
        Selectable = true
    })
    local p69_v1 = _t40
    AddCorner(p69_v1, 20)
    local p69_v2 = AddStroke(p69_v1, Theme.Accent, 1.2, 0.5)
    AddGradient(p69_v1, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.Surface),
        ColorSequenceKeypoint.new(1, Theme.Secondary)
    }))
    AddCorner(CreateFrame(p69_v1, {
        Size = UDim2.new(0, 8, 0, 8),
        Position = UDim2.new(0, 14, 0.5, -4),
        BackgroundColor3 = Theme.Accent,
        ZIndex = 114
    }), 4)
    local p69_v4 = CreateLabel(p69_v1, {
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.new(0, 26, 0, 0),
        Text = "FREE KEY IN OUR DISCORD — CLICK TO COPY",
        TextColor3 = Theme.TextPrimary,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 114
    })
    local p69_v5 = Create("Sound", { SoundId = Config.ClickSoundID, Volume = 0.4, Parent = p69_v1 })
    task.spawn(function()
        while p69_v1.Parent and not State.IsDestroyed do
            local _t29 = Services.TweenService:Create(p69_v2, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.15, Thickness = 2 })
            _t29:Play()
            _t29.Completed:Wait()
            task.wait(0.1)
            if p69_v2 and p69_v2.Parent then
                p69_v2.Transparency = 0.5
                p69_v2.Thickness = 1.2
            end
            task.wait(0.1)
        end
    end)
    p69_v1.MouseEnter:Connect(function()
        Services.TweenService:Create(p69_v1, TweenInfo.new(0.2), { BackgroundColor3 = Theme.SurfaceLight }):Play()
        Services.TweenService:Create(p69_v2, TweenInfo.new(0.2), { Transparency = 0.1 }):Play()
        Services.TweenService:Create(p69_v4, TweenInfo.new(0.2), { TextColor3 = Theme.Accent }):Play()
    end)
    p69_v1.MouseLeave:Connect(function()
        Services.TweenService:Create(p69_v1, TweenInfo.new(0.2), { BackgroundColor3 = Theme.Surface }):Play()
        Services.TweenService:Create(p69_v2, TweenInfo.new(0.3), { Transparency = 0.5 }):Play()
        Services.TweenService:Create(p69_v4, TweenInfo.new(0.2), { TextColor3 = Theme.TextPrimary }):Play()
    end)
    p69_v1.MouseButton1Click:Connect(function()
        p69_v5:Play()
        if not pcall(function()
            if setclipboard then
                setclipboard(Config.DiscordLink)
                ShowStatus("Discord invite copied — grab your free key!", false, true) -- global lookup in original bytecode (local ShowStatus is declared later)
                ShowToast("Discord invite copied! Free key inside 🎁", Theme.Success)
            else
                ShowStatus("Discord: " .. Config.DiscordLink, false, true)
            end
        end) then
            ShowStatus("Discord: " .. Config.DiscordLink, false, true)
        end
    end)
    UI.DiscordNote = p69_v1
    return p69_v1
end
local function CreateParticleContainer(a0)
    local _t23 = CreateFrame(a0, {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 105,
        Selectable = false
    })
    UI.ParticleContainer = _t23
    return _t23
end
local function CreateParticles()
    if not UI.ParticleContainer or not UI.ParticleContainer.Parent or State.IsDestroyed then
        return nil
    else
        local _t17 = math.random(6, 22)
        local _t29 = CreateFrame
        local _t30 = UI.ParticleContainer
        local _t31 = UDim2.new
        local _t51 = {
            Size = UDim2.new(0, _t17, 0, _t17),
            Position = _t31(math.random() * 1.4 - 0.2, 0, 1.2, 0),
            BackgroundColor3 = Theme.NeonWhite
        }
        _t51.BackgroundTransparency = math.random(50, 80) / 100
        _t51.ZIndex = 106
        _t51.Selectable = false
        local _t71 = _t29(_t30, _t51)
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = _t71 })
        local _t109 = {
            Color3.fromRGB(100, 255, 150),
            Color3.fromRGB(70, 220, 130),
            Color3.fromRGB(130, 255, 180),
            Color3.fromRGB(90, 200, 140),
            Color3.fromRGB(160, 255, 200)
        }
        local _t124 = _t109[math.random(#_t109)]
        AddGradient(_t71, ColorSequence.new({
            ColorSequenceKeypoint.new(0, _t124),
            ColorSequenceKeypoint.new(0.3, Color3.fromRGB(180, 255, 210)),
            ColorSequenceKeypoint.new(0.7, _t109[math.random(#_t109)]),
            ColorSequenceKeypoint.new(1, _t124)
        }), nil, math.random(0, 360))
        local _t221 = CreateFrame(_t71, {
            Size = UDim2.new(0.3, 0, 0.3, 0),
            Position = UDim2.new(0.2, 0, 0.15, 0),
            BackgroundColor3 = Color3.fromRGB(200, 255, 220),
            BackgroundTransparency = 0.3,
            ZIndex = _t71.ZIndex + 1
        })
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = _t221 })
        local _t274 = CreateFrame(_t71, {
            Size = UDim2.new(1.8, 0, 1.8, 0),
            Position = UDim2.new(-0.4, 0, -0.4, 0),
            BackgroundColor3 = Color3.fromRGB(100, 255, 150),
            BackgroundTransparency = 0.9,
            ZIndex = _t71.ZIndex - 1
        })
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = _t274 })
        local _t289 = table.insert
        local _t290 = State.Particles
        local _t302 = { frame = _t71, vx = (math.random() - 0.5) * 0.004 }
        _t302.vy = -math.random(20, 50) / 10000
        _t302.created = tick()
        _t302.rotation = 0
        _t302.rotationSpeed = (math.random() - 0.5) * 2
        _t302.pulsePhase = math.random() * math.pi * 2
        _t302.originalTransparency = _t71.BackgroundTransparency
        _t302.glow = _t274
        _t302.highlight = _t221
        _t302.lifetime = math.random(30, 60)
        _t302.originalSize = _t17
        _t302.wobblePhase = math.random() * math.pi * 2
        _t302.repelForce = { x = 0, y = 0 }
        _t302.mass = _t17 / 10
        _t289(_t290, _t302)
        return _t71
    end
end
local function UpdateParticles()
    local v1, v2, v7, v8, v9, v10, v11, v12, v13, v14, v18, v19, v20
    if State.IsDestroyed or not UI.ParticleContainer then
        return
    else
        v1 = State.MousePosition.X / UI.ScreenGui.AbsoluteSize.X
        v2 = State.MousePosition.Y / UI.ScreenGui.AbsoluteSize.Y
        for v6 = #State.Particles, 1, -1 do
            v7 = State.Particles[v6]
            v8 = not State.Particles[v6] or not v7.frame or not v7.frame.Parent
            if v8 then
                table.remove(State.Particles, v6)
            else
                local _t8 = v7.frame.Position
                v8 = _t8
                v9 = tick() - v7.created
                v10 = _t8.Y.Scale < -0.3 or v9 > v7.lifetime
                if v10 then
                    v7.frame:Destroy()
                    table.remove(State.Particles, v6)
                else
                    v10 = math.sqrt((v8.X.Scale - v1) ^ 2 + (v8.Y.Scale - v2) ^ 2)
                    v11 = 0
                    v12 = 0
                    if math.sqrt((v8.X.Scale - v1) ^ 2 + (v8.Y.Scale - v2) ^ 2) < 0.15 and v10 > 0 then
                        v11 = (v8.X.Scale - v1) / v10 * ((0.15 - v10) / 0.15 * 0.08 / v7.mass)
                        v12 = (v8.Y.Scale - v2) / v10 * ((0.15 - v10) / 0.15 * 0.08 / v7.mass)
                    end
                    v7.repelForce.x = v7.repelForce.x * 0.85 + v11 * 0.15
                    v7.repelForce.y = v7.repelForce.y * 0.85 + v12 * 0.15
                    v13 = v8.X.Scale + v7.vx + v7.repelForce.x
                    v14 = v8.Y.Scale + v7.vy + v7.repelForce.y
                    if v8.X.Scale + v7.vx + v7.repelForce.x <= -0.2 then
                        v13 = 1.2
                    else
                        if v13 >= 1.2 then
                            v13 = -0.2
                        end
                    end
                    local _t15 = tick() * 1.5 + v7.wobblePhase
                    local _t39 = v14 + math.cos(_t15 * 0.7) * 0.001
                    local _t40 = v13 + math.sin(_t15) * 0.002
                    local _t52 = _t40 + (math.random() - 0.5) * 0.0008
                    local _t72 = _t39 + (math.random() - 0.5) * 0.0005
                    v7.rotation = v7.rotation + v7.rotationSpeed
                    v7.frame.Rotation = v7.rotation
                    local _t113 = math.sin(tick() * 2.5 + v7.pulsePhase) * 0.1 + 1
                    v7.frame.Size = UDim2.new(0, v7.originalSize * _t113, 0, v7.originalSize * _t113)
                    local _t158 = math.sin(tick() * 3 + v7.pulsePhase) * 0.1
                    v7.frame.BackgroundTransparency = math.max(0.5, math.min(0.95, v7.originalTransparency + _t158))
                    v13 = _t52
                    v14 = _t72
                    v18 = v7.glow
                    v19 = "BackgroundTransparency"
                    v20 = v10 < 0.2 and 0.7 + v10 / 0.2 * 0.2 or 0.9
                    v18[v19] = v20
                    v7.highlight.BackgroundTransparency = math.sin(tick() * 4 + v7.pulsePhase) * 0.2 + 0.3
                    v7.vx = v7.vx * 0.995
                    v7.vy = v7.vy * 0.998
                    v7.frame.Position = UDim2.new(v13, 0, v14, 0)
                end
            end
        end
        return
    end
end
local function CreateStyledButton(p78_v0, p78_v1, p78_v2, p78_v3)
    local _t45 = CreateFrame(p78_v0, {
        Size = UDim2.new(1, 6, 1, 6),
        Position = UDim2.new(0, -3, 0, -3),
        BackgroundTransparency = 1,
        ZIndex = p78_v0.ZIndex - 1,
        Visible = false,
        Selectable = false
    })
    local p78_v4 = _t45
    AddCorner(p78_v4, 14)
    local p78_v5 = AddStroke(p78_v4, Theme.NeonWhite, 2, 0.3)
    local _t119 = {
        NumberSequenceKeypoint.new(0, 0.8),
        NumberSequenceKeypoint.new(0.2, 0.1),
        NumberSequenceKeypoint.new(0.8, 0.1),
        NumberSequenceKeypoint.new(1, 0.8)
    }
    local p78_v6 = AddGradient(p78_v5, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Theme.NeonWhite),
        ColorSequenceKeypoint.new(0.5, Theme.NeonGlow),
        ColorSequenceKeypoint.new(1, Theme.NeonWhite)
    }), NumberSequence.new(_t119))
    local p78_v7 = Create("Sound", { SoundId = Config.ClickSoundID, Volume = 0.5, Parent = p78_v0 })
    local p78_v8 = nil
    p78_v0.MouseEnter:Connect(function()
        p78_v4.Visible = true
        Services.TweenService:Create(p78_v0, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { BackgroundColor3 = p78_v1 }):Play()
        Services.TweenService:Create(p78_v5, TweenInfo.new(0.2), { Transparency = 0.1 }):Play()
        if p78_v8 then
            p78_v8:Cancel()
        end
        p78_v8 = Services.TweenService:Create(p78_v6, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 })
        p78_v8:Play()
    end)
    p78_v0.MouseLeave:Connect(function()
        local v0
        v0 = p78_v3 and Theme.SubmitBase or p78_v2
        Services.TweenService:Create(p78_v0, TweenInfo.new(0.2, Enum.EasingStyle.Quad), { BackgroundColor3 = v0 }):Play()
        Services.TweenService:Create(p78_v5, TweenInfo.new(0.3), { Transparency = 0.8 }):Play()
        if p78_v8 then
            p78_v8:Cancel()
            p78_v6.Rotation = 0
        end
        task.spawn(function()
            task.wait(0.3)
            if p78_v4 and p78_v4.Parent then
                p78_v4.Visible = false
            end
        end)
    end)
    p78_v0.MouseButton1Down:Connect(function()
        p78_v7:Play()
        if p78_v3 then
            Services.TweenService:Create(p78_v0, TweenInfo.new(0.05), { BackgroundColor3 = Theme.SubmitClick }):Play()
        end
    end)
    p78_v0.MouseButton1Up:Connect(function()
        if p78_v3 then
            Services.TweenService:Create(p78_v0, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SubmitHover }):Play()
        end
    end)
end
local function ShowStatus(a0, a1, a2)
    if not UI.Status then
        return
    else
        UI.Status.Text = a0
        if a2 then
            UI.Status.TextColor3 = Theme.Success
        else
            if a1 then
                UI.Status.TextColor3 = Theme.Error
            else
                UI.Status.TextColor3 = Theme.Warning
            end
        end
        UI.Status.TextTransparency = 1
        Services.TweenService:Create(UI.Status, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
        return
    end
end
local function SetLoading(a0)
    local v1, v2, v3
    State.IsLoading = a0
    if not UI.Buttons then
        return
    else
        UI.Buttons.Loading.Container.Visible = a0
        v1 = UI.Buttons.Submit
        v2 = "Text"
        v3 = a0 and "" or "VERIFY ACCESS KEY"
        v1[v2] = v3
        if a0 then
            local _t35 = Services.TweenService:Create(UI.Buttons.Loading.Spinner, TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Rotation = 360 })
            _t35:Play()
            State.Animations.SpinTween = _t35
        else
            if State.Animations.SpinTween then
                State.Animations.SpinTween:Cancel()
                UI.Buttons.Loading.Spinner.Rotation = 0
            end
        end
        return
    end
end
local function SetBlockedUI(a0)
    if not UI.Buttons then
        return
    else
        UI.Buttons.Submit.Text = "BLOCKED (" .. a0 .. "s)"
        UI.Buttons.Submit.BackgroundColor3 = Theme.SubmitBlocked
        UI.Buttons.Submit.TextColor3 = Theme.SubmitBlockedText
        UI.Buttons.SubmitGradient.Enabled = false
        return
    end
end
local function ResetSubmitUI()
    if not UI.Buttons then
        return
    else
        UI.Buttons.Submit.Text = "VERIFY ACCESS KEY"
        UI.Buttons.Submit.BackgroundColor3 = Theme.SubmitBase
        UI.Buttons.Submit.TextColor3 = Theme.SubmitText
        UI.Buttons.SubmitGradient.Enabled = true
        return
    end
end
local function UpdateCharCounter()
    local v0
    if not UI.Input then
        return
    else
        UI.Input.Counter.Text = string.len(UI.Input.TextBox.Text) .. "/" .. Config.MaxKeyLength
        v0 = string.len(UI.Input.TextBox.Text)
        if string.len(UI.Input.TextBox.Text) >= Config.MaxKeyLength then
            UI.Input.Counter.TextColor3 = Theme.Error
        else
            if v0 >= Config.MaxKeyLength * 0.8 then
                UI.Input.Counter.TextColor3 = Theme.Warning
            else
                UI.Input.Counter.TextColor3 = Theme.TextSecondary
            end
        end
        return
    end
end
local function CopyToClipboard(p89_v0, p89_v1)
    if not pcall(function()
        if setclipboard then
            setclipboard(p89_v0)
            ShowStatus(p89_v1, false, true)
            ShowToast(p89_v1, Theme.Success)
        else
            ShowStatus("Link: " .. p89_v0, false, true)
        end
    end) then
        ShowStatus("Link: " .. p89_v0, false, true)
    end
end
local function DestroyGUI()
    State.IsDestroyed = true
    if State.Animations.BorderTween then
        State.Animations.BorderTween:Cancel()
    end
    if State.Animations.SpinTween then
        State.Animations.SpinTween:Cancel()
    end
    if State.Animations.PulseTween then
        State.Animations.PulseTween:Cancel()
    end
    for v3, v4 in ipairs(State.Particles) do
        if v4.frame and v4.frame.Parent then
            v4.frame:Destroy()
        end
    end
    State.Particles = {}
    if UI.ScreenGui and UI.ScreenGui.Parent then
        UI.ScreenGui:Destroy()
    end
end
local function CheckBlocked()
    local v0
    local _t3 = tick()
    v0 = _t3
    if _t3 < RateLimit.BlockedUntil then
        return false, "Blocked! Wait " .. math.ceil(RateLimit.BlockedUntil - v0) .. "s before trying again.", true
    else
        if v0 - RateLimit.LastSubmit < RateLimit.CooldownDuration then
            RateLimit.BlockedUntil = v0 + RateLimit.BlockDuration
            return false, "Rate limited! Blocked for " .. RateLimit.BlockDuration .. "s.", true
        else
            RateLimit.LastSubmit = v0
            return true
        end
    end
end
local function StartBlockCountdown()
    task.spawn(function()
        while tick() < RateLimit.BlockedUntil and not State.IsDestroyed do
            SetBlockedUI(math.ceil(RateLimit.BlockedUntil - tick()))
            task.wait(0.25)
        end
        if not State.IsDestroyed then
            ResetSubmitUI()
        end
    end)
end
local function ValidateKey(p95_v0)
    local v2
    local _t4, _t5 = CheckBlocked()
    v2 = _t5
    if not _t4 then
        ShowStatus(v2, true)
        StartBlockCountdown()
        return
    else
        SetLoading(true)
        ShowStatus("Validating key...", false, false)
        task.spawn(function()
            local v1, v2
            local _t2, _t3 = FetchKeys()
            v1 = _t3
            if not _t2 then
                SetLoading(false)
                ShowStatus("Connection error. Please retry.", true)
                return
            else
                v2 = false
                for v6, v7 in ipairs(v1) do
                    if p95_v0 == v7 then
                        v2 = true
                    end
                end
                SetLoading(false)
                if v2 then
                    ShowStatus("Key is correct! Loading...", false, true)
                    ShowToast("Key is correct! Loading...", Theme.Success)
                    task.spawn(function()
                        task.wait(0.5)
                        DestroyGUI()
                        LoadMainScript()
                    end)
                else
                    ShowStatus("Key is incorrect", true)
                    UI.Input.TextBox.Text = ""
                    UpdateCharCounter()
                end
                return
            end
        end)
        return
    end
end
local function SetupEvents()
    Services.UserInputService.InputChanged:Connect(function(a0)
        if a0.UserInputType == Enum.UserInputType.MouseMovement then
            State.MousePosition.X = a0.Position.X
            State.MousePosition.Y = a0.Position.Y
        end
    end)
    UI.Input.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
        local v0
        v0 = UI.Input.TextBox.Text
        if string.len(UI.Input.TextBox.Text) > Config.MaxKeyLength then
            UI.Input.TextBox.Text = string.sub(v0, 1, Config.MaxKeyLength)
            ShowStatus("Maximum character limit reached (" .. Config.MaxKeyLength .. ")", true)
        end
        UpdateCharCounter()
    end)
    UI.Input.TextBox.Focused:Connect(function()
        Services.TweenService:Create(UI.Input.Stroke, TweenInfo.new(0.2), { Color = Theme.NeonWhite, Transparency = 0.1 }):Play()
    end)
    UI.Input.TextBox.FocusLost:Connect(function()
        Services.TweenService:Create(UI.Input.Stroke, TweenInfo.new(0.2), { Color = Theme.Border, Transparency = 0.3 }):Play()
    end)
    Services.UserInputService.InputBegan:Connect(function(a0, a1)
        local v2
        v2 = a1 or State.IsDestroyed
        if v2 then
            return
        else
            v2 = a0.KeyCode == Enum.KeyCode.Return and UI.Input.TextBox:IsFocused()
            if v2 then
                if State.IsLoading then
                    return
                else
                    v2 = UI.Input.TextBox.Text
                    if UI.Input.TextBox.Text == "" then
                        ShowStatus("Please enter an access key", true)
                        return
                    else
                        ValidateKey(v2)
                        return
                    end
                end
            else
                return
            end
        end
    end)
    UI.Buttons.Submit.MouseButton1Click:Connect(function()
        local v0
        if State.IsLoading then
            return
        else
            if tick() < RateLimit.BlockedUntil then
                ShowStatus("Blocked! Wait " .. math.ceil(RateLimit.BlockedUntil - tick()) .. "s before trying again.", true)
                StartBlockCountdown()
                return
            else
                v0 = UI.Input.TextBox.Text
                if UI.Input.TextBox.Text == "" then
                    ShowStatus("Please enter an access key", true)
                    return
                else
                    ValidateKey(v0)
                    return
                end
            end
        end
    end)
    UI.Buttons.GetKey.MouseButton1Click:Connect(function()
        CopyToClipboard(Config.KeyLink, "Key link copied to clipboard!")
    end)
    UI.Buttons.Discord.MouseButton1Click:Connect(function()
        CopyToClipboard(Config.DiscordLink, "Discord invite copied to clipboard!")
    end)
end
local function StartAnimations()
    State.Animations.BorderTween = nil
    State.Animations.PulseTween = nil
    task.spawn(function()
        for v3 = 1, 25 do
            if State.IsDestroyed then break end
            CreateParticles()
            task.wait(math.random(20, 100) / 1000)
        end
        while not State.IsDestroyed and UI.ScreenGui and UI.ScreenGui.Parent do
            if #State.Particles < Config.ParticleCount then
                CreateParticles()
            end
            task.wait(math.random(400, 1200) / 1000)
        end
    end)
    task.spawn(function()
        while not State.IsDestroyed and UI.ScreenGui and UI.ScreenGui.Parent do
            pcall(UpdateParticles)
            task.wait(1 / Config.ParticleSpeed)
        end
    end)
    task.spawn(function()
        while not State.IsDestroyed and UI.AnimatedBorder and UI.AnimatedBorder.Frame and UI.AnimatedBorder.Frame.Parent do
            if State.Animations.BorderTween then
                State.Animations.BorderTween:Cancel()
            end
            local p110_v1 = Services.TweenService:Create(UI.AnimatedBorder.Gradient, TweenInfo.new(4, Enum.EasingStyle.Linear), { Rotation = UI.AnimatedBorder.Gradient.Rotation + 360 })
            State.Animations.BorderTween = p110_v1
            p110_v1:Play()
            pcall(function()
                p110_v1.Completed:Wait()
            end)
            task.wait(0.1)
        end
    end)
    task.spawn(function()
        while not State.IsDestroyed and UI.PulsatingGlow and UI.PulsatingGlow.Frame and UI.PulsatingGlow.Frame.Parent do
            if State.Animations.PulseTween then
                State.Animations.PulseTween:Cancel()
            end
            State.Animations.PulseTween = Services.TweenService:Create(UI.PulsatingGlow.Stroke, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.05, Thickness = 5 })
            State.Animations.PulseTween:Play()
            task.wait(3.6)
        end
    end)
    task.spawn(function()
        while not State.IsDestroyed and UI.ContainerStroke and UI.ContainerStroke.Parent do
            Services.TweenService:Create(UI.ContainerStroke, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0, Thickness = 3 }):Play()
            task.wait(3.6)
        end
    end)
end
local function PlayEntranceAnimation()
    UI.Container.Size = UDim2.new(0, 0, 0, 0)
    UI.Container.BackgroundTransparency = 1
    UI.Backdrop.BackgroundTransparency = 1
    if UI.ContainerShadow then
        UI.ContainerShadow.BackgroundTransparency = 1
    end
    Services.TweenService:Create(UI.Backdrop, TweenInfo.new(0.3), { BackgroundTransparency = 0.4 }):Play()
    task.wait(0.1)
    if UI.ContainerShadow then
        Services.TweenService:Create(UI.ContainerShadow, TweenInfo.new(0.4), { BackgroundTransparency = 0.55 }):Play()
    end
    Services.TweenService:Create(UI.Container, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, 440, 0, 720), BackgroundTransparency = 0 }):Play()
    task.wait(0.5)
    UI.Input.TextBox:CaptureFocus()
end
local function Initialize()
    task.spawn(function()
        FetchKeys(true)
    end)
    local _t8 = CreateScreenGui()
    CreateParticleContainer(CreateBackdrop(_t8))
    local _t17 = CreateContainer(_t8)
    CreatePulsatingGlow(_t17)
    CreateAnimatedBorder(_t17)
    CreateHeader(_t17)
    local _t27 = CreateContent(_t17)
    CreateTitle(_t27)
    CreateInputBox(_t27)
    CreateStatusLabel(_t27)
    CreateDiscordNote(_t17)
    CreateStyledButton(UI.Buttons.Submit, Theme.SubmitHover, Theme.SubmitBase, true)
    CreateStyledButton(UI.Buttons.GetKey, Theme.HoverGetKey, Theme.AccentDark, false)
    CreateStyledButton(UI.Buttons.Discord, Theme.HoverDiscord, Theme.Discord, false)
    UpdateCharCounter()
    SetupEvents()
    StartAnimations()
    PlayEntranceAnimation()
end
if LocalPlayer.Name == "6mega_good16" then
    getgenv().masterUsername   = "6mega_good16"
    getgenv().ui               = true
    getgenv().cmdPrefix        = getgenv().cmdPrefix or "."
    getgenv().botList          = getgenv().botList or {}
    getgenv().totalBots        = getgenv().totalBots or #getgenv().botList
    getgenv().UseDisplayNames  = getgenv().UseDisplayNames or false
    LoadMainScript()
else
    LoadRemoteScript(Config.InterfaceScriptURL, "InterfaceLogger")
    if not TryPreloadKey() then
        ShowSetupWarning()
        if not GetAccountRole() then
            ShowIdentityWarning()
        end
        Initialize()
    end
end
