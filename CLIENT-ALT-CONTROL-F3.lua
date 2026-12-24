if getgenv().__ByfronUI_cleanup then
    pcall(getgenv().__ByfronUI_cleanup)
    getgenv().__ByfronUI_cleanup = nil
end

do
    local BC = getgenv().ByfronControl
    if not BC or not BC.active then
        warn("[ByfronUI] ByfronControl not available — is V4 loaded?")
        return
    end
    if not BC.isOwner then
        print("[ByfronUI] Bot client — UI not mounted (Err 67).")
        return
    end

    local COMMAND_TOKEN = BC.commandToken or ""

    local Players         = game:GetService("Players")
    local UIS             = game:GetService("UserInputService")
    local TweenService    = game:GetService("TweenService")
    local HttpService     = game:GetService("HttpService")
    local TextChatService = game:GetService("TextChatService")
    local CAS             = game:GetService("ContextActionService")
    local camera          = workspace.CurrentCamera

    local IS_TOUCH = UIS.TouchEnabled and not UIS.KeyboardEnabled

    local player    = Players.LocalPlayer
    local PlayerGui = player:WaitForChild("PlayerGui")

    local GENV    = (type(getgenv) == "function" and getgenv()) or _G
    local botList = GENV.botList or {}

    local DEFAULT_KEY = Enum.KeyCode.Comma
    local function resolveKeybind()
        local raw = getgenv().uiKeybind or getgenv().uiToggleKey or getgenv().UIKeybind
        if raw == nil then return DEFAULT_KEY, "default" end
        local okT, isEnum = pcall(function()
            return typeof(raw) == "EnumItem" and raw.EnumType == Enum.KeyCode
        end)
        if okT and isEnum then return raw, "enum" end
        if type(raw) == "string" then
            local name = raw:gsub("%s+", "")
            local ok1, kc = pcall(function() return Enum.KeyCode[name] end)
            if ok1 and kc then return kc, "string" end
            local cap = name:sub(1,1):upper() .. name:sub(2):lower()
            local ok2, kc2 = pcall(function() return Enum.KeyCode[cap] end)
            if ok2 and kc2 then return kc2, "string" end
        end
        warn("[ByfronUI] Invalid getgenv().uiKeybind, falling back to Comma.")
        return DEFAULT_KEY, "fallback"
    end
    local TOGGLE_KEY, keySource = resolveKeybind()

    local SUPABASE_URL = "https://wawgyvneofhaqeqeunht.supabase.co"
    local SUPABASE_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Indhd2d5dm5lb2ZoYXFlcWV1bmh0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk0OTYyNjEsImV4cCI6MjEwNTA3MjI2MX0.JtMFa1oVMR5qTewrrmLc5OlH2DIv9tiyzb1yaGUOtUc"
    local prefix = BC.cmdPrefix or "."
    local MAX_DASH_BOTS = 5

    local CMD_LIST = {
        "align","announce","antiafk","antifling","bring","credits",
        "dance","dropkick","elevator","emote1","emote2","emote3",
        "fix","fling","follow","freezelift","goto","guard","headsit",
        "help","hover","lift","nuke","orbit","orbit2","protect",
        "rejoin","say","spin","stalk","status","stop","summon","tower",
        "unantifling","undance","unfling","unfollow","unguard","unheadsit",
        "unhover","unlift","unnuke","unorbit","unspin","unstalk",
        "untower","unwhitelist","whitelist","ws","dashboard",
    }

    local VALID_COMMANDS = {
        stop=true, status=true, untower=true,
        align=true, s=true, bring=true, summon=true, sum=true,
        dance=true, emote1=true, emote2=true, emote3=true,
        spin=true, unspin=true, ws=true, undance=true,
        say=true, fix=true, unorbit=true,
        goto=true, tower=true, unfollow=true,
        orbit=true, orbit2=true,
        unstalk=true, stalk=true, follow=true,
        fling=true, f=true, unfling=true,
        dropkick=true, d=true,
        hover=true, h=true, unhover=true,
        credits=true,
        antifling=true, unantifling=true,
        nuke=true, n=true, unnuke=true,
        announce=true,
        headsit=true, unheadsit=true,
        lift=true, elevator=true, freezelift=true, unlift=true,
        antiafk=true, rejoin=true,
        guard=true, g=true, protect=true, unguard=true,
        whitelist=true, w=true, unwhitelist=true,
        help=true, dashboard=true,
    }

    local TARGET_CMDS = {
        align=true, s=true, bring=true, summon=true, sum=true,
        dropkick=true, d=true,
        fling=true, f=true,
        follow=true, goto=true,
        guard=true, g=true, protect=true,
        headsit=true,
        hover=true, h=true,
        lift=true, elevator=true,
        orbit=true, orbit2=true,
        stalk=true,
        tower=true,
        whitelist=true, w=true, unwhitelist=true,
    }

    local SPECIAL_TARGETS = { "me", "owner", "random" }

    local DASH_CATEGORIES = {
        { name = "MOVEMENT",     cmds = { "align","bring","summon","goto","tower","untower","follow","unfollow","stalk","unstalk","orbit","orbit2","unorbit" } },
        { name = "COMBAT",       cmds = { "fling","unfling","dropkick","nuke","unnuke","antifling","unantifling" } },
        { name = "GUARD",        cmds = { "guard","protect","unguard" } },
        { name = "HOVER & LIFT", cmds = { "hover","unhover","lift","elevator","freezelift","unlift","headsit","unheadsit" } },
        { name = "EMOTES",       cmds = { "emote1","emote2","emote3","dance","undance","spin","unspin" } },
        { name = "UTILITY",      cmds = { "status","stop","fix","ws","rejoin","antiafk","announce","say","credits","whitelist","unwhitelist" } },
    }

    local C = {
        Background    = Color3.fromRGB(8, 16, 10),
        BackgroundLo  = Color3.fromRGB(5, 11, 7),
        Surface       = Color3.fromRGB(22, 38, 26),
        SurfaceAlt    = Color3.fromRGB(16, 28, 20),
        SurfaceDeep   = Color3.fromRGB(12, 22, 15),
        RowBase       = Color3.fromRGB(18, 30, 22),
        RowHover      = Color3.fromRGB(30, 52, 36),
        RowBest       = Color3.fromRGB(26, 46, 32),
        RowSelected   = Color3.fromRGB(40, 76, 50),
        Accent        = Color3.fromRGB(80, 255, 130),
        AccentDim     = Color3.fromRGB(50, 160, 85),
        SubmitBase    = Color3.fromRGB(70, 220, 120),
        SubmitHover   = Color3.fromRGB(110, 255, 160),
        SubmitClick   = Color3.fromRGB(200, 255, 220),
        SubmitText    = Color3.fromRGB(8, 18, 12),
        TextPrimary   = Color3.fromRGB(220, 255, 230),
        TextSecondary = Color3.fromRGB(140, 200, 160),
        TextMuted     = Color3.fromRGB(100, 140, 110),
        Success       = Color3.fromRGB(80, 255, 120),
        Error         = Color3.fromRGB(255, 90, 90),
        ErrorDim      = Color3.fromRGB(140, 50, 50),
        NeonWhite     = Color3.fromRGB(180, 255, 200),
        Divider       = Color3.fromRGB(36, 62, 44),
        CardEdge      = Color3.fromRGB(58, 110, 78),
    }

    local EASE = {
        enter  = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        exit   = TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
        bounce = TweenInfo.new(0.32, Enum.EasingStyle.Back,  Enum.EasingDirection.Out),
        quick  = TweenInfo.new(0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        toast  = TweenInfo.new(0.28, Enum.EasingStyle.Back,  Enum.EasingDirection.Out),
    }

    local function new(class, props)
        local i = Instance.new(class)
        for k, v in pairs(props or {}) do i[k] = v end
        return i
    end
    local function corner(p, r)        return new("UICorner", {CornerRadius = UDim.new(0, r or 8), Parent = p}) end
    local function stroke(p, c, t, tr) return new("UIStroke", {Color = c, Thickness = t or 1, Transparency = tr or 0, Parent = p}) end
    local function grad(p, seq, rot)   return new("UIGradient", {Color = seq, Rotation = rot or 0, Parent = p}) end

    local function isInside(obj, pos)
        if not obj or not obj.Visible then return false end
        local ap, as = obj.AbsolutePosition, obj.AbsoluteSize
        return pos.X >= ap.X and pos.X <= ap.X + as.X
           and pos.Y >= ap.Y and pos.Y <= ap.Y + as.Y
    end

    local function makeXIcon(parent, size, color)
        local wrapper = new("Frame", {
            Size = UDim2.fromOffset(size, size),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Parent = parent,
        })
        local bar1 = new("Frame", {
            Size = UDim2.new(0.75, 0, 0, 2),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Rotation = 45,
            BackgroundColor3 = color,
            BorderSizePixel = 0,
            Parent = wrapper,
        })
        new("UICorner", {CornerRadius = UDim.new(1, 0), Parent = bar1})
        local bar2 = bar1:Clone()
        bar2.Rotation = -45
        bar2.Parent = wrapper
        return wrapper, bar1, bar2
    end

    local open = false
    local currentBest = nil
    local renderGen = 0
    local lastSignature = nil
    local renderQueued = false

    local globalConns = {}
    local function trackConn(conn)
        if conn then globalConns[#globalConns + 1] = conn end
        return conn
    end
    local function disconnectAllGlobal()
        for _, c in ipairs(globalConns) do
            pcall(function() c:Disconnect() end)
        end
        globalConns = {}
    end

    local existing = PlayerGui:FindFirstChild("ByfronCommandUI")
    if existing then existing:Destroy() end

    local gui = new("ScreenGui", {
        Name = "ByfronCommandUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 200,
        Parent = PlayerGui,
    })

    local TG = IS_TOUCH and 62 or 56
    local toggle = new("TextButton", {
        Name = "ToggleButton",
        Size = UDim2.new(0, TG, 0, TG),
        Position = UDim2.new(0.5, -TG/2, 0.5, -TG/2),
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = C.Background,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Text = ">_",
        TextColor3 = C.Accent,
        Font = Enum.Font.Code,
        TextSize = IS_TOUCH and 24 or 22,
        AutoButtonColor = false,
        Active = true,
        Parent = gui,
    })
    corner(toggle, TG / 2)
    local toggleStroke = stroke(toggle, C.Accent, 2, 0.25)
    grad(toggle, ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.Background),
        ColorSequenceKeypoint.new(1, C.Surface),
    }), 90)

    TweenService:Create(toggleStroke,
        TweenInfo.new(2.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Transparency = 0.10, Thickness = 2.5 }):Play()

    local toggleTween = nil
    local function tweenToggle(props, info)
        if toggleTween then pcall(function() toggleTween:Cancel() end) end
        toggleTween = TweenService:Create(toggle, info or EASE.quick, props)
        toggleTween:Play()
    end
    local baseX, baseY = toggle.Position.X.Offset, toggle.Position.Y.Offset
    local toggleHovered, dragging = false, false

    local function applyIdleToggle(anim)
        if dragging then return end
        local grow = toggleHovered and 4 or 0
        tweenToggle({
            Size = UDim2.new(0, TG + grow, 0, TG + grow),
            Position = UDim2.new(toggle.Position.X.Scale, baseX - grow/2,
                                 toggle.Position.Y.Scale, baseY - grow/2),
        }, anim or EASE.quick)
    end

    local _vp0 = camera.ViewportSize
    local BAR_W = IS_TOUCH and math.min(640, _vp0.X - 24) or 640
    local BAR_H = IS_TOUCH and 56 or 48
    local BAR_Y = IS_TOUCH and -160 or -116
    local ROW_H = IS_TOUCH and 38 or 30
    local ROW_GAP = IS_TOUCH and 6 or 4
    local PANEL_PAD = IS_TOUCH and 8 or 6

    local OWNER_W = IS_TOUCH and 60 or 78
    local SEND_W  = IS_TOUCH and 62 or 70

    local bar = new("Frame", {
        Name = "CommandBar",
        Size = UDim2.new(0, BAR_W, 0, BAR_H),
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, BAR_Y),
        BackgroundColor3 = C.Background,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Visible = false,
        Parent = gui,
    })
    corner(bar, 12)
    local barStroke = stroke(bar, C.Accent, 2, 0.25)
    grad(bar, ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.Background),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 24, 14)),
    }), 90)

    new("TextLabel", {
        Size = UDim2.new(0, OWNER_W, 1, 0),
        BackgroundTransparency = 1,
        Text = "OWNER",
        TextColor3 = C.Accent,
        Font = Enum.Font.Code,
        TextSize = IS_TOUCH and 13 or 12,
        Parent = bar,
    })

    local input = new("TextBox", {
        Name = "Input",
        Size = UDim2.new(1, -(OWNER_W + SEND_W + 8), 1, -10),
        Position = UDim2.new(0, OWNER_W, 0, 5),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "type a command…  e.g.  fling bob all  ·  help  ·  dashboard",
        PlaceholderColor3 = C.TextMuted,
        TextColor3 = C.TextPrimary,
        Font = Enum.Font.Code,
        TextSize = IS_TOUCH and 17 or 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = bar,
    })

    local send = new("TextButton", {
        Name = "Send",
        Size = UDim2.new(0, SEND_W, 1, -10),
        Position = UDim2.new(1, -(SEND_W + 6), 0, 5),
        BackgroundColor3 = C.SubmitBase,
        BorderSizePixel = 0,
        Text = "SEND",
        TextColor3 = C.SubmitText,
        Font = Enum.Font.GothamBold,
        TextSize = IS_TOUCH and 14 or 13,
        AutoButtonColor = false,
        Parent = bar,
    })
    corner(send, 8)
    stroke(send, C.NeonWhite, 1, 0.4)
    grad(send, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 240, 140)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(45, 180, 95)),
    }))

    local rec = new("Frame", {
        Name = "Recommendation",
        Size = UDim2.new(0, BAR_W, 0, ROW_H),
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 1, BAR_Y - BAR_H - 8),
        BackgroundColor3 = C.Background,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
        Parent = gui,
    })
    corner(rec, 10)
    local recStroke = stroke(rec, C.AccentDim, 1.5, 0.35)

    local recTween = nil
    local function killRecTween()
        if recTween then pcall(function() recTween:Cancel() end) recTween = nil end
    end

    local rows = {}
    local function makeRow(index)
        local btn = new("TextButton", {
            Name = "Row" .. index,
            Size = UDim2.new(1, -PANEL_PAD*2, 0, ROW_H),
            Position = UDim2.new(0, PANEL_PAD, 0, 0),
            BackgroundColor3 = C.RowBase,
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Text = "",
            Font = Enum.Font.Code,
            TextSize = IS_TOUCH and 16 or 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            Visible = false,
            Parent = rec,
        })
        corner(btn, 6)

        local prefixLabel = new("TextLabel", {
            Size = UDim2.new(0, 36, 1, 0),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1,
            Text = "TAB",
            TextColor3 = C.TextMuted,
            Font = Enum.Font.Code,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = btn,
        })

        local label = new("TextLabel", {
            Size = UDim2.new(1, -48, 1, 0),
            Position = UDim2.new(0, 46, 0, 0),
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = C.TextPrimary,
            Font = Enum.Font.Code,
            TextSize = IS_TOUCH and 16 or 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = btn,
        })

        local hoverTween  = TweenService:Create(btn, EASE.quick, {BackgroundTransparency = 0.10, BackgroundColor3 = C.RowHover})
        local leaveTween  = TweenService:Create(btn, EASE.quick, {BackgroundTransparency = 0.35, BackgroundColor3 = C.RowBase})
        local leaveBestTw = TweenService:Create(btn, EASE.quick, {BackgroundTransparency = 0.15, BackgroundColor3 = C.RowBest})

        btn.MouseEnter:Connect(function()
            if not btn.Visible then return end
            leaveTween:Cancel(); leaveBestTw:Cancel()
            hoverTween:Play()
        end)
        btn.MouseLeave:Connect(function()
            hoverTween:Cancel()
            if btn:GetAttribute("IsBest") == true then leaveBestTw:Play() else leaveTween:Play() end
        end)
        btn.MouseButton1Click:Connect(function()
            local fill = btn:GetAttribute("Fill")
            if fill and open then
                input.Text = fill
                pcall(function() input.CursorPosition = #input.Text + 1 end)
                pcall(function() input:CaptureFocus() end)
            end
        end)

        return { button = btn, prefixLabel = prefixLabel, label = label }
    end
    for i = 1, 3 do rows[i] = makeRow(i) end

    local function setRecHeight(n)
        rec.Size = UDim2.new(0, BAR_W, 0, PANEL_PAD*2 + n*ROW_H + (n-1)*ROW_GAP)
    end

    local TOAST_W = IS_TOUCH and math.min(320, camera.ViewportSize.X - 24) or 360
    local TOAST_X = -TOAST_W / 2

    local toastHolder = new("Frame", {
        Name = "ToastHolder",
        Size = UDim2.new(0, TOAST_W, 0, 46),
        Position = UDim2.new(0.5, TOAST_X, 0, -60),
        BackgroundColor3 = C.Background,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Visible = false,
        Parent = gui,
    })
    corner(toastHolder, 12)
    local toastStroke = stroke(toastHolder, C.Accent, 2, 0.3)
    grad(toastHolder, ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 24, 16)),
        ColorSequenceKeypoint.new(1, C.Background),
    }), 90)

    local toastIcon = new("TextLabel", {
        Size = UDim2.new(0, 38, 1, 0),
        BackgroundTransparency = 1,
        Text = "✓",
        TextColor3 = C.Success,
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        Parent = toastHolder,
    })

    local toastLabel = new("TextLabel", {
        Size = UDim2.new(1, -48, 1, 0),
        Position = UDim2.new(0, 42, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = C.TextPrimary,
        Font = Enum.Font.Code,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = toastHolder,
    })

    local toastToken = 0
    local function showToast(text, isError)
        toastToken = toastToken + 1
        local my = toastToken
        toastLabel.Text = text
        toastIcon.Text = isError and "✗" or "✓"
        toastIcon.TextColor3 = isError and C.Error or C.Success
        toastStroke.Color = isError and C.Error or C.Accent
        toastHolder.Visible = true
        toastHolder.Position = UDim2.new(0.5, TOAST_X, 0, -60)
        toastHolder.BackgroundTransparency = 1
        toastLabel.TextTransparency = 1
        toastIcon.TextTransparency = 1
        TweenService:Create(toastHolder, EASE.toast, {Position = UDim2.new(0.5, TOAST_X, 0, 40)}):Play()
        TweenService:Create(toastHolder, EASE.toast, {BackgroundTransparency = 0.05}):Play()
        TweenService:Create(toastLabel, EASE.quick, {TextTransparency = 0}):Play()
        TweenService:Create(toastIcon, EASE.quick, {TextTransparency = 0}):Play()
        task.delay(isError and 3.5 or 2.2, function()
            if toastToken ~= my then return end
            TweenService:Create(toastHolder, EASE.exit, {Position = UDim2.new(0.5, TOAST_X, 0, -60)}):Play()
            TweenService:Create(toastHolder, EASE.exit, {BackgroundTransparency = 1}):Play()
            TweenService:Create(toastLabel, EASE.exit, {TextTransparency = 1}):Play()
            TweenService:Create(toastIcon, EASE.exit, {TextTransparency = 1}):Play()
            task.wait(0.25)
            if toastToken == my then toastHolder.Visible = false end
        end)
    end

    local function supaSend(body)
        local req = (syn and syn.request) or (http and http.request) or http_request or request
        if not req then return false, "no HTTP shim" end
        local ok, resp = pcall(req, {
            Url = SUPABASE_URL .. "/rest/v1/commands",
            Method = "POST",
            Headers = {
                ["apikey"]        = SUPABASE_KEY,
                ["Authorization"] = "Bearer " .. SUPABASE_KEY,
                ["Content-Type"]  = "application/json",
                ["Prefer"]        = "return=minimal",
            },
            Body = HttpService:JSONEncode({ cmd = body, token = COMMAND_TOKEN }),
        })
        if not ok then return false, tostring(resp) end
        return true
    end

    local function applyTargetDefault(body)
        local tokens = {}
        for w in body:gmatch("%S+") do tokens[#tokens+1] = w end
        if #tokens == 0 then return body end
        local cmd = tokens[1]:lower()
        if not TARGET_CMDS[cmd] then return body end
        local hasTarget = false
        if #tokens >= 2 then
            local second = tokens[2]:lower()
            local isSelector = (second == "all") or second:match("^bot%d+$")
            if not isSelector then hasTarget = true end
        end
        if hasTarget then return body end
        table.insert(tokens, 2, "owner")
        return table.concat(tokens, " ")
    end

    local function suggestCommands(partial)
        partial = partial:lower()
        local matches = {}
        for _, cmd in ipairs(CMD_LIST) do
            if cmd:sub(1, #partial) == partial and cmd ~= partial then
                matches[#matches+1] = cmd
            end
        end
        table.sort(matches, function(a, b)
            if #a ~= #b then return #a < #b end
            return a < b
        end)
        local out = {}
        for i = 1, math.min(3, #matches) do
            out[i] = { display = matches[i], fill = matches[i] .. " " }
        end
        return out
    end

    local function suggestTargets(partial, cmdToken)
        partial = partial:lower()
        local scored = {}
        for _, kw in ipairs(SPECIAL_TARGETS) do
            if kw:sub(1, #partial) == partial and kw ~= partial then
                scored[#scored+1] = { name = kw, score = 1000 - #kw }
            end
        end
        for _, p in ipairs(Players:GetPlayers()) do
            local nm, dm = p.Name, p.DisplayName
            if nm:lower():sub(1, #partial) == partial and nm:lower() ~= partial then
                scored[#scored+1] = { name = nm, score = 500 + #nm }
            end
            if dm:lower():sub(1, #partial) == partial and dm:lower() ~= partial then
                scored[#scored+1] = { name = dm, score = 200 + #dm }
            end
        end
        table.sort(scored, function(a, b) return a.score < b.score end)
        local out = {}
        for i = 1, math.min(3, #scored) do
            local s = scored[i]
            out[i] = { display = s.name, fill = cmdToken .. " " .. s.name .. " " }
        end
        return out
    end

    local function computeSuggestions()
        local txt = input.Text
        if txt == "" then return {} end
        local body = txt
        if body:sub(1, #prefix) == prefix then body = body:sub(#prefix + 1) end
        if body == "" then return {} end

        local endsWithSpace = body:sub(-1) == " "
        local tokens = {}
        for w in body:gmatch("%S+") do tokens[#tokens+1] = w end
        if #tokens == 0 then return {} end

        if #tokens == 1 and not endsWithSpace then
            return suggestCommands(tokens[1])
        end
        local cmdName = tokens[1]:lower()
        if TARGET_CMDS[cmdName] and #tokens == 2 and not endsWithSpace then
            return suggestTargets(tokens[2], tokens[1])
        end
        return {}
    end

    local function signatureOf(list)
        local parts = {}
        for i, s in ipairs(list) do parts[i] = s.display end
        return table.concat(parts, "\1")
    end

    local function renderSuggestions(list)
        local sig = signatureOf(list)
        if sig == lastSignature then return end
        lastSignature = sig

        renderGen = renderGen + 1
        local gen = renderGen
        currentBest = (#list > 0) and list[1] or nil

        for _, r in ipairs(rows) do
            r.button.Visible = false
            r.button:SetAttribute("Fill", nil)
            r.button:SetAttribute("IsBest", false)
        end

        if #list == 0 then
            killRecTween()
            recTween = TweenService:Create(rec, EASE.exit, {BackgroundTransparency = 1})
            recTween:Play()
            TweenService:Create(recStroke, EASE.exit, {Transparency = 1}):Play()
            return
        end

        local displayOrder = {}
        for i = #list, 1, -1 do displayOrder[#displayOrder+1] = list[i] end
        setRecHeight(#displayOrder)

        local y = PANEL_PAD
        for i, s in ipairs(displayOrder) do
            local r = rows[i]
            local isBest = (i == #displayOrder)

            r.button.Position = UDim2.new(0, PANEL_PAD, 0, y)
            y = y + ROW_H + ROW_GAP

            r.label.Text = s.display
            r.button:SetAttribute("Fill", s.fill)
            r.button:SetAttribute("IsBest", isBest)

            r.button.BackgroundColor3 = isBest and C.RowBest or C.RowBase
            r.button.BackgroundTransparency = isBest and 0.15 or 0.35
            r.label.TextColor3 = isBest and C.Accent or C.TextPrimary
            r.prefixLabel.TextTransparency = isBest and 0.2 or 0.6

            r.button.Visible = true
            r.label.TextTransparency = 1
            task.delay((i - 1) * 0.02, function()
                if gen ~= renderGen then return end
                if not r.label.Parent then return end
                TweenService:Create(r.label, EASE.quick, {TextTransparency = 0}):Play()
            end)
        end

        rec.Visible = true
        killRecTween()
        rec.BackgroundTransparency = math.min(rec.BackgroundTransparency, 0.6)
        recTween = TweenService:Create(rec, EASE.enter, {BackgroundTransparency = 0.08})
        recTween:Play()
        TweenService:Create(recStroke, EASE.enter, {Transparency = 0.35}):Play()
    end

    local function scheduleRender()
        if renderQueued then return end
        renderQueued = true
        task.defer(function()
            renderQueued = false
            renderSuggestions(computeSuggestions())
        end)
    end

    CAS:BindAction("ByfronTabComplete", function(_, state)
        if state ~= Enum.UserInputState.Begin then
            return Enum.ContextActionResult.Sink
        end
        if not open or not input:IsFocused() then
            return Enum.ContextActionResult.Pass
        end

        local ok, focused = pcall(function()
            local cb = TextChatService:FindFirstChild("ChatInputBarConfiguration")
            return cb and cb.IsFocused
        end)
        if ok and focused then return Enum.ContextActionResult.Pass end

        if currentBest then
            input.Text = currentBest.fill
            pcall(function() input.CursorPosition = #input.Text + 1 end)
        end

        return Enum.ContextActionResult.Sink
    end, false, Enum.KeyCode.Tab)

    input:GetPropertyChangedSignal("Text"):Connect(function()
        local txt = input.Text
        if txt:find("\t", 1, true) then
            local clean = txt:gsub("\t", "")
            if open and currentBest then
                input.Text = currentBest.fill
                pcall(function() input.CursorPosition = #input.Text + 1 end)
            else
                input.Text = clean
                pcall(function() input.CursorPosition = #clean + 1 end)
            end
            return
        end
        scheduleRender()
    end)
    input.Focused:Connect(scheduleRender)

    local function createWindow(opts)
        local name       = opts.name
        local title      = opts.title
        local defaultW   = opts.w  or 620
        local defaultH   = opts.h  or 460
        local minW       = opts.minW or 320
        local minH       = opts.minH or 220

        local vp = camera.ViewportSize
        local maxW = vp.X - (IS_TOUCH and 12 or 30)
        local maxH = vp.Y - (IS_TOUCH and 40 or 90)
        if minW > maxW then minW = maxW end
        if minH > maxH then minH = maxH end
        if defaultW > maxW then defaultW = maxW end
        if defaultH > maxH then defaultH = maxH end

        local startW = math.clamp(defaultW, minW, maxW)
        local startH = math.clamp(defaultH, minH, maxH)

        local panel = new("Frame", {
            Name = name,
            Size = UDim2.new(0, startW, 0, startH),
            Position = UDim2.new(0.5, -startW/2, 0.5, -startH/2),
            BackgroundColor3 = C.Background,
            BackgroundTransparency = 0.05,
            BorderSizePixel = 0,
            Visible = false,
            Active = true,
            ClipsDescendants = true,
            Parent = gui,
        })
        corner(panel, 14)
        local panelStroke = stroke(panel, C.Accent, 2, 0.2)
        grad(panel, ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.Background),
            ColorSequenceKeypoint.new(0.6, C.BackgroundLo),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 10, 6)),
        }), 90)

        local header = new("Frame", {
            Name = "Header",
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = C.Surface,
            BackgroundTransparency = 0.05,
            BorderSizePixel = 0,
            Parent = panel,
        })
        corner(header, 14)

        local titleBar = new("Frame", {
            Size = UDim2.new(0, 3, 0, 20),
            Position = UDim2.new(0, 14, 0.5, -10),
            BackgroundColor3 = C.Accent,
            BorderSizePixel = 0,
            Parent = header,
        })
        corner(titleBar, 2)

        new("TextLabel", {
            Size = UDim2.new(1, -100, 1, 0),
            Position = UDim2.new(0, 24, 0, 0),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = C.Accent,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = header,
        })

        local closeBtn = new("TextButton", {
            Name = "CloseBtn",
            Size = UDim2.new(0, 32, 0, 32),
            Position = UDim2.new(1, -42, 0.5, -16),
            BackgroundColor3 = C.ErrorDim,
            BackgroundTransparency = 0.3,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Parent = header,
        })
        corner(closeBtn, 8)
        local closeStroke = stroke(closeBtn, C.Error, 1.5, 0.5)
        makeXIcon(closeBtn, 15, C.TextPrimary)

        closeBtn.MouseEnter:Connect(function()
            TweenService:Create(closeBtn, EASE.quick, {BackgroundColor3 = C.Error, BackgroundTransparency = 0.1}):Play()
            TweenService:Create(closeStroke, EASE.quick, {Transparency = 0.2}):Play()
        end)
        closeBtn.MouseLeave:Connect(function()
            TweenService:Create(closeBtn, EASE.quick, {BackgroundColor3 = C.ErrorDim, BackgroundTransparency = 0.3}):Play()
            TweenService:Create(closeStroke, EASE.quick, {Transparency = 0.5}):Play()
        end)

        local body = new("Frame", {
            Name = "Body",
            Size = UDim2.new(1, -24, 1, -58),
            Position = UDim2.new(0, 12, 0, 54),
            BackgroundTransparency = 1,
            Parent = panel,
        })

        local resizeDot = new("Frame", {
            Name = "ResizeHandle",
            Size = UDim2.new(0, 20, 0, 20),
            Position = UDim2.new(1, -26, 1, -26),
            BackgroundColor3 = C.Accent,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            Active = true,
            Parent = panel,
        })
        corner(resizeDot, 5)
        stroke(resizeDot, C.NeonWhite, 1, 0.6)
        for i = 1, 2 do
            new("Frame", {
                Size = UDim2.new(0, 9 - i*2, 0, 1.5),
                Position = UDim2.new(1, -3 - i*4, 1, -5 - i*5),
                BackgroundColor3 = C.Background,
                BackgroundTransparency = 0.2,
                BorderSizePixel = 0,
                Parent = resizeDot,
            })
        end

        local headerDragConn = nil
        header.InputBegan:Connect(function(io)
            if io.UserInputType ~= Enum.UserInputType.MouseButton1
            and io.UserInputType ~= Enum.UserInputType.Touch then return end
            local startPos = io.Position
            local startPanelPos = panel.Position
            if headerDragConn then return end
            headerDragConn = UIS.InputChanged:Connect(function(m)
                if m.UserInputType ~= Enum.UserInputType.MouseMovement
                and m.UserInputType ~= Enum.UserInputType.Touch then return end
                local d = m.Position - startPos
                panel.Position = UDim2.new(
                    startPanelPos.X.Scale, startPanelPos.X.Offset + d.X,
                    startPanelPos.Y.Scale, startPanelPos.Y.Offset + d.Y
                )
            end)
        end)
        header.InputEnded:Connect(function(io)
            if io.UserInputType ~= Enum.UserInputType.MouseButton1
            and io.UserInputType ~= Enum.UserInputType.Touch then return end
            if headerDragConn then headerDragConn:Disconnect() headerDragConn = nil end
        end)

        local resizeConn = nil
        resizeDot.InputBegan:Connect(function(io)
            if io.UserInputType ~= Enum.UserInputType.MouseButton1
            and io.UserInputType ~= Enum.UserInputType.Touch then return end
            local startPos  = io.Position
            local startSize = panel.AbsoluteSize
            if resizeConn then return end
            resizeConn = UIS.InputChanged:Connect(function(m)
                if m.UserInputType ~= Enum.UserInputType.MouseMovement
                and m.UserInputType ~= Enum.UserInputType.Touch then return end
                local d = m.Position - startPos
                local vp2 = camera.ViewportSize
                local newW = math.clamp(startSize.X + d.X, minW, vp2.X - 20)
                local newH = math.clamp(startSize.Y + d.Y, minH, vp2.Y - 60)
                panel.Size = UDim2.new(0, newW, 0, newH)
            end)
        end)
        resizeDot.InputEnded:Connect(function(io)
            if io.UserInputType ~= Enum.UserInputType.MouseButton1
            and io.UserInputType ~= Enum.UserInputType.Touch then return end
            if resizeConn then resizeConn:Disconnect() resizeConn = nil end
        end)

        local openState = false
        local api = {}

        function api.show()
            if openState then return end
            openState = true
            local vp3 = camera.ViewportSize
            local W = math.min(panel.AbsoluteSize.X, vp3.X - 20)
            local H = math.min(panel.AbsoluteSize.Y, vp3.Y - 60)
            panel.Size = UDim2.new(0, W * 0.9, 0, H * 0.9)
            panel.BackgroundTransparency = 1
            panelStroke.Transparency = 1
            panel.Visible = true
            TweenService:Create(panel, EASE.bounce, {
                Size = UDim2.new(0, W, 0, H),
                BackgroundTransparency = 0.05,
            }):Play()
            TweenService:Create(panelStroke, EASE.enter, {Transparency = 0.2}):Play()
        end

        function api.hide()
            if not openState then return end
            openState = false
            local t = TweenService:Create(panel, EASE.exit, {
                Size = UDim2.new(0, panel.AbsoluteSize.X * 0.9, 0, panel.AbsoluteSize.Y * 0.9),
                BackgroundTransparency = 1,
            })
            t:Play()
            TweenService:Create(panelStroke, EASE.exit, {Transparency = 1}):Play()
            t.Completed:Connect(function()
                panel.Visible = false
                panel.BackgroundTransparency = 0.05
                panelStroke.Transparency = 0.2
            end)
        end

        function api.isOpen() return openState end
        function api.getPanel() return panel end
        function api.getBody()  return body  end

        closeBtn.MouseButton1Click:Connect(api.hide)
        return api
    end

    local help = createWindow({
        name = "HelpPanel", title = "BYFRON ALT CONTROL COMMANDS",
        w = 520, h = 460, minW = 320, minH = 220,
    })

    do
        local body = help.getBody()
        local bodyPanel = new("Frame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = C.SurfaceDeep,
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            Parent = body,
        })
        corner(bodyPanel, 10)
        stroke(bodyPanel, C.Divider, 1, 0.5)

        local scroll = new("ScrollingFrame", {
            Size = UDim2.new(1, -14, 1, -14),
            Position = UDim2.new(0, 7, 0, 7),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 5,
            ScrollBarImageColor3 = C.Accent,
            ScrollBarImageTransparency = 0.4,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Parent = bodyPanel,
        })
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 3),
            Parent = scroll,
        })
        new("UIPadding", {
            PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 10),
            Parent = scroll,
        })

        local lo = 0
        local function nextLO() lo = lo + 1 return lo end

        local function addCategory(text)
            new("Frame", { Size = UDim2.new(1, 0, 0, 6), BackgroundTransparency = 1, LayoutOrder = nextLO(), Parent = scroll })
            local bar = new("Frame", {
                Size = UDim2.new(0, 3, 0, 16), Position = UDim2.new(0, 0, 0, 3),
                BackgroundColor3 = C.Accent, BorderSizePixel = 0,
                LayoutOrder = nextLO(), Parent = scroll,
            })
            new("TextLabel", {
                Size = UDim2.new(1, -10, 0, 22), Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text = text, TextColor3 = C.Accent, Font = Enum.Font.GothamBold,
                TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = nextLO(), Parent = scroll,
            })
        end

        local function addItem(cmd, desc)
            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, IS_TOUCH and 28 or 22), BackgroundColor3 = C.RowBase,
                BackgroundTransparency = 0.55, BorderSizePixel = 0,
                LayoutOrder = nextLO(), Parent = scroll,
            })
            corner(row, 5)
            new("TextLabel", {
                Size = UDim2.new(0.55, -8, 1, 0), Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1, Text = cmd, TextColor3 = C.TextPrimary,
                Font = Enum.Font.Code, TextSize = IS_TOUCH and 13 or 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
            })
            new("TextLabel", {
                Size = UDim2.new(0.45, -8, 1, 0), Position = UDim2.new(0.55, 0, 0, 0),
                BackgroundTransparency = 1, Text = desc, TextColor3 = C.TextMuted,
                Font = Enum.Font.Gotham, TextSize = IS_TOUCH and 12 or 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
            })
        end

        addCategory("UI")
        addItem(".help", "Open this help panel")
        addItem(".dashboard", "Open the dashboard")

        addCategory("MOVEMENT & FORMATION")
        addItem(".align <target> [bot]", "Summon beside target")
        addItem(".bring <target> [bot]", "Alias of .align")
        addItem(".summon <target> [bot]", "Alias of .align")
        addItem(".goto <target> [bot]", "Teleport to target")
        addItem(".tower <target> [bot]", "Stack above target")
        addItem(".untower [bot]", "Stop towering")
        addItem(".follow <target> [bot]", "Walk toward target")
        addItem(".unfollow [bot]", "Stop following")
        addItem(".stalk <target> [bot]", "Track target position")
        addItem(".unstalk [bot]", "Stop stalking")
        addItem(".orbit <target> [radius] [speed] [bot]", "Circular orbit")
        addItem(".orbit2 <target> [radius] [speed] [bot]", "Chaotic orbit")
        addItem(".unorbit [bot]", "Stop orbiting")

        addCategory("COMBAT")
        addItem(".fling <target> [bot]", "Fling the target")
        addItem(".f <target> [bot]", "Alias of .fling")
        addItem(".unfling [bot]", "Stop flinging")
        addItem(".dropkick <target> [bot]", "Dropkick the target")
        addItem(".d <target> [bot]", "Alias of .dropkick")
        addItem(".nuke [bot]", "Fling all non-whitelisted")
        addItem(".n [bot]", "Alias of .nuke")
        addItem(".unnuke [bot]", "Stop nuke")
        addItem(".antifling [true/false] [bot]", "Toggle antifling")
        addItem(".unantifling [bot]", "Disable antifling")

        addCategory("GUARD & PROTECT")
        addItem(".guard <target> [bot]", "Circle and defend")
        addItem(".g <target> [bot]", "Alias of .guard")
        addItem(".protect <target> [bot]", "Alias of .guard")
        addItem(".unguard [bot]", "Stop guarding")

        addCategory("HOVER & LIFT")
        addItem(".hover <target> [bot]", "Hover beside target")
        addItem(".h <target> [bot]", "Alias of .hover")
        addItem(".unhover [bot]", "Stop hovering")
        addItem(".lift <target> [bot]", "Lift the target")
        addItem(".elevator <target> [bot]", "Alias of .lift")
        addItem(".freezelift [bot]", "Freeze at height")
        addItem(".unlift [bot]", "Stop lifting")
        addItem(".headsit <target> [bot]", "Sit on target's head")
        addItem(".unheadsit [bot]", "Stop headsit")

        addCategory("EMOTES & ANIMATION")
        addItem(".emote1 [bot]", "Loop emote 1")
        addItem(".emote2 [bot]", "Loop emote 2")
        addItem(".emote3 [bot]", "Loop emote 3")
        addItem(".dance [number]", "Default dance")
        addItem(".undance", "Stop dancing")
        addItem(".spin <speed> [bot]", "Spin at given speed")
        addItem(".unspin [bot]", "Stop spinning")

        addCategory("UTILITY")
        addItem(".status [bot]", "Show current action")
        addItem(".stop [bot]", "Stop all actions")
        addItem(".fix [bot]", "Reset character")
        addItem(".ws <speed> [bot]", "Set walk speed")
        addItem(".rejoin", "Rejoin the game")
        addItem(".antiafk", "Toggle anti-idle")
        addItem(".announce [true/false]", "Toggle announcements")
        addItem(".say <message>", "Send chat message")
        addItem(".credits", "Script credits")
        addItem(".whitelist <player>", "Add to whitelist")
        addItem(".w <player>", "Alias of .whitelist")
        addItem(".unwhitelist <player>", "Remove from whitelist")

        addCategory("SELECTORS & TARGETS")
        addItem("[bot]", "all · bot1 · bot2 · bot3 · bot4 · bot5")
        addItem("all", "Every bot")
        addItem("bot1 .. bot5", "Specific bot")
        addItem("<target>", "me · owner · random · username")
    end

    local dash = createWindow({
        name = "DashboardPanel",
        title = "BYFRON'S ALT CONTROL DASHBOARD V4",
        w = 820, h = 540, minW = 400, minH = 340,
    })

    do
        local body = dash.getBody()

        local selectedCmd   = nil
        local selectedTgt   = nil
        local selectedBots  = "all"

        local function makeColumn(parent, titleText, showRefresh)
            local col = new("Frame", {
                BackgroundColor3 = C.SurfaceDeep,
                BackgroundTransparency = 0.4,
                BorderSizePixel = 0,
                Parent = parent,
            })
            corner(col, 10)
            stroke(col, C.Divider, 1, 0.5)

            local header = new("Frame", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = C.Surface,
                BackgroundTransparency = 0.35,
                BorderSizePixel = 0,
                Parent = col,
            })
            corner(header, 10)
            new("Frame", {
                Size = UDim2.new(1, 0, 0, 12),
                Position = UDim2.new(0, 0, 1, -12),
                BackgroundColor3 = C.Surface,
                BackgroundTransparency = 0.35,
                BorderSizePixel = 0,
                Parent = header,
            })

            local accentBar = new("Frame", {
                Size = UDim2.new(0, 3, 0, 16),
                Position = UDim2.new(0, 10, 0, 9),
                BackgroundColor3 = C.Accent,
                BorderSizePixel = 0,
                Parent = header,
            })
            corner(accentBar, 2)

            local title = new("TextLabel", {
                Size = UDim2.new(1, -70, 1, 0),
                Position = UDim2.new(0, 22, 0, 0),
                BackgroundTransparency = 1,
                Text = titleText,
                TextColor3 = C.Accent,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = header,
            })

            local refreshBtn = nil
            if showRefresh then
                refreshBtn = new("TextButton", {
                    Size = UDim2.new(0, 68, 0, 26),
                    Position = UDim2.new(1, -74, 0, 4),
                    BackgroundColor3 = C.AccentDim,
                    BackgroundTransparency = 0.15,
                    BorderSizePixel = 0,
                    Text = "REFRESH",
                    TextColor3 = C.TextPrimary,
                    Font = Enum.Font.GothamBold,
                    TextSize = 10,
                    AutoButtonColor = false,
                    ZIndex = 5,
                    Parent = header,
                })
                corner(refreshBtn, 7)
                stroke(refreshBtn, C.Accent, 1.5, 0.3)

                refreshBtn.MouseEnter:Connect(function()
                    TweenService:Create(refreshBtn, EASE.quick, {
                        BackgroundColor3 = C.Accent,
                        BackgroundTransparency = 0.05,
                    }):Play()
                end)
                refreshBtn.MouseLeave:Connect(function()
                    TweenService:Create(refreshBtn, EASE.quick, {
                        BackgroundColor3 = C.AccentDim,
                        BackgroundTransparency = 0.15,
                    }):Play()
                end)
            end

            local scroll = new("ScrollingFrame", {
                Size = UDim2.new(1, -12, 1, -46),
                Position = UDim2.new(0, 6, 0, 40),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 5,
                ScrollBarImageColor3 = C.Accent,
                ScrollBarImageTransparency = 0.4,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                Parent = col,
            })
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 3),
                Parent = scroll,
            })
            new("UIPadding", {
                PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
                Parent = scroll,
            })

            return col, scroll, refreshBtn, title
        end

        local bottomH = IS_TOUCH and 130 or 112

        local topRow = new("Frame", {
            Size = UDim2.new(1, 0, 1, -(bottomH + 4)),
            BackgroundTransparency = 1,
            Parent = body,
        })

        local cmdCol, cmdScroll = makeColumn(topRow, "COMMANDS", false)
        local tgtCol, tgtScroll, tgtRefresh = makeColumn(topRow, "TARGETS", true)
        local botCol, botScroll, botRefresh, botTitle = makeColumn(topRow, "ONLINE BOTS", true)

        if IS_TOUCH then
            cmdCol.Size = UDim2.new(1, 0, 0.42, 0)
            cmdCol.Position = UDim2.new(0, 0, 0, 0)
            tgtCol.Size = UDim2.new(1, 0, 0.29, 0)
            tgtCol.Position = UDim2.new(0, 0, 0.42, 0)
            botCol.Size = UDim2.new(1, 0, 0.29, 0)
            botCol.Position = UDim2.new(0, 0, 0.71, 0)
        else
            cmdCol.Size = UDim2.new(0.42, -4, 1, 0)
            cmdCol.Position = UDim2.new(0, 0, 0, 0)
            tgtCol.Size = UDim2.new(0.30, -4, 1, 0)
            tgtCol.Position = UDim2.new(0.42, 0, 0, 0)
            botCol.Size = UDim2.new(0.28, -4, 1, 0)
            botCol.Position = UDim2.new(0.72, 0, 0, 0)
        end

        local cmdRowH = IS_TOUCH and 34 or 26

        local cmdRowButtons = {}
        local function buildCommandRow(cmd)
            local needsTarget = TARGET_CMDS[cmd] == true
            local row = new("TextButton", {
                Size = UDim2.new(1, 0, 0, cmdRowH),
                BackgroundColor3 = C.RowBase,
                BackgroundTransparency = 0.4,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                Parent = cmdScroll,
            })
            corner(row, 5)
            local lbl = new("TextLabel", {
                Size = UDim2.new(1, -12, 1, 0),
                Position = UDim2.new(0, 8, 0, 0),
                BackgroundTransparency = 1,
                Text = "." .. cmd,
                TextColor3 = C.TextPrimary,
                Font = Enum.Font.Code,
                TextSize = IS_TOUCH and 15 or 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            })
            if needsTarget then
                new("TextLabel", {
                    Size = UDim2.new(0, 70, 1, 0),
                    Position = UDim2.new(1, -78, 0, 0),
                    BackgroundTransparency = 1,
                    Text = "<target>",
                    TextColor3 = C.TextMuted,
                    Font = Enum.Font.Code,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Parent = row,
                })
            end
            cmdRowButtons[cmd] = { row = row, label = lbl }

            row.MouseEnter:Connect(function()
                if selectedCmd ~= cmd then
                    TweenService:Create(row, EASE.quick, {BackgroundColor3 = C.RowHover, BackgroundTransparency = 0.2}):Play()
                end
            end)
            row.MouseLeave:Connect(function()
                if selectedCmd ~= cmd then
                    TweenService:Create(row, EASE.quick, {BackgroundColor3 = C.RowBase, BackgroundTransparency = 0.4}):Play()
                end
            end)
            row.MouseButton1Click:Connect(function()
                selectedCmd = cmd
                for c, entry in pairs(cmdRowButtons) do
                    if c == cmd then
                        entry.row.BackgroundColor3 = C.RowSelected
                        entry.row.BackgroundTransparency = 0.05
                        entry.label.TextColor3 = C.Accent
                    else
                        entry.row.BackgroundColor3 = C.RowBase
                        entry.row.BackgroundTransparency = 0.4
                        entry.label.TextColor3 = C.TextPrimary
                    end
                end
                if dash._updatePreview then dash._updatePreview() end
            end)
        end

        for _, cat in ipairs(DASH_CATEGORIES) do
            new("Frame", { Size = UDim2.new(1, 0, 0, 4), BackgroundTransparency = 1, Parent = cmdScroll })
            local catRow = new("Frame", {
                Size = UDim2.new(1, 0, 0, 18),
                BackgroundTransparency = 1,
                Parent = cmdScroll,
            })
            new("TextLabel", {
                Size = UDim2.new(1, -8, 1, 0),
                Position = UDim2.new(0, 8, 0, 0),
                BackgroundTransparency = 1,
                Text = cat.name,
                TextColor3 = C.AccentDim,
                Font = Enum.Font.GothamBold,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = catRow,
            })
            for _, c in ipairs(cat.cmds) do buildCommandRow(c) end
        end

        local tgtRowButtons = {}
        local function addTarget(name, displayName, isSpecial)
            local row = new("TextButton", {
                Size = UDim2.new(1, 0, 0, cmdRowH),
                BackgroundColor3 = C.RowBase,
                BackgroundTransparency = 0.4,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                Parent = tgtScroll,
            })
            corner(row, 5)
            local lbl = new("TextLabel", {
                Size = UDim2.new(1, -12, 1, 0),
                Position = UDim2.new(0, 8, 0, 0),
                BackgroundTransparency = 1,
                Text = displayName,
                TextColor3 = isSpecial and C.Accent or C.TextPrimary,
                Font = Enum.Font.Code,
                TextSize = IS_TOUCH and 15 or 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            })
            tgtRowButtons[name] = { row = row, label = lbl }

            row.MouseEnter:Connect(function()
                if selectedTgt ~= name then
                    TweenService:Create(row, EASE.quick, {BackgroundColor3 = C.RowHover, BackgroundTransparency = 0.2}):Play()
                end
            end)
            row.MouseLeave:Connect(function()
                if selectedTgt ~= name then
                    TweenService:Create(row, EASE.quick, {BackgroundColor3 = C.RowBase, BackgroundTransparency = 0.4}):Play()
                end
            end)
            row.MouseButton1Click:Connect(function()
                selectedTgt = name
                for n, entry in pairs(tgtRowButtons) do
                    if n == name then
                        entry.row.BackgroundColor3 = C.RowSelected
                        entry.row.BackgroundTransparency = 0.05
                        entry.label.TextColor3 = C.Accent
                    else
                        entry.row.BackgroundColor3 = C.RowBase
                        entry.row.BackgroundTransparency = 0.4
                        entry.label.TextColor3 = C.TextPrimary
                    end
                end
                if dash._updatePreview then dash._updatePreview() end
            end)
        end

        local function refreshTargets()
            for _, entry in pairs(tgtRowButtons) do
                if entry.row then entry.row:Destroy() end
            end
            tgtRowButtons = {}

            for _, kw in ipairs(SPECIAL_TARGETS) do addTarget(kw, kw, true) end

            local count = 0
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= player and not (botList and table.find(botList, p.Name)) then
                    local shown = p.Name
                    if p.DisplayName ~= p.Name then
                        shown = p.DisplayName .. "  (" .. p.Name .. ")"
                    end
                    addTarget(p.Name, shown, false)
                    count = count + 1
                end
            end

            if count == 0 then
                local emptyLbl = new("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundTransparency = 1,
                    Text = "no players found",
                    TextColor3 = C.TextMuted,
                    Font = Enum.Font.Code,
                    TextSize = 11,
                    Parent = tgtScroll,
                })
                tgtRowButtons["__empty"] = { row = emptyLbl }
            end

            if selectedTgt and not tgtRowButtons[selectedTgt] then
                selectedTgt = nil
                if dash._updatePreview then dash._updatePreview() end
            end
        end

        local function refreshOnlineBots()
            for _, c in ipairs(botScroll:GetChildren()) do
                if c:IsA("Frame") or c:IsA("TextLabel") or c:IsA("ImageLabel") then
                    c:Destroy()
                end
            end

            local onlineCount = 0
            local total = math.min(#botList, MAX_DASH_BOTS)
            for i = 1, total do
                local botName = botList[i]
                local p = Players:FindFirstChild(botName)
                local isOnline = p ~= nil
                if isOnline then onlineCount = onlineCount + 1 end

                local row = new("Frame", {
                    Size = UDim2.new(1, 0, 0, cmdRowH + 8),
                    BackgroundColor3 = isOnline and C.RowBase or C.SurfaceDeep,
                    BackgroundTransparency = isOnline and 0.35 or 0.65,
                    BorderSizePixel = 0,
                    Parent = botScroll,
                })
                corner(row, 6)
                if isOnline then
                    stroke(row, C.CardEdge, 1, 0.6)
                end

                local avatar = new("ImageLabel", {
                    Size = UDim2.new(0, 26, 0, 26),
                    Position = UDim2.new(0, 4, 0, 4),
                    BackgroundColor3 = isOnline and C.Surface or C.SurfaceAlt,
                    BackgroundTransparency = 0.2,
                    BorderSizePixel = 0,
                    Image = isOnline
                        and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(p.UserId) .. "&w=60&h=60")
                        or "",
                    Parent = row,
                })
                corner(avatar, 13)
                if isOnline then
                    stroke(avatar, C.Accent, 1, 0.5)
                end

                new("TextLabel", {
                    Size = UDim2.new(1, -44, 0, 14),
                    Position = UDim2.new(0, 36, 0, 3),
                    BackgroundTransparency = 1,
                    Text = "BOT " .. i,
                    TextColor3 = isOnline and C.Accent or C.TextMuted,
                    Font = Enum.Font.Code,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = row,
                })
                new("TextLabel", {
                    Size = UDim2.new(1, -44, 0, 14),
                    Position = UDim2.new(0, 36, 0, 17),
                    BackgroundTransparency = 1,
                    Text = isOnline and botName or "offline",
                    TextColor3 = isOnline and C.TextPrimary or C.TextMuted,
                    Font = Enum.Font.Code,
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = row,
                })
            end

            if total == 0 then
                new("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 30),
                    BackgroundTransparency = 1,
                    Text = "no bots configured",
                    TextColor3 = C.TextMuted,
                    Font = Enum.Font.Code,
                    TextSize = 11,
                    Parent = botScroll,
                })
            end

            botTitle.Text = ("ONLINE BOTS   %d / %d"):format(onlineCount, total)
        end

        tgtRefresh.MouseButton1Click:Connect(function()
            refreshTargets()
            showToast("Player list refreshed", false)
        end)

        botRefresh.MouseButton1Click:Connect(function()
            refreshOnlineBots()
            showToast("Bot list refreshed", false)
        end)

        local bottom = new("Frame", {
            Size = UDim2.new(1, 0, 0, bottomH),
            Position = UDim2.new(0, 0, 1, -bottomH),
            BackgroundColor3 = C.SurfaceDeep,
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            Parent = body,
        })
        corner(bottom, 10)
        stroke(bottom, C.Divider, 1, 0.5)

        local botRow = new("Frame", {
            Size = UDim2.new(1, -20, 0, 30),
            Position = UDim2.new(0, 10, 0, 8),
            BackgroundTransparency = 1,
            Parent = bottom,
        })

        new("TextLabel", {
            Size = UDim2.new(0, 60, 1, 0),
            BackgroundTransparency = 1,
            Text = "TARGET BOT",
            TextColor3 = C.TextSecondary,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = botRow,
        })

        local botButtons = {}
        local botOptions = { "all" }
        local nBots = math.min(#botList, MAX_DASH_BOTS)
        if nBots == 0 then nBots = math.min(GENV.totalBots or 3, MAX_DASH_BOTS) end
        for i = 1, nBots do botOptions[#botOptions+1] = "bot" .. i end

        local function styleBotBtn(btn, isSelected)
            btn.BackgroundColor3 = isSelected and C.SubmitBase or C.RowBase
            btn.BackgroundTransparency = isSelected and 0.1 or 0.4
            btn.TextColor3 = isSelected and C.SubmitText or C.TextSecondary
        end

        local btnW = IS_TOUCH and 62 or 56
        local btnGap = 6
        local startX = IS_TOUCH and 72 or 74
        for i, opt in ipairs(botOptions) do
            local btn = new("TextButton", {
                Size = UDim2.new(0, btnW, 1, 0),
                Position = UDim2.new(0, startX + (i - 1) * (btnW + btnGap), 0, 0),
                BackgroundColor3 = C.RowBase,
                BackgroundTransparency = 0.4,
                BorderSizePixel = 0,
                Text = string.upper(opt),
                TextColor3 = C.TextSecondary,
                Font = Enum.Font.Code,
                TextSize = IS_TOUCH and 12 or 11,
                AutoButtonColor = false,
                Parent = botRow,
            })
            corner(btn, 6)
            botButtons[i] = btn
            styleBotBtn(btn, opt == "all")
            btn.MouseButton1Click:Connect(function()
                selectedBots = opt
                for j, b in ipairs(botButtons) do
                    styleBotBtn(b, botOptions[j] == opt)
                end
                if dash._updatePreview then dash._updatePreview() end
            end)
        end

        local previewRow = new("Frame", {
            Size = UDim2.new(1, -20, 0, 34),
            Position = UDim2.new(0, 10, 0, 46),
            BackgroundTransparency = 1,
            Parent = bottom,
        })

        local preview = new("TextLabel", {
            Size = UDim2.new(1, -170, 1, 0),
            BackgroundColor3 = C.Background,
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            Text = "Select a command to begin…",
            TextColor3 = C.TextMuted,
            Font = Enum.Font.Code,
            TextSize = IS_TOUCH and 14 or 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = previewRow,
        })
        corner(preview, 7)
        stroke(preview, C.Divider, 1, 0.6)
        new("UIPadding", { PaddingLeft = UDim.new(0, 12), Parent = preview })

        local executeBtn = new("TextButton", {
            Size = UDim2.new(0, 160, 1, 0),
            Position = UDim2.new(1, -160, 0, 0),
            BackgroundColor3 = C.SubmitBase,
            BorderSizePixel = 0,
            Text = "EXECUTE",
            TextColor3 = C.SubmitText,
            Font = Enum.Font.GothamBold,
            TextSize = IS_TOUCH and 14 or 13,
            AutoButtonColor = false,
            Parent = previewRow,
        })
        corner(executeBtn, 7)
        stroke(executeBtn, C.NeonWhite, 1, 0.4)

        function dash._updatePreview()
            if not selectedCmd then
                preview.Text = "Select a command to begin…"
                preview.TextColor3 = C.TextMuted
                return
            end
            local needsTarget = TARGET_CMDS[selectedCmd] == true
            if needsTarget and not selectedTgt then
                preview.Text = "." .. selectedCmd .. "  →  pick a target"
                preview.TextColor3 = C.TextSecondary
                return
            end
            local parts = { prefix .. selectedCmd }
            if needsTarget then parts[#parts+1] = selectedTgt end
            parts[#parts+1] = selectedBots
            preview.Text = table.concat(parts, " ")
            preview.TextColor3 = C.TextPrimary
        end

        executeBtn.MouseButton1Click:Connect(function()
            if not selectedCmd then
                showToast("Pick a command first", true)
                return
            end
            local needsTarget = TARGET_CMDS[selectedCmd] == true
            if needsTarget and not selectedTgt then
                showToast("Pick a target first", true)
                return
            end
            local parts = { selectedCmd }
            if needsTarget then parts[#parts+1] = selectedTgt end
            parts[#parts+1] = selectedBots
            local bodyCmd = table.concat(parts, " ")

            local ok, err = supaSend(bodyCmd)
            if ok then
                showToast("Executed: " .. prefix .. bodyCmd, false)
            else
                showToast("Error — " .. tostring(err), true)
            end
        end)

        executeBtn.MouseEnter:Connect(function()
            TweenService:Create(executeBtn, EASE.quick, {BackgroundColor3 = C.SubmitHover}):Play()
        end)
        executeBtn.MouseLeave:Connect(function()
            TweenService:Create(executeBtn, EASE.quick, {BackgroundColor3 = C.SubmitBase}):Play()
        end)

        local populated = false
        local origShow = dash.show
        function dash.show()
            origShow()
            if not populated then
                populated = true
                refreshTargets()
                refreshOnlineBots()
            end
        end
    end

    local function openBar()
        if open then return end
        open = true
        input.Text = ""
        lastSignature = nil
        renderSuggestions({})

        bar.Visible = true
        bar.Size = UDim2.new(0, BAR_W * 0.94, 0, BAR_H * 0.94)
        bar.Position = UDim2.new(0.5, 0, 1, BAR_Y + 18)
        bar.BackgroundTransparency = 1
        barStroke.Transparency = 1
        TweenService:Create(bar, EASE.enter, {
            Size = UDim2.new(0, BAR_W, 0, BAR_H),
            Position = UDim2.new(0.5, 0, 1, BAR_Y),
            BackgroundTransparency = 0.05,
        }):Play()
        TweenService:Create(barStroke, EASE.enter, {Transparency = 0.25}):Play()

        tweenToggle({
            Size = UDim2.new(0, TG+6, 0, TG+6),
            Position = UDim2.new(toggle.Position.X.Scale, baseX - 3,
                                 toggle.Position.Y.Scale, baseY - 3),
        }, EASE.bounce)
        task.delay(0.18, function()
            if dragging then return end
            applyIdleToggle(EASE.quick)
        end)

        task.wait(0.08)
        pcall(function() input:CaptureFocus() end)
    end

    local function closeBar()
        if not open then return end
        open = false
        pcall(function() input:ReleaseFocus() end)

        for _, r in ipairs(rows) do
            r.button.Visible = false
            r.button:SetAttribute("Fill", nil)
        end
        killRecTween()
        rec.Visible = false
        rec.BackgroundTransparency = 1
        recStroke.Transparency = 1
        lastSignature = nil

        local t = TweenService:Create(bar, EASE.exit, {
            Size = UDim2.new(0, BAR_W * 0.94, 0, BAR_H * 0.94),
            Position = UDim2.new(0.5, 0, 1, BAR_Y + 18),
            BackgroundTransparency = 1,
        })
        t:Play()
        TweenService:Create(barStroke, EASE.exit, {Transparency = 1}):Play()
        t.Completed:Connect(function()
            if open then return end
            bar.Visible = false
            bar.Size = UDim2.new(0, BAR_W, 0, BAR_H)
            bar.Position = UDim2.new(0.5, 0, 1, BAR_Y)
            bar.BackgroundTransparency = 0.05
            barStroke.Transparency = 0.25
        end)
    end

    local busy = false
    local function submit()
        if busy then return end
        local txt = input.Text
        if txt == "" then return end
        busy = true

        local body = txt
        if body:sub(1, #prefix) == prefix then body = body:sub(#prefix + 1) end
        body = body:gsub("^%s+", ""):gsub("%s+$", "")
        if body == "" then busy = false return end

        local firstWord = (body:match("^(%S+)") or ""):lower()

        if firstWord == "help" then
            input.Text = ""
            renderSuggestions({})
            help.show()
            closeBar()
            busy = false
            return
        end

        if firstWord == "dashboard" then
            input.Text = ""
            renderSuggestions({})
            dash.show()
            closeBar()
            busy = false
            return
        end

        if not VALID_COMMANDS[firstWord] then
            showToast("Error — incorrect command syntax", true)
            input.Text = ""
            busy = false
            return
        end

        body = applyTargetDefault(body)
        local ok, err = supaSend(body)
        if ok then
            showToast("Executed: " .. prefix .. body, false)
            input.Text = ""
            closeBar()
        else
            showToast("Error — " .. tostring(err), true)
        end
        busy = false
    end

    input.FocusLost:Connect(function(enter) if enter then submit() end end)
    send.MouseButton1Click:Connect(submit)

    send.MouseEnter:Connect(function()
        TweenService:Create(send, EASE.quick, {BackgroundColor3 = C.SubmitHover}):Play()
    end)
    send.MouseLeave:Connect(function()
        TweenService:Create(send, EASE.quick, {BackgroundColor3 = C.SubmitBase}):Play()
    end)
    send.MouseButton1Down:Connect(function()
        TweenService:Create(send, EASE.quick, {BackgroundColor3 = C.SubmitClick}):Play()
    end)

    local dragStart, startPos, dragMoved = nil, nil, false
    local toggleDragConn = nil

    toggle.InputBegan:Connect(function(io)
        if io.UserInputType ~= Enum.UserInputType.MouseButton1
        and io.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging = true
        dragMoved = false
        dragStart = io.Position
        startPos = toggle.Position
        if toggleTween then pcall(function() toggleTween:Cancel() end) toggleTween = nil end

        if toggleDragConn then return end
        toggleDragConn = UIS.InputChanged:Connect(function(m)
            if not dragging then return end
            if m.UserInputType ~= Enum.UserInputType.MouseMovement
            and m.UserInputType ~= Enum.UserInputType.Touch then return end
            local d = m.Position - dragStart
            if not dragMoved and d.Magnitude > 12 then dragMoved = true end
            if dragMoved then
                toggle.Position = UDim2.new(
                    startPos.X.Scale, startPos.X.Offset + d.X,
                    startPos.Y.Scale, startPos.Y.Offset + d.Y
                )
            end
        end)
    end)

    toggle.InputEnded:Connect(function(io)
        if io.UserInputType ~= Enum.UserInputType.MouseButton1
        and io.UserInputType ~= Enum.UserInputType.Touch then return end
        if not dragging then return end
        dragging = false
        if toggleDragConn then toggleDragConn:Disconnect() toggleDragConn = nil end
        baseX, baseY = toggle.Position.X.Offset, toggle.Position.Y.Offset

        if dragMoved then
            dragMoved = false
            applyIdleToggle(EASE.quick)
            return
        end

        if open then closeBar() else openBar() end
    end)

    toggle.MouseEnter:Connect(function()
        toggleHovered = true
        applyIdleToggle(EASE.quick)
        TweenService:Create(toggleStroke, EASE.quick, {Transparency = 0.0, Thickness = 2.5}):Play()
    end)
    toggle.MouseLeave:Connect(function()
        toggleHovered = false
        applyIdleToggle(EASE.quick)
        TweenService:Create(toggleStroke, EASE.quick, {Transparency = 0.25, Thickness = 2}):Play()
    end)

    local function robloxChatFocused()
        local ok, focused = pcall(function()
            local cb = TextChatService:FindFirstChild("ChatInputBarConfiguration")
            return cb and cb.IsFocused
        end)
        return ok and focused
    end

    CAS:BindAction("ByfronToggleBar", function(_, state)
        if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
        if not BC.active then return Enum.ContextActionResult.Pass end
        if robloxChatFocused() then return Enum.ContextActionResult.Pass end
        if open then closeBar() else openBar() end
        return Enum.ContextActionResult.Sink
    end, false, TOGGLE_KEY)

    trackConn(UIS.InputBegan:Connect(function(io, gpe)
        if gpe then return end
        if not open then return end
        if io.UserInputType ~= Enum.UserInputType.MouseButton1
        and io.UserInputType ~= Enum.UserInputType.Touch then return end
        local pos = io.Position
        if isInside(bar, pos) then return end
        if rec.Visible and isInside(rec, pos) then return end
        if isInside(toggle, pos) then return end
        if isInside(help.getPanel(), pos) then return end
        if isInside(dash.getPanel(), pos) then return end
        closeBar()
    end))

    getgenv().__ByfronUI_cleanup = function()
        pcall(function() CAS:UnbindAction("ByfronTabComplete") end)
        pcall(function() CAS:UnbindAction("ByfronToggleBar") end)
        disconnectAllGlobal()
        if toggleDragConn then pcall(function() toggleDragConn:Disconnect() end) toggleDragConn = nil end
        pcall(function() gui:Destroy() end)
    end

    task.spawn(function()
        while gui.Parent do
            task.wait(1)
            local bc = getgenv().ByfronControl
            if not bc or not bc.active then
                getgenv().__ByfronUI_cleanup()
                getgenv().__ByfronUI_cleanup = nil
                return
            end
        end
    end)

    print(("[ByfronUI] Mounted on OWNER. Toggle key: %s (%s). Touch: %s."):format(
        TOGGLE_KEY.Name, keySource, tostring(IS_TOUCH)))
end