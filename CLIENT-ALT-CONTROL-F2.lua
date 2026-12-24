local MARCH_BUNDLE_IDS = { 253997251364766 }
local MARCH_CACHE_PATH = "7yd7_MarchCache.json"

if _G.ByfronAltControl then pcall(function() _G.ByfronAltControl.cleanup() end) _G.ByfronAltControl = nil end
if _G.__ByfronChatListener then pcall(function() _G.__ByfronChatListener:Disconnect() end) _G.__ByfronChatListener = nil end
if _G.__ByfronSupabasePoller then pcall(function() _G.__ByfronSupabasePoller = false end) end
if getgenv().ByfronControl then pcall(function() getgenv().ByfronControl.active = false end) getgenv().ByfronControl = nil end
_G.ByfronAltActive = true
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")

local GENV = (type(getgenv) == "function" and getgenv()) or _G
local function readCfgBool(name, default)
    if not GENV then return default end
    local v = GENV[name]
    if v == false then return false end
    if v == true then return true end
    return default
end

local UseDisplayNames = GENV.UseDisplayNames
local botList = GENV.botList
local masterUsername = GENV.masterUsername
local totalBots = GENV.totalBots
local cmdPrefix = GENV.cmdPrefix
local printHelp = GENV.printHelp
local targetFPS = GENV.targetFPS
local antiAFK = GENV.antiAFK

local startupMessage = readCfgBool("startupMessage", true)
local announceEnabled = readCfgBool("announce", true)

local player = Players.LocalPlayer
local displayName, userName = player.DisplayName, player.Name

local index
if UseDisplayNames then
    for i, b in ipairs(botList) do if displayName == b then index = i break end end
else
    for i, b in ipairs(botList) do if userName == b then index = i break end end
end
local isOwner = (userName == masterUsername)
local isUnknown = (not index and not isOwner)

local function showSplash()
    local gui = Instance.new("ScreenGui")
    gui.Name = "SplashGui" gui.ResetOnSpawn = false gui.Parent = player:WaitForChild("PlayerGui")
    local f = Instance.new("Frame", gui)
    f.Size = UDim2.new(0, 450, 0, 200) f.Position = UDim2.new(0.5, -225, 0.5, -100)
    f.BackgroundColor3 = Color3.fromRGB(20, 20, 25) f.BackgroundTransparency = 0.15 f.BorderSizePixel = 0
    local function lbl(txt, y, h, size, color, bold)
        local l = Instance.new("TextLabel", f)
        l.Size = UDim2.new(1, 0, 0, h) l.Position = UDim2.new(0, 0, 0, y)
        l.BackgroundTransparency = 1 l.Text = txt l.TextColor3 = color l.TextSize = size
        l.Font = bold and Enum.Font.SourceSansBold or Enum.Font.SourceSans
        l.TextScaled = true l.TextWrapped = true
        return l
    end
    lbl("Byfron Alt Control V4 Loaded!", 10, 40, 28, Color3.new(1,1,1), true)
    local statusText, statusColor
    if isUnknown then statusText = "Please change your configuration settings, player not found" statusColor = Color3.fromRGB(255,120,120)
    elseif isOwner then statusText = "Owner profile loaded" statusColor = Color3.new(0.8,0.8,0.8)
    else statusText = "Bot " .. tostring(index) .. " loaded" statusColor = Color3.new(0.8,0.8,0.8) end
    lbl(statusText, 55, 50, 16, statusColor, false)
    lbl("Created by Byfron Development!", 100, 30, 16, Color3.new(0.7,0.7,0.7), false)
    local bg = Instance.new("Frame", f)
    bg.Size = UDim2.new(0.8, 0, 0, 8) bg.Position = UDim2.new(0.1, 0, 0, 145)
    bg.BackgroundColor3 = Color3.fromRGB(50,50,50) bg.BorderSizePixel = 0
    local bf = Instance.new("Frame", bg)
    bf.Size = UDim2.new(0, 0, 1, 0)
    bf.BackgroundColor3 = isUnknown and Color3.fromRGB(255,120,120) or Color3.fromRGB(100, 200, 255) bf.BorderSizePixel = 0
    local d = isUnknown and 3 or 4
    for step = 1, 20 do bf.Size = UDim2.new(step/20, 0, 1, 0) task.wait(d/20) end
    TweenService:Create(f, TweenInfo.new(0.6, Enum.EasingStyle.Linear), {BackgroundTransparency = 1}):Play()
    for _, x in pairs(f:GetChildren()) do
        if x:IsA("TextLabel") then TweenService:Create(x, TweenInfo.new(0.6, Enum.EasingStyle.Linear), {TextTransparency = 1}):Play() end
    end
    task.wait(0.7) gui:Destroy()
end
pcall(showSplash)
if isUnknown then return end
if index and type(targetFPS) == "number" and targetFPS > 0 then
    pcall(function() if setfpscap then setfpscap(targetFPS) end end)
end

local indexcircle = (index and (360 / totalBots * index)) or 0

local function sendChat(msg)
    pcall(function()
        TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXGeneral"):SendAsync(tostring(msg))
    end)
end

if index and startupMessage then task.wait(1.5) sendChat("Byfron Alt Control V4 Loaded!") end

local alwaysSpeak = {status=true, say=true, credits=true}
local function respondWithCmd(text, cmd)
    if alwaysSpeak[cmd] then sendChat(text) elseif announceEnabled then sendChat(text) end
end

local function findPlayer(partial)
    if not partial or partial == "" or partial:lower() == "me" then return Players:FindFirstChild(masterUsername) end
    if partial:lower() == "random" then
        local c = {}
        for _, p in pairs(Players:GetPlayers()) do
            if p.Name ~= masterUsername and not table.find(botList, p.Name) then
                if UseDisplayNames then if not table.find(botList, p.DisplayName) then c[#c+1] = p end
                else c[#c+1] = p end
            end
        end
        if #c > 0 then return c[math.random(1, #c)] end return nil
    end
    local best, bs = nil, 0
    for _, p in pairs(Players:GetPlayers()) do
        local nm = p.Name:lower():find(partial:lower())
        local dm = p.DisplayName:lower():find(partial:lower())
        if nm or dm then
            local s = (nm and #p.Name or 0) + (dm and #p.DisplayName or 0)
            if s > bs then bs = s best = p end
        end
    end
    return best
end

local whitelist = {}
local whitelistSet = {}
local botListSet = {}
for _, b in ipairs(botList) do botListSet[b] = true end
local function rebuildWhitelistSet()
    whitelistSet = {}
    for _, n in ipairs(whitelist) do whitelistSet[n] = true end
end
local function isWhitelisted(plr)
    if not plr then return false end
    if plr.Name == masterUsername then return true end
    if UseDisplayNames then
        if botListSet[plr.DisplayName] then return true end
    else
        if botListSet[plr.Name] then return true end
    end
    return whitelistSet[plr.Name] == true
end

local function parseBotSelector(a)
    if #a == 0 then return nil, a end
    local l = a[#a]:lower()
    if l == "all" or l:match("^bot%d+$") then local s = l table.remove(a, #a) return s, a end
    return nil, a
end
local function parseSelectorFromArgs(a)
    for i, x in ipairs(a) do
        local l = x:lower()
        if l == "all" or l:match("^bot%d+$") then local s = x table.remove(a, i) return s, a end
    end
    return nil, a
end
local function shouldExecute(sel)
    if not sel or sel == "all" then return true end
    local n = tonumber(sel:match("^bot(%d+)$")) return n and n == index or false
end

local activeBotsCache = nil
local mySlotCache = nil
local function invalidateBotCaches()
    activeBotsCache = nil
    mySlotCache = nil
end
local function getActiveBots()
    if activeBotsCache then return activeBotsCache end
    local a = {}
    if UseDisplayNames then
        local byDisplay = {}
        for _, q in ipairs(Players:GetPlayers()) do byDisplay[q.DisplayName] = q end
        for _, b in ipairs(botList) do if byDisplay[b] then a[#a+1] = b end end
    else
        for _, b in ipairs(botList) do if Players:FindFirstChild(b) then a[#a+1] = b end end
    end
    activeBotsCache = a
    return a
end
local function getMyFormationSlot()
    if mySlotCache then return mySlotCache[1], mySlotCache[2] end
    local ab = getActiveBots()
    local ac = #ab
    local mn = UseDisplayNames and displayName or userName
    local pia
    for i, n in ipairs(ab) do if n == mn then pia = i break end end
    if not pia then pia = index end
    local slot = pia or index or 1
    mySlotCache = { slot, ac }
    return slot, ac
end

local SUMMON_ANIM_IDS = {86731834004240, 89010970802963, 81126252753377}
local HOVER_ANIM_ID = 92000357912509
local GUARD_ANIM_ID = 115992464552948
local EMOTE1_ID = 122147154162464
local EMOTE2_ID = 111378664166805
local EMOTE3_ID = 124682757478598
local DROPKICK_ANIM_ID = 127764273000599
local SQUAD_ATTENTION_ANIM_ID = 126390964127209
local GETDOWN_ANIM_ID = 110904780556875
local PRESENT_ARMS_ANIM_ID = 104670223060882

local MILITARY_RESPONSES = {
    "YES, SIR!", "UNDERSTOOD, SIR!", "ROGER, SIR!", "AFFIRMATIVE, SIR!",
    "COPY THAT, SIR!", "WILCO, SIR!", "AYE, SIR!", "RIGHT AWAY, SIR!",
    "AT ONCE, SIR!", "MOVING OUT, SIR!", "LOUD AND CLEAR, SIR!",
    "ON IT, SIR!", "CONFIRMED, SIR!", "AS ORDERED, SIR!",
}
local function randomMilitaryResponse() return MILITARY_RESPONSES[math.random(1, #MILITARY_RESPONSES)] end

local emoteCache = {}
local function resolveAnimationId(emoteId)
    if emoteCache[emoteId] ~= nil then return emoteCache[emoteId] end
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(emoteId)) end)
    if not ok or not objs or #objs == 0 then emoteCache[emoteId] = "rbxassetid://" .. tostring(emoteId) return emoteCache[emoteId] end
    local function find(obj)
        if obj:IsA("Animation") then return obj end
        for _, c in ipairs(obj:GetChildren()) do local f = find(c) if f then return f end end
    end
    for _, o in ipairs(objs) do
        local a = find(o)
        if a then local id = a.AnimationId pcall(function() o:Destroy() end) emoteCache[emoteId] = id return id end
        pcall(function() o:Destroy() end)
    end
    emoteCache[emoteId] = "rbxassetid://" .. tostring(emoteId)
    return emoteCache[emoteId]
end
local function startEmoteTrack(character, emoteId, looped, priority)
    if not character then return nil end
    local hum = character:FindFirstChildWhichIsA("Humanoid") if not hum then return nil end
    local animator = hum:FindFirstChild("Animator") if not animator then return nil end
    local ok, track = pcall(function()
        local a = Instance.new("Animation")
        a.AnimationId = resolveAnimationId(emoteId)
        local t = animator:LoadAnimation(a)
        t.Priority = priority or Enum.AnimationPriority.Action
        t.Looped = looped or false
        t:Play()
        return t
    end)
    if ok then return track end return nil
end
local function stopEmoteTrack(t)
    if not t then return end
    pcall(function() t:Stop(0) end)
    pcall(function() t:Destroy() end)
end
local function playOneShotEmote(c, id)
    if not c then return end
    local t = startEmoteTrack(c, id, false, Enum.AnimationPriority.Action)
    if t then task.spawn(function() task.wait(3) pcall(function() t:Destroy() end) end) end
end

local bools = {tower=false, follow=false, orbit=false, orbit2=false, spin=false, stalk=false, fling=false, hover=false, nuke=false, guard=false, dropkick=false, march=false}
local S = {
    currentAction = "Idle",
    flingTarget=nil, flingLoop=nil, flingCharConn=nil,
    hoverLoop=nil, headSitLoop=nil, headSitTarget=nil, headSitCharConn=nil,
    liftActive=false, liftTarget=nil, liftLoop=nil, liftCharConn=nil,
    liftSpeed=0.3, targetLiftSpeed=0.3, liftHeight=0, liftOffTimer=0,
    liftFrozen=false, liftFreeze=false, liftCurrentPos=nil, liftBodyGyro=nil,
    nukeActive=false, nukeTargets={}, nukeCurrentIndex=1,
    antiAfkCon=nil, antiAfkHeartbeat=nil, rejoinPending=false,
    guardTarget=nil, guardLoop=nil, guardFlingCooldown={}, guardGyro=nil,
    hoverTarget=nil, hoverEmoteTrack=nil, guardEmoteTrack=nil, hoverCharConn=nil, guardCharConn=nil,
    emoteTrack=nil, emoteMoveConn=nil, emoteCharConn=nil,
    antiflingEnabled=false, antiflingConn=nil,
    spinMover=nil,
    dropkickActive=false, dropkickTarget=nil, dropkickTrack=nil, dropkickLoop=nil, dropkickCharConn=nil,
    marchLoop=nil, marchCharConn=nil, marchOriginalAnims=nil, marchGyro=nil,
    threads = {},
}
_G.ByfronAltControl = S

local unhover, unguard, stopNuke, stopFling, stopCurrentEmote, stopDropkick, stopMarch, stopLift, unheadsit, restoreMarchAnimation, applyMarchAnimation, guard

local function spawnThread(key, fn, ...)
    if S.threads[key] then pcall(task.cancel, S.threads[key]) S.threads[key] = nil end
    local args = table.pack(...)
    S.threads[key] = task.spawn(function()
        pcall(fn, table.unpack(args, 1, args.n))
    end)
    return S.threads[key]
end
local function cancelThread(key)
    local t = S.threads[key]
    if t then pcall(task.cancel, t) S.threads[key] = nil end
end
local function cancelAllThreads()
    for k, t in pairs(S.threads) do pcall(task.cancel, t) S.threads[k] = nil end
end

local function freezeBot()
    if not player.Character then return end
    for _, v in pairs(player.Character:GetDescendants()) do if v:IsA("BasePart") and not v.Anchored then v.Anchored = true end end
end
local function unfreezeBot()
    if not player.Character then return end
    for _, v in pairs(player.Character:GetDescendants()) do if v:IsA("BasePart") and v.Anchored then v.Anchored = false end end
end

local function forceStopAllAnims()
    local c = player.Character
    if not c then return end
    local h = c:FindFirstChildWhichIsA("Humanoid")
    if not h then return end
    local tracks = h:GetPlayingAnimationTracks()
    for i = 1, #tracks do
        pcall(function() tracks[i]:Stop(0) end)
    end
    local animate = c:FindFirstChild("Animate")
    if animate then
        pcall(function() animate.Disabled = true end)
        task.wait()
        pcall(function() animate.Disabled = false end)
        task.wait()
    end
end

local function resetCharacterPhysics()
    local c = player.Character
    if not c then return end
    for _, v in ipairs(c:GetDescendants()) do
        if v:IsA("BodyGyro") or v:IsA("BodyVelocity") or v:IsA("BodyAngularVelocity")
            or v:IsA("BodyThrust") or v:IsA("BodyPosition") or v:IsA("BodyForce")
            or v:IsA("RocketPropulsion") or v:IsA("VectorForce") or v:IsA("Torque") then
            pcall(function() v:Destroy() end)
        end
    end
    for _, v in ipairs(c:GetDescendants()) do
        if v:IsA("BasePart") then
            pcall(function() v.AssemblyLinearVelocity = Vector3.zero end)
            pcall(function() v.AssemblyAngularVelocity = Vector3.zero end)
            pcall(function() v.Velocity = Vector3.zero end)
            pcall(function() v.RotVelocity = Vector3.zero end)
        end
    end
    local h = c:FindFirstChildWhichIsA("Humanoid")
    if h then
        local wasPlatformStand = h.PlatformStand
        pcall(function() h.PlatformStand = false end)
        pcall(function() h.AutoRotate = true end)
        pcall(function() if h.Sit then h.Sit = false end end)
        if wasPlatformStand then
            pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        end
    end
    local r = c:FindFirstChild("HumanoidRootPart")
    if r then
        local up = r.CFrame.UpVector
        if up.Y < 0.9 then
            local look = r.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
            pcall(function() r.CFrame = CFrame.lookAt(r.Position, r.Position + flat.Unit) end)
        end
    end
end

local function removeVelocity()
    local c = player.Character if not c then return end
    local r = c:FindFirstChild("HumanoidRootPart")
    if not r then return end
    r.AssemblyLinearVelocity = Vector3.zero
    r.AssemblyAngularVelocity = Vector3.zero
end

-- ============================================================
-- ANTI-FLING  (event-driven CanCollide strip + per-frame self-correct)
-- ============================================================
local afUserWants = false
local activeHolds = {}
local afPartCache = {}     -- [player] = { char = Character, parts = {BasePart...} }
local afEnabled = false
local afConn = nil

local function getAfParts(p)
    local entry = afPartCache[p]
    local ch = p.Character
    if not entry or entry.char ~= ch then
        local parts = {}
        if ch then
            for _, v in ipairs(ch:GetDescendants()) do
                if v:IsA("BasePart") then
                    parts[#parts+1] = v
                    if afEnabled then pcall(function() v.CanCollide = false end) end
                end
            end
        end
        afPartCache[p] = { char = ch, parts = parts }
        return parts
    end
    return entry.parts
end

local function onPartAdded(p, v)
    if not v:IsA("BasePart") then return end
    local entry = afPartCache[p]
    if not entry then return end
    entry.parts[#entry.parts+1] = v
    if afEnabled then pcall(function() v.CanCollide = false end) end
end

local function afStep()
    -- 1. Strip CanCollide from every non-local player's parts
    for p, entry in pairs(afPartCache) do
        if p.Parent and p ~= player then
            local parts = entry.parts
            for i = 1, #parts do
                local v = parts[i]
                if v.Parent and v.CanCollide then
                    pcall(function() v.CanCollide = false end)
                end
            end
        end
    end

    -- 2. Self-correction (only when no active bot action interferes)
    if bools.fling or bools.dropkick or S.liftActive or bools.orbit or bools.orbit2
        or bools.march or bools.guard or bools.hover or bools.tower or bools.spin
        or bools.stalk or bools.follow then return end
    if S.emoteTrack or S.hoverEmoteTrack or S.guardEmoteTrack or S.dropkickTrack then return end
    if S.marchOriginalAnims then return end

    local c = player.Character
    if not c then return end
    local r = c:FindFirstChild("HumanoidRootPart")
    if not r then return end
    local h = c:FindFirstChildWhichIsA("Humanoid")
    if h and h.Health <= 0 then return end

    local lv = r.AssemblyLinearVelocity
    if math.abs(lv.Y) > 150 then
        r.AssemblyLinearVelocity = Vector3.new(lv.X, 0, lv.Z)
    end
    if r.AssemblyAngularVelocity.Magnitude > 20 then
        r.AssemblyAngularVelocity = Vector3.zero
    end
    local up = r.CFrame.UpVector
    if up.Y < 0.5 then
        local lk = r.CFrame.LookVector
        local fl = Vector3.new(lk.X, 0, lk.Z)
        if fl.Magnitude < 0.01 then fl = Vector3.new(0, 0, -1) else fl = fl.Unit end
        r.CFrame = CFrame.lookAt(r.Position, r.Position + fl)
        r.AssemblyAngularVelocity = Vector3.zero
    end
end

local function restoreAllCanCollide()
    for _, entry in pairs(afPartCache) do
        for _, v in ipairs(entry.parts) do
            if v.Parent and not v.CanCollide then
                pcall(function() v.CanCollide = true end)
            end
        end
    end
end

local function setAfRaw(active)
    S.antiflingEnabled = active
    afEnabled = active
    if active then
        -- Pre-strip everyone's current parts
        for p, _ in pairs(afPartCache) do getAfParts(p) end
        afStep()
        if not afConn then
            afConn = RunService.Stepped:Connect(function()
                if afEnabled then afStep() end
            end)
        end
    else
        if afConn then afConn:Disconnect() afConn = nil end
        restoreAllCanCollide()
    end
end

local function afApply()
    local want = afUserWants and not next(activeHolds)
    if want and not afEnabled then setAfRaw(true)
    elseif not want and afEnabled then setAfRaw(false) end
end
local function afSetUser(active) afUserWants = active and true or false afApply() end
local function afAcquireHold(key) if activeHolds[key] then return end activeHolds[key] = true afApply() end
local function afReleaseHold(key) if not activeHolds[key] then return end activeHolds[key] = nil afApply() end
local function afReleaseAllHolds() activeHolds = {} afApply() end
local function enableAf() afSetUser(true) end
local function disableAf() afSetUser(false) end

-- Hook every player's character for antifling
local function hookPlayerAF(p)
    if p == player then return end
    local function attach(char)
        if not char then return end
        afPartCache[p] = nil
        getAfParts(p)  -- prime cache + strip immediately if enabled
        char.DescendantAdded:Connect(function(v)
            onPartAdded(p, v)
        end)
    end
    if p.Character then attach(p.Character) end
    p.CharacterAdded:Connect(attach)
    p.CharacterRemoving:Connect(function() afPartCache[p] = nil end)
end
for _, p in ipairs(Players:GetPlayers()) do hookPlayerAF(p) end
Players.PlayerAdded:Connect(function(p)
    hookPlayerAF(p)
    invalidateBotCaches()
end)
Players.PlayerRemoving:Connect(function(p)
    afPartCache[p] = nil
    invalidateBotCaches()
end)

stopCurrentEmote = function()
    if S.emoteTrack then stopEmoteTrack(S.emoteTrack) S.emoteTrack = nil end
    if S.emoteMoveConn then S.emoteMoveConn:Disconnect() S.emoteMoveConn = nil end
    if S.emoteCharConn then S.emoteCharConn:Disconnect() S.emoteCharConn = nil end
end
local function startLoopingEmote(id, name)
    stopCurrentEmote()
    if S.hoverEmoteTrack then stopEmoteTrack(S.hoverEmoteTrack) S.hoverEmoteTrack = nil end
    if S.guardEmoteTrack then stopEmoteTrack(S.guardEmoteTrack) S.guardEmoteTrack = nil end
    local c = player.Character if not c then return end
    local h = c:FindFirstChildWhichIsA("Humanoid") if not h then return end
    S.emoteTrack = startEmoteTrack(c, id, true, Enum.AnimationPriority.Action4)
    S.currentAction = name
    S.emoteMoveConn = RunService.Heartbeat:Connect(function()
        if not S.emoteTrack then
            if S.emoteMoveConn then S.emoteMoveConn:Disconnect() S.emoteMoveConn = nil end return
        end
        if h.MoveDirection.Magnitude > 0.1 then stopCurrentEmote() S.currentAction = "Idle" end
    end)
    S.emoteCharConn = player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if S.emoteTrack then local nc = player.Character if nc then S.emoteTrack = startEmoteTrack(nc, id, true, Enum.AnimationPriority.Action4) end end
    end)
end

stopLift = function()
    if not S.liftActive then return end
    S.liftActive = false S.liftFreeze = false S.liftSpeed = 0.3 S.targetLiftSpeed = 0.3
    S.liftHeight = 0 S.liftOffTimer = 0 S.liftTarget = nil S.liftFrozen = false S.liftCurrentPos = nil
    unfreezeBot()
    if S.liftBodyGyro then S.liftBodyGyro:Destroy() S.liftBodyGyro = nil end
    if S.liftLoop then S.liftLoop:Disconnect() S.liftLoop = nil end
    if S.liftCharConn then S.liftCharConn:Disconnect() S.liftCharConn = nil end
    local h = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
    if h then h.PlatformStand = false h.AutoRotate = true end
    afReleaseHold("lift")
    S.currentAction = "Idle"
end

local function spin(speed)
    local c = player.Character
    if not c then return end
    local r = c:FindFirstChild("HumanoidRootPart")
    if not r then return end
    local h = c:FindFirstChildWhichIsA("Humanoid")
    if not h then return end

    if S.spinMover then pcall(function() S.spinMover:Destroy() end) end
    local s = Instance.new("BodyAngularVelocity")
    s.Name = "Spin"
    s.Parent = r
    s.MaxTorque = Vector3.new(0, math.huge, 0)
    s.AngularVelocity = Vector3.new(0, speed, 0)
    S.spinMover = s
    bools.spin = true

    while bools.spin do
        local c2 = player.Character
        if not c2 then break end
        local h2 = c2:FindFirstChildWhichIsA("Humanoid")
        if not h2 or h2.Health <= 0 then break end
        if not s.Parent then break end
        task.wait(0.05)
    end

    if S.spinMover == s then S.spinMover = nil end
    s:Destroy()
    bools.spin = false
end

function S:cleanup()
    self.active = false _G.ByfronAltActive = false
    if getgenv().ByfronControl then getgenv().ByfronControl.active = false end
    if _G.__ByfronChatListener then _G.__ByfronChatListener:Disconnect() _G.__ByfronChatListener = nil end
    _G.__ByfronSupabasePoller = false
    cancelAllThreads()
    for _, k in ipairs({"flingLoop","flingCharConn","hoverLoop","antiflingConn","headSitLoop",
        "headSitCharConn","liftLoop","liftCharConn","antiAfkCon","antiAfkHeartbeat","guardLoop","hoverCharConn",
        "guardCharConn","emoteCharConn","dropkickLoop","dropkickCharConn","marchLoop","marchCharConn","emoteMoveConn"}) do
        if self[k] then self[k]:Disconnect() self[k] = nil end
    end
    for _, k in ipairs({"guardGyro","liftBodyGyro","marchGyro","spinMover"}) do
        if self[k] then self[k]:Destroy() self[k] = nil end
    end
    for _, k in ipairs({"hoverEmoteTrack","guardEmoteTrack","emoteTrack","dropkickTrack"}) do
        stopEmoteTrack(self[k]) self[k] = nil
    end
    if restoreMarchAnimation then pcall(restoreMarchAnimation) end
    if afEnabled then
        afEnabled = false
        if afConn then afConn:Disconnect() afConn = nil end
        restoreAllCanCollide()
    end
    afPartCache = {}
    activeHolds = {}
    afUserWants = false
    for k in pairs(bools) do bools[k] = false end
    resetCharacterPhysics()
    forceStopAllAnims()
    workspace.Gravity = 196.2
    unfreezeBot()
    self.nukeActive = false self.nukeTargets = {} self.nukeCurrentIndex = 1
    self.guardTarget = nil self.guardFlingCooldown = {} self.hoverTarget = nil
    self.dropkickTarget = nil self.dropkickActive = false self.headSitTarget = nil
    self.currentAction = "Idle"
end

local function stopAll()
    cancelAllThreads()
    if stopCurrentEmote then pcall(stopCurrentEmote) end
    if stopMarch then pcall(stopMarch) end
    if stopDropkick then pcall(stopDropkick) end
    if bools.hover and unhover then pcall(unhover) end
    if bools.guard and unguard then pcall(unguard) end
    if S.liftActive then pcall(stopLift) end
    if bools.nuke and stopNuke then pcall(stopNuke) end
    if bools.fling and stopFling then pcall(stopFling) end
    for k in pairs(bools) do bools[k] = false end
    for _, k in ipairs({"flingLoop","flingCharConn","hoverLoop","headSitLoop","headSitCharConn","guardLoop",
        "hoverCharConn","guardCharConn","emoteMoveConn","emoteCharConn"}) do
        if S[k] then S[k]:Disconnect() S[k] = nil end
    end
    for _, k in ipairs({"guardGyro","liftBodyGyro","marchGyro","spinMover"}) do
        if S[k] then S[k]:Destroy() S[k] = nil end
    end
    for _, k in ipairs({"antiAfkCon","antiAfkHeartbeat"}) do
        if S[k] then S[k]:Disconnect() S[k] = nil end
    end
    stopEmoteTrack(S.hoverEmoteTrack) S.hoverEmoteTrack = nil
    stopEmoteTrack(S.guardEmoteTrack) S.guardEmoteTrack = nil
    stopEmoteTrack(S.emoteTrack) S.emoteTrack = nil
    resetCharacterPhysics()
    forceStopAllAnims()
    workspace.Gravity = 196.2
    unfreezeBot()
    afReleaseAllHolds()
    S.nukeActive = false S.nukeTargets = {} S.nukeCurrentIndex = 1
    S.guardTarget = nil S.guardFlingCooldown = {} S.hoverTarget = nil
    S.headSitTarget = nil
    S.currentAction = "Idle"
end

local function fix()
    removeVelocity() stopAll()
    if player.Character then player.Character:BreakJoints() end
end

local function align(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp or not tp.Character then return end
    local tr = tp.Character:FindFirstChild("HumanoidRootPart")
    local mr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not tr or not mr then return end
    removeVelocity()
    mr.CFrame = tr.CFrame + tr.CFrame.RightVector * -5 * (index or 1)
    playOneShotEmote(player.Character, SUMMON_ANIM_IDS[((index or 1) - 1) % 3 + 1])
end
local function gotoPlayer(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp or not tp.Character then return end
    local r = tp.Character:FindFirstChild("HumanoidRootPart")
    local mr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not r or not mr then return end
    removeVelocity() mr.CFrame = r.CFrame
end
local function tower(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp or not tp.Character then return end
    local r = tp.Character:FindFirstChild("HumanoidRootPart") if not r then return end
    bools.tower = true
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not bools.tower or not tp.Character then conn:Disconnect() return end
        local mr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if mr then mr.CFrame = r.CFrame + r.CFrame.UpVector * 5 * (index or 1) removeVelocity() end
    end)
end
local function followPlayer(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp then return end
    bools.follow = true
    while bools.follow do
        if not tp.Parent then break end
        if tp.Character then
            local tr = tp.Character:FindFirstChild("HumanoidRootPart")
            local c = player.Character
            if tr and c then
                local h = c:FindFirstChildWhichIsA("Humanoid")
                if h and h.Health > 0 then h:MoveTo(tr.Position) end
            end
        end
        task.wait(0.1)
    end
    local c = player.Character
    if c then
        local h = c:FindFirstChildWhichIsA("Humanoid")
        if h and h.WalkSpeed ~= 16 then h.WalkSpeed = 16 end
    end
end
local orbitStyles = {
    [1] = function(rot) return CFrame.Angles(0, math.rad(rot), 0) end,
    [2] = function(rot) return CFrame.Angles(math.random(0,360), math.random(0,360), 0) end,
}
local orbitBools = {"orbit", "orbit2"}
local function startOrbit(si, tp, radius, speed)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp or not tp.Character then return false end
    local bn = orbitBools[si] if not bn then return false end
    bools[bn] = true workspace.Gravity = 0
    local rot = indexcircle or 0
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if not bools[bn] or not tp.Character then conn:Disconnect() return end
        local mr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local tr = tp.Character:FindFirstChild("HumanoidRootPart")
        if not mr or not tr then return end
        removeVelocity()
        mr.CFrame = CFrame.new(tr.Position) * orbitStyles[si](rot) * CFrame.new(radius, 0, 0)
        mr.CFrame = CFrame.new(mr.Position, tr.Position)
        rot = (rot + speed) % 360
    end)
    return true
end
local function stalk(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp then return end
    bools.stalk = true
    while bools.stalk do
        if not tp.Parent then break end
        if tp.Character then
            local tr = tp.Character:FindFirstChild("HumanoidRootPart")
            local c = player.Character
            local mr = c and c:FindFirstChild("HumanoidRootPart")
            if tr and mr then
                local dist = (mr.Position - tr.Position).Magnitude
                if dist > 25 then
                    mr.CFrame = tr.CFrame + tr.CFrame.LookVector * -2
                else
                    local off = Vector3.new(math.random(-8,8), 0, math.random(-8,8))
                    local h = c:FindFirstChildWhichIsA("Humanoid")
                    if h and h.Health > 0 then h:MoveTo(tr.Position + off) end
                end
            end
        end
        task.wait(0.28)
    end
end

local function turnBot(degrees)
    stopAll()
    local mr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not mr then return end
    removeVelocity()
    mr.CFrame = mr.CFrame * CFrame.Angles(0, math.rad(degrees), 0)
    S.currentAction = "Turning " .. degrees .. "°"
    task.delay(1.5, function() if S.currentAction:sub(1,7) == "Turning" then S.currentAction = "Idle" end end)
end

local function centerFace()
    stopAll()
    local op = Players:FindFirstChild(masterUsername)
    if not op or not op.Character then return end
    local orr = op.Character:FindFirstChild("HumanoidRootPart")
    local mr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not orr or not mr then return end
    local look = orr.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
    removeVelocity()
    mr.CFrame = CFrame.lookAt(mr.Position, mr.Position + flat.Unit)
    S.currentAction = "Centered"
    task.delay(1.5, function() if S.currentAction == "Centered" then S.currentAction = "Idle" end end)
end

local function startFling(tp)
    stopFling()
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    S.flingTarget = tp
    bools.fling = true
    if not player.Character then
        S.flingCharConn = player.CharacterAdded:Connect(function()
            S.flingCharConn:Disconnect() S.flingCharConn = nil startFling(tp)
        end)
        return
    end
    local r = player.Character:FindFirstChild("HumanoidRootPart")
    if not r then task.wait(0.5) startFling(tp) return end
    afAcquireHold("fling")
    for _, p in pairs(player.Character:GetDescendants()) do
        if p:IsA("BasePart") then p.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5) p.Massless = true end
    end
    local s = Instance.new("BodyAngularVelocity")
    s.Name = "FlingSpin" s.Parent = r s.MaxTorque = Vector3.new(0, math.huge, 0) s.AngularVelocity = Vector3.new(0, 99999, 0)
    local v = Instance.new("BodyVelocity")
    v.Name = "FlingVel" v.Parent = r v.MaxForce = Vector3.new(math.huge, math.huge, math.huge) v.Velocity = Vector3.new(0, 99999, 0)
    S.flingLoop = RunService.Heartbeat:Connect(function()
        if not bools.fling then S.flingLoop:Disconnect() S.flingLoop = nil return end
        if not player.Character then return end
        local r = player.Character:FindFirstChild("HumanoidRootPart") if not r then return end
        local s = r:FindFirstChild("FlingSpin")
        if not s then
            s = Instance.new("BodyAngularVelocity")
            s.Name = "FlingSpin" s.Parent = r s.MaxTorque = Vector3.new(0, math.huge, 0) s.AngularVelocity = Vector3.new(0, 99999, 0)
        end
        local v = r:FindFirstChild("FlingVel")
        if not v then
            v = Instance.new("BodyVelocity")
            v.Name = "FlingVel" v.Parent = r v.MaxForce = Vector3.new(math.huge, math.huge, math.huge) v.Velocity = Vector3.new(0, 99999, 0)
        end
        if S.flingTarget and S.flingTarget.Character then
            local tr = S.flingTarget.Character:FindFirstChild("HumanoidRootPart")
            if tr then
                local tv = tr.Velocity or Vector3.new()
                local sp = tv.Magnitude
                local lt = math.min(0.2 + sp / 500, 0.6)
                local pp = tr.Position + tv * lt
                if sp > 10 then pp = pp + tr.CFrame.LookVector * 1.5 end
                r.CFrame = CFrame.new(pp + Vector3.new(0, 0, 0.5), pp)
            end
        end
        r.Velocity = Vector3.new(0, 99999, 0)
        s.AngularVelocity = Vector3.new(0, 99999, 0)
    end)
    S.flingCharConn = player.CharacterAdded:Connect(function() startFling(S.flingTarget) end)
end
stopFling = function()
    bools.fling = false
    if S.flingLoop then S.flingLoop:Disconnect() S.flingLoop = nil end
    if S.flingCharConn then S.flingCharConn:Disconnect() S.flingCharConn = nil end
    S.flingTarget = nil
    local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if r then
        for _, c in pairs(r:GetChildren()) do if c.Name == "FlingSpin" or c.Name == "FlingVel" then c:Destroy() end end
        for _, p in pairs(player.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5) p.Massless = false end
        end
        r.Velocity = Vector3.new() r.RotVelocity = Vector3.new()
    end
    removeVelocity()
    afReleaseHold("fling")
end

stopDropkick = function()
    if not S.dropkickActive and not bools.dropkick then return end
    bools.dropkick = false S.dropkickActive = false S.dropkickTarget = nil
    if S.dropkickTrack then stopEmoteTrack(S.dropkickTrack) S.dropkickTrack = nil end
    if S.dropkickLoop then S.dropkickLoop:Disconnect() S.dropkickLoop = nil end
    if S.dropkickCharConn then S.dropkickCharConn:Disconnect() S.dropkickCharConn = nil end
    local r = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if r then
        for _, c in pairs(r:GetChildren()) do if c.Name == "DropkickSpin" or c.Name == "DropkickVel" then c:Destroy() end end
        for _, p in pairs(player.Character:GetDescendants()) do
            if p:IsA("BasePart") then p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5) p.Massless = false end
        end
        r.Velocity = Vector3.new() r.RotVelocity = Vector3.new()
    end
    afReleaseHold("dropkick")
    S.currentAction = "Idle" removeVelocity()
end
local function dropkick(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp or not tp.Character then return end
    stopDropkick()
    local c = player.Character if not c then return end
    local r = c:FindFirstChild("HumanoidRootPart") if not r then return end
    S.dropkickActive = true S.dropkickTarget = tp S.currentAction = "Dropkicking " .. tp.Name bools.dropkick = true
    afAcquireHold("dropkick")
    for _, p in pairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.CustomPhysicalProperties = PhysicalProperties.new(100, 0.3, 0.5) p.Massless = true end
    end
    S.dropkickTrack = startEmoteTrack(c, DROPKICK_ANIM_ID, true, Enum.AnimationPriority.Action)
    local s = Instance.new("BodyAngularVelocity")
    s.Name = "DropkickSpin" s.Parent = r s.MaxTorque = Vector3.new(0, math.huge, 0) s.AngularVelocity = Vector3.new(0, 99999, 0)
    local v = Instance.new("BodyVelocity")
    v.Name = "DropkickVel" v.Parent = r v.MaxForce = Vector3.new(math.huge, math.huge, math.huge) v.Velocity = Vector3.new(0, 50, 0)
    S.dropkickLoop = RunService.Heartbeat:Connect(function()
        if not S.dropkickActive or not bools.dropkick then return end
        if not player.Character then stopDropkick() return end
        local mr = player.Character:FindFirstChild("HumanoidRootPart") if not mr then stopDropkick() return end
        local mh = player.Character:FindFirstChildWhichIsA("Humanoid") if not mh or mh.Health <= 0 then stopDropkick() return end
        local tc = S.dropkickTarget and S.dropkickTarget.Character if not tc then stopDropkick() return end
        local tr = tc:FindFirstChild("HumanoidRootPart") if not tr then stopDropkick() return end
        local th = tc:FindFirstChildWhichIsA("Humanoid") if not th or th.Health <= 0 then stopDropkick() return end
        local tv = tr.Velocity local sp = tv.Magnitude
        local tpos = sp > 5 and tr.Position + tv * math.min(0.2 + sp / 500, 0.5) or tr.Position
        mr.CFrame = CFrame.new(tpos + Vector3.new(0, 0, 0.5), tpos)
        local s = mr:FindFirstChild("DropkickSpin")
        if not s then
            s = Instance.new("BodyAngularVelocity")
            s.Name = "DropkickSpin" s.Parent = mr s.MaxTorque = Vector3.new(0, math.huge, 0) s.AngularVelocity = Vector3.new(0, 99999, 0)
        end
        s.AngularVelocity = Vector3.new(0, 99999, 0)
    end)
    S.dropkickCharConn = player.CharacterAdded:Connect(function() stopDropkick() end)
end

local function readMarchCache()
    if not (isfile and isfile(MARCH_CACHE_PATH)) then return nil end
    local ok, dec = pcall(function() return HttpService:JSONDecode(readfile(MARCH_CACHE_PATH)) end)
    if ok and type(dec) == "table" and type(dec.mappings) == "table" and #dec.mappings > 0 then return dec.mappings end
    return nil
end
local function writeMarchCache(mappings)
    if not writefile then return end
    pcall(function() writefile(MARCH_CACHE_PATH, HttpService:JSONEncode({ mappings = mappings })) end)
end
local function scanObjectForAnimations(obj, mappings)
    local function scan(parent, path)
        for _, child in pairs(parent:GetChildren()) do
            if child:IsA("Animation") then
                local fullPath = path .. "." .. child.Name
                local parts = fullPath:split(".")
                local weights = {}
                for _, w in ipairs(child:GetChildren()) do
                    if w:IsA("NumberValue") and w.Name == "Weight" then weights[#weights+1] = w.Value end
                end
                mappings[#mappings+1] = {category = parts[#parts - 1] or "walk", name = parts[#parts], animationId = child.AnimationId, weights = weights}
            elseif #child:GetChildren() > 0 then
                scan(child, path .. "." .. child.Name)
            end
        end
    end
    if obj:IsA("Animation") then
        local weights = {}
        for _, w in ipairs(obj:GetChildren()) do
            if w:IsA("NumberValue") and w.Name == "Weight" then weights[#weights+1] = w.Value end
        end
        mappings[#mappings+1] = {category = "walk", name = obj.Name, animationId = obj.AnimationId, weights = weights}
    else
        scan(obj, obj.Name)
    end
end
local function getObjectsForAsset(assetId)
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(assetId)) end)
    if ok and type(objs) == "table" and #objs > 0 then return objs end
    return nil
end
local function resolveFromAssetIds(assetIdList)
    local mappings = {}
    for _, id in ipairs(assetIdList) do
        local objs = getObjectsForAsset(id)
        if objs then
            for _, obj in ipairs(objs) do
                scanObjectForAnimations(obj, mappings)
                pcall(function() obj.Parent = workspace end)
                task.delay(1, function() pcall(function() obj:Destroy() end) end)
            end
        end
    end
    return mappings
end
local function getBundleAssetIdsFromSniper(bundleId)
    local urls = {
        "https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/AnimationSniper.json",
        "https://raw.githubusercontent.com/7yd7/sniper-Emote/refs/heads/test/AnimationSniperoffsale.json",
    }
    for _, url in ipairs(urls) do
        local ok, body = pcall(function() return game:HttpGet(url) end)
        if ok and body and #body > 100 then
            local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
            if ok2 and type(data) == "table" then
                local list = data.data or data
                if type(list) == "table" then
                    for _, item in pairs(list) do
                        if tostring(item.id) == tostring(bundleId) and type(item.bundledItems) == "table" then
                            return item.bundledItems
                        end
                    end
                end
            end
        end
    end
    return nil
end
local function getBundleAssetIdsFromCatalog(bundleId)
    local url = "https://catalog.roblox.com/v1/bundles/" .. tostring(bundleId) .. "/details"
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if not ok or not body or body == "" then return nil end
    local low = body:sub(1, 100):lower()
    if low:find("<!doctype") or low:find("<html") then return nil end
    local ok2, dec = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok2 or type(dec) ~= "table" then return nil end
    local items = dec.Items
    if type(items) ~= "table" then return nil end
    local ids = {}
    for _, item in ipairs(items) do local id = tonumber(item.Id) if id then ids[#ids+1] = id end end
    return #ids > 0 and ids or nil
end
local function flattenBundleItems(bundledItems)
    local flat = {}
    for _, group in pairs(bundledItems) do
        if type(group) == "table" then
            for _, sub in ipairs(group) do if tonumber(sub) then flat[#flat+1] = tonumber(sub) end end
        elseif tonumber(group) then
            flat[#flat+1] = tonumber(group)
        end
    end
    return flat
end
local function resolveMarchMappings()
    local cached = readMarchCache() if cached then return cached end
    for _, id in ipairs(MARCH_BUNDLE_IDS) do
        local sniperBundle = getBundleAssetIdsFromSniper(id)
        if sniperBundle then
            local flat = flattenBundleItems(sniperBundle)
            if #flat > 0 then
                local m = resolveFromAssetIds(flat)
                if #m > 0 then writeMarchCache(m) return m end
            end
        end
        local direct = resolveFromAssetIds({ id })
        if #direct > 0 then writeMarchCache(direct) return direct end
        local subIds = getBundleAssetIdsFromCatalog(id)
        if subIds then
            local m = resolveFromAssetIds(subIds)
            if #m > 0 then writeMarchCache(m) return m end
        end
    end
    return nil
end
local marchMappings = nil
local function getMarchMappings()
    if marchMappings then return marchMappings end
    marchMappings = resolveMarchMappings()
    return marchMappings
end
local function findAnimateCategory(animate, categoryName)
    local folder = animate:FindFirstChild(categoryName)
    if folder then return folder end
    local lower = categoryName:lower()
    for _, child in ipairs(animate:GetChildren()) do
        if child.Name:lower() == lower then return child end
    end
    return nil
end
applyMarchAnimation = function(char)
    if not char then return end
    local animate = char:FindFirstChild("Animate")
    if not animate then task.wait(0.2) animate = char:FindFirstChild("Animate") if not animate then return end end
    local humanoid = char:FindFirstChildWhichIsA("Humanoid") if not humanoid then return end
    local mappings = getMarchMappings() if not mappings or #mappings == 0 then return end
    for _, track in pairs(humanoid:GetPlayingAnimationTracks()) do pcall(function() track:Stop(0) end) end
    S.marchOriginalAnims = { originals = {}, created = {} }
    local mappingByCategory = {}
    for _, m in ipairs(mappings) do
        local ck = m.category:lower()
        mappingByCategory[ck] = mappingByCategory[ck] or { display = m.category, items = {} }
        mappingByCategory[ck].items[m.name:lower()] = m
    end
    for _, catData in pairs(mappingByCategory) do
        local folder = findAnimateCategory(animate, catData.display)
        if folder then
            local pending = {}
            for nk, m in pairs(catData.items) do pending[nk] = m end
            for _, animObj in ipairs(folder:GetChildren()) do
                if animObj:IsA("Animation") then
                    local nameKey = animObj.Name:lower()
                    local m = pending[nameKey]
                    if m then
                        pending[nameKey] = nil
                        if not S.marchOriginalAnims.originals[animObj] then
                            local saved = {}
                            for _, w in ipairs(animObj:GetChildren()) do
                                if w:IsA("NumberValue") and w.Name == "Weight" then saved[#saved+1] = w.Value end
                            end
                            S.marchOriginalAnims.originals[animObj] = { AnimationId = animObj.AnimationId, weights = saved, name = animObj.Name }
                        end
                        animObj.AnimationId = m.animationId
                        for _, w in ipairs(animObj:GetChildren()) do
                            if w:IsA("NumberValue") and w.Name == "Weight" then w:Destroy() end
                        end
                        for _, wVal in ipairs(m.weights or {}) do
                            local nv = Instance.new("NumberValue")
                            nv.Name = "Weight"; nv.Value = wVal; nv.Parent = animObj
                        end
                        if animObj.Name ~= m.name then animObj.Name = m.name end
                    end
                end
            end
            for _, m in pairs(pending) do
                local newAnim = Instance.new("Animation")
                newAnim.Name = m.name
                newAnim.AnimationId = m.animationId
                for _, wVal in ipairs(m.weights or {}) do
                    local nv = Instance.new("NumberValue")
                    nv.Name = "Weight"; nv.Value = wVal; nv.Parent = newAnim
                end
                newAnim.Parent = folder
                S.marchOriginalAnims.created[#S.marchOriginalAnims.created+1] = { parent = folder, animObj = newAnim }
            end
        end
    end
    if humanoid.MoveDirection.Magnitude == 0 then
        for _ = 1, 2 do
            pcall(function() animate.Disabled = true task.wait() animate.Disabled = false task.wait() end)
        end
    end
end
restoreMarchAnimation = function()
    if not S.marchOriginalAnims then
        forceStopAllAnims()
        return
    end
    local c = player.Character
    local h = c and c:FindFirstChildWhichIsA("Humanoid")
    if h then
        for _, track in ipairs(h:GetPlayingAnimationTracks()) do
            pcall(function() track:Stop(0) end)
        end
    end
    for animObj, data in pairs(S.marchOriginalAnims.originals or {}) do
        if typeof(animObj) == "Instance" and animObj:IsA("Animation") and animObj.Parent then
            pcall(function()
                animObj.AnimationId = data.AnimationId
                if data.name and animObj.Name ~= data.name then animObj.Name = data.name end
            end)
            for _, w in ipairs(animObj:GetChildren()) do
                if w:IsA("NumberValue") and w.Name == "Weight" then w:Destroy() end
            end
            for _, wVal in ipairs(data.weights or {}) do
                local nv = Instance.new("NumberValue")
                nv.Name = "Weight"; nv.Value = wVal; nv.Parent = animObj
            end
        end
    end
    for _, entry in ipairs(S.marchOriginalAnims.created or {}) do
        if entry.animObj and entry.animObj.Parent then entry.animObj:Destroy() end
    end
    S.marchOriginalAnims = nil
    local animate = c and c:FindFirstChild("Animate")
    if animate then
        for _ = 1, 2 do pcall(function() animate.Disabled = true task.wait() animate.Disabled = false task.wait() end) end
    end
end
local function clearMarchGyro()
    if S.marchGyro then S.marchGyro:Destroy() S.marchGyro = nil end
    local c = player.Character
    if c then
        local r = c:FindFirstChild("HumanoidRootPart")
        if r then
            local g = r:FindFirstChild("MarchGyro")
            if g then g:Destroy() end
        end
    end
end
stopMarch = function()
    if not bools.march then return end
    bools.march = false
    if S.marchLoop then S.marchLoop:Disconnect() S.marchLoop = nil end
    if S.marchCharConn then S.marchCharConn:Disconnect() S.marchCharConn = nil end
    clearMarchGyro()
    restoreMarchAnimation()
    forceStopAllAnims()
    local h = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
    if h then h.WalkSpeed = 16 h.AutoRotate = true end
    S.currentAction = "Idle"
end
local function ensureMarchGyro(myRoot)
    local gyro = myRoot:FindFirstChild("MarchGyro")
    if not gyro then
        gyro = Instance.new("BodyGyro")
        gyro.Name = "MarchGyro" gyro.Parent = myRoot
        gyro.MaxTorque = Vector3.new(0, math.huge, 0) gyro.P = 30000 gyro.D = 800
    end
    S.marchGyro = gyro
    return gyro
end
local function startMarch()
    stopMarch()
    local c = player.Character if not c then return end
    local h = c:FindFirstChildWhichIsA("Humanoid") if not h then return end
    local mr = c:FindFirstChild("HumanoidRootPart") if not mr then return end
    local mappings = getMarchMappings()
    if not mappings or #mappings == 0 then
        respondWithCmd("March animations unavailable.", "march")
        return
    end
    h.WalkSpeed = 0 h:MoveTo(mr.Position) task.wait(0.3)
    bools.march = true S.currentAction = "Marching"
    applyMarchAnimation(c) task.wait(0.4)
    h.AutoRotate = false h.WalkSpeed = 22
    local formationOffset = (index or 1) * 5
    local function applyFacing(myRoot, ownerRoot)
        local gyro = ensureMarchGyro(myRoot)
        local look = ownerRoot.CFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
        gyro.CFrame = CFrame.lookAt(myRoot.Position, myRoot.Position + flat)
    end
    S.marchLoop = RunService.Heartbeat:Connect(function()
        if not bools.march then if S.marchLoop then S.marchLoop:Disconnect() S.marchLoop = nil end return end
        if not player.Character then return end
        local myRoot = player.Character:FindFirstChild("HumanoidRootPart") if not myRoot then return end
        local op = Players:FindFirstChild(masterUsername)
        if not op or not op.Character then return end
        local orr = op.Character:FindFirstChild("HumanoidRootPart") if not orr then return end
        local target = orr.Position + orr.CFrame.LookVector * (-formationOffset)
        local dist = (target - myRoot.Position).Magnitude
        if dist > 25 then
            local look = orr.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
            myRoot.CFrame = CFrame.lookAt(target, target + flat)
        else
            h:MoveTo(target)
        end
        applyFacing(myRoot, orr)
    end)
    S.marchCharConn = player.CharacterAdded:Connect(function()
        task.wait(0.5)
        if bools.march then
            S.marchOriginalAnims = nil clearMarchGyro()
            local nc = player.Character
            if nc then
                local nh = nc:FindFirstChildWhichIsA("Humanoid")
                if nh then nh.WalkSpeed = 0 nh.AutoRotate = false end
                task.wait(0.3) applyMarchAnimation(nc) task.wait(0.4)
                if nh then nh.WalkSpeed = 22 end
            end
        end
    end)
end

stopNuke = function()
    bools.nuke = false S.nukeActive = false S.nukeTargets = {} S.nukeCurrentIndex = 1 S.currentAction = "Idle"
    cancelThread("nuke")
    if bools.fling then stopFling() end
end
local function startNuke()
    if bools.nuke then return end
    local targets = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p.Name ~= masterUsername and not table.find(botList, p.Name) then
            if UseDisplayNames then
                if not table.find(botList, p.DisplayName) and not isWhitelisted(p) then targets[#targets+1] = p end
            else
                if not isWhitelisted(p) then targets[#targets+1] = p end
            end
        end
    end
    if #targets == 0 then respondWithCmd("No valid targets for nuke.", "nuke") return end
    if bools.fling then stopFling() end
    S.nukeActive = true bools.nuke = true S.nukeTargets = targets S.nukeCurrentIndex = 1 S.currentAction = "Nuking"
    local function nextT()
        if #S.nukeTargets == 0 then return nil end
        local last = S.nukeTargets[S.nukeCurrentIndex]
        if #S.nukeTargets > 1 then
            local avail = {}
            for _, t in ipairs(S.nukeTargets) do if t ~= last then avail[#avail+1] = t end end
            if #avail > 0 then
                local ch = avail[math.random(1, #avail)]
                for i, t in ipairs(S.nukeTargets) do if t == ch then S.nukeCurrentIndex = i break end end
                return ch
            end
        end
        return S.nukeTargets[S.nukeCurrentIndex]
    end
    spawnThread("nuke", function()
        while S.nukeActive and bools.nuke do
            local t = nextT()
            if not t then
                respondWithCmd("No more nuke targets.", "nuke")
                stopNuke()
                break
            end
            S.currentAction = "Nuking " .. t.Name
            startFling(t)
            respondWithCmd("Nuke flinging " .. t.Name .. " for 5 seconds.", "nuke")
            local el = 0
            while S.nukeActive and bools.nuke and el < 5 do task.wait(0.1) el = el + 0.1 end
            stopFling()
        end
        stopFling()
    end)
end

local function headsit(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    S.headSitTarget = tp
    if S.headSitLoop then S.headSitLoop:Disconnect() S.headSitLoop = nil end
    if S.headSitCharConn then S.headSitCharConn:Disconnect() S.headSitCharConn = nil end
    local function start()
        local h = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid") if not h then return end
        h.Sit = true
        if S.headSitLoop then S.headSitLoop:Disconnect() end
        S.headSitLoop = RunService.Heartbeat:Connect(function()
            if not S.headSitTarget or not S.headSitTarget.Character or not player.Character or h.Sit == false then
                S.headSitLoop:Disconnect() S.headSitLoop = nil return
            end
            local tr = S.headSitTarget.Character:FindFirstChild("HumanoidRootPart")
            local mr = player.Character:FindFirstChild("HumanoidRootPart")
            if tr and mr then mr.CFrame = tr.CFrame * CFrame.new(0, 1.6, 0.4) end
        end)
    end
    start()
    S.headSitCharConn = player.CharacterAdded:Connect(function() task.wait(0.5) start() end)
end
unheadsit = function()
    if S.headSitLoop then S.headSitLoop:Disconnect() S.headSitLoop = nil end
    if S.headSitCharConn then S.headSitCharConn:Disconnect() S.headSitCharConn = nil end
    S.headSitTarget = nil
    local h = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
    if h then h.Sit = false h:ChangeState(Enum.HumanoidStateType.Jumping) end
end

local function startLift(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp then return end
    stopLift()

    S.liftTarget = tp
    S.liftActive = true
    S.liftSpeed = 0.3
    S.targetLiftSpeed = 0.3
    S.liftHeight = 0
    S.liftOffTimer = 0
    S.liftFrozen = false
    S.liftFreeze = false
    S.liftCurrentPos = nil
    S.liftBodyGyro = nil
    unfreezeBot()
    afAcquireHold("lift")

    if S.liftLoop then S.liftLoop:Disconnect() end
    if S.liftCharConn then S.liftCharConn:Disconnect() end

    local lastLiftChar = nil
    local lt = tick()

    S.liftLoop = RunService.Heartbeat:Connect(function()
        local dt = tick() - lt
        lt = tick()
        if dt > 0.1 then dt = 0.05 end

        if not S.liftActive or not S.liftTarget then stopLift() return end
        if not S.liftTarget.Parent then stopLift() return end
        if not S.liftTarget.Character then return end

        local c = player.Character
        if not c then lastLiftChar = nil return end
        local mr = c:FindFirstChild("HumanoidRootPart")
        if not mr then lastLiftChar = nil return end
        local h = c:FindFirstChildWhichIsA("Humanoid")
        if not h or h.Health <= 0 then lastLiftChar = nil return end

        if lastLiftChar ~= c then
            lastLiftChar = c
            S.liftCurrentPos = mr.Position
            S.liftHeight = 0
            S.liftSpeed = 0.3
            S.targetLiftSpeed = 0.3
            S.liftFrozen = false
            S.liftFreeze = false
            S.liftOffTimer = 0
            if S.liftBodyGyro then S.liftBodyGyro:Destroy() S.liftBodyGyro = nil end
        end

        local tr = S.liftTarget.Character:FindFirstChild("HumanoidRootPart")
        if not tr then return end

        h.PlatformStand = true
        h.AutoRotate = false

        if not S.liftBodyGyro or S.liftBodyGyro.Parent ~= mr then
            if S.liftBodyGyro then S.liftBodyGyro:Destroy() end
            local g = Instance.new("BodyGyro")
            g.Name = "LiftGyro"
            g.Parent = mr
            g.MaxTorque = Vector3.new(4000, 4000, 4000)
            g.D = 1000
            g.P = 10000
            g.CFrame = CFrame.fromEulerAnglesXYZ(math.rad(90), 0, 0)
            S.liftBodyGyro = g
        end

        local sd = S.targetLiftSpeed - S.liftSpeed
        if math.abs(sd) > 0.001 then
            S.liftSpeed = S.liftSpeed + math.sign(sd) * math.min(math.abs(sd), 0.5 * dt)
        else
            S.liftSpeed = S.targetLiftSpeed
        end

        if not S.liftFreeze then S.liftHeight = S.liftHeight + S.liftSpeed * dt end
        if S.liftHeight < 0 then S.liftHeight = 0 end

        if S.liftFreeze and S.liftSpeed == 0 and not S.liftFrozen then
            freezeBot()
            S.liftFrozen = true
            if S.liftBodyGyro then S.liftBodyGyro:Destroy() S.liftBodyGyro = nil end
        end

        local th = S.liftTarget.Character:FindFirstChildWhichIsA("Humanoid")
        local hh = th and th.HipHeight or 2
        local fp = tr.Position - Vector3.new(0, hh, 0)
        local tv = tr.Velocity
        local fall = tv and tv.Y < -10
        local hd = (Vector2.new(tr.Position.X, tr.Position.Z) - Vector2.new(mr.Position.X, mr.Position.Z)).Magnitude

        local reset = false
        if fall and S.liftHeight > 1 then reset = true
        elseif hd > 4 then
            S.liftOffTimer = S.liftOffTimer + dt
            if S.liftOffTimer >= 3 then reset = true end
        else
            S.liftOffTimer = 0
        end
        if not reset and tr.Position.Y < mr.Position.Y - 5 and S.liftHeight > 1 then reset = true end

        if reset then
            S.liftHeight = 0
            S.liftSpeed = 0.3
            S.targetLiftSpeed = 0.3
            S.liftOffTimer = 0
            S.liftFrozen = false
            S.liftFreeze = false
            unfreezeBot()
            S.liftCurrentPos = fp
            mr.CFrame = CFrame.lookAt(fp, fp + Vector3.new(0, 1, 0))
        else
            local tb = fp + Vector3.new(0, S.liftHeight, 0)
            if S.liftCurrentPos then
                S.liftCurrentPos = S.liftCurrentPos + (tb - S.liftCurrentPos) * 0.15
            else
                S.liftCurrentPos = tb
            end
            mr.CFrame = CFrame.lookAt(S.liftCurrentPos, S.liftCurrentPos + Vector3.new(0, 1, 0))
        end
    end)
end
local function freezelift()
    if not S.liftActive then return end
    S.liftFreeze = true S.targetLiftSpeed = 0
end

-- ============ HOVER (raw CFrame — phases through walls) ============
local function hover(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp then return end

    stopAll()
    bools.hover = true
    S.hoverTarget = tp
    S.currentAction = "Hovering " .. tp.Name

    local lastHoverChar = nil

    if S.hoverLoop then S.hoverLoop:Disconnect() end
    S.hoverLoop = RunService.Heartbeat:Connect(function()
        if not bools.hover or not S.hoverTarget then
            if S.hoverLoop then S.hoverLoop:Disconnect() S.hoverLoop = nil end
            lastHoverChar = nil
            return
        end
        if not _G.ByfronAltActive then return end

        if not S.hoverTarget.Parent then return end
        if not S.hoverTarget.Character then return end
        local tr = S.hoverTarget.Character:FindFirstChild("HumanoidRootPart")
        if not tr then return end
        local th = S.hoverTarget.Character:FindFirstChildWhichIsA("Humanoid")
        if not th or th.Health <= 0 then return end

        local c = player.Character
        if not c then lastHoverChar = nil return end
        local mr = c:FindFirstChild("HumanoidRootPart")
        if not mr then lastHoverChar = nil return end
        local h = c:FindFirstChildWhichIsA("Humanoid")
        if not h or h.Health <= 0 then lastHoverChar = nil return end

        if lastHoverChar ~= c then
            lastHoverChar = c
            if S.hoverEmoteTrack then stopEmoteTrack(S.hoverEmoteTrack) end
            S.hoverEmoteTrack = startEmoteTrack(c, HOVER_ANIM_ID, true, Enum.AnimationPriority.Action4)
        end

        h.PlatformStand = true
        h.AutoRotate = false

        local pia, ac = getMyFormationSlot()
        local ox = 0
        if ac == 1 then ox = 0
        elseif ac == 2 then ox = (pia == 1) and -5 or 5
        else
            if pia == 1 then ox = 0
            elseif pia == 2 then ox = -5
            else ox = 5 end
        end

        local cf = tr.CFrame
        local np = cf.Position + cf.RightVector * ox + cf.LookVector * -2 + Vector3.new(0, 2, 0)
        -- Direct CFrame write: physics engine does not run collision on this,
        -- so the character clips through walls like in v3.
        mr.CFrame = CFrame.new(np, np + cf.LookVector)
        mr.AssemblyLinearVelocity = Vector3.zero
        mr.AssemblyAngularVelocity = Vector3.zero
    end)
end
unhover = function()
    bools.hover = false
    if S.hoverLoop then S.hoverLoop:Disconnect() S.hoverLoop = nil end
    S.hoverTarget = nil
    stopEmoteTrack(S.hoverEmoteTrack) S.hoverEmoteTrack = nil
    local h = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
    if h then h.PlatformStand = false h.AutoRotate = true end
    removeVelocity() S.currentAction = "Idle"
end

-- ============ GUARD ============
guard = function(tp)
    if not tp then tp = Players:FindFirstChild(masterUsername) end
    if not tp then return end

    stopAll()
    bools.guard = true
    S.guardTarget = tp
    S.currentAction = "Guarding " .. tp.Name

    if S.guardGyro then S.guardGyro:Destroy() end
    S.guardGyro = nil

    local lastGuardChar = nil

    if S.guardLoop then S.guardLoop:Disconnect() end
    S.guardLoop = RunService.Heartbeat:Connect(function()
        if not bools.guard or not S.guardTarget then
            if S.guardLoop then S.guardLoop:Disconnect() S.guardLoop = nil end
            if S.guardGyro then S.guardGyro:Destroy() S.guardGyro = nil end
            lastGuardChar = nil
            return
        end
        if not _G.ByfronAltActive then return end
        if bools.fling or bools.dropkick or bools.march then return end

        if not S.guardTarget.Parent then return end
        if not S.guardTarget.Character then return end
        local tr = S.guardTarget.Character:FindFirstChild("HumanoidRootPart")
        if not tr then return end
        local th = S.guardTarget.Character:FindFirstChildWhichIsA("Humanoid")
        if not th or th.Health <= 0 then return end

        local c = player.Character
        if not c then lastGuardChar = nil return end
        local mr = c:FindFirstChild("HumanoidRootPart")
        if not mr then lastGuardChar = nil return end
        local hh = c:FindFirstChildWhichIsA("Humanoid")
        if not hh or hh.Health <= 0 then lastGuardChar = nil return end

        if lastGuardChar ~= c then
            lastGuardChar = c
            if S.guardEmoteTrack then stopEmoteTrack(S.guardEmoteTrack) end
            S.guardEmoteTrack = startEmoteTrack(c, GUARD_ANIM_ID, true, Enum.AnimationPriority.Action4)
            if S.guardGyro then S.guardGyro:Destroy() S.guardGyro = nil end
        end

        hh.PlatformStand = true

        local pia, ac = getMyFormationSlot()
        local slot = ((pia - 1) % 3) + 1
        local radius = 10
        local ad
        if ac == 1 then ad = 0
        elseif ac == 2 then ad = (slot == 1) and -45 or 45
        else
            if slot == 1 then ad = 0
            elseif slot == 2 then ad = -50
            else ad = 50 end
        end

        local cf = tr.CFrame
        local rad = math.rad(ad)
        local fo = cf.LookVector * (radius * math.cos(rad))
        local ro = cf.RightVector * (radius * math.sin(rad))
        local np = cf.Position + fo + ro
        np = Vector3.new(np.X, tr.Position.Y, np.Z)
        mr.CFrame = CFrame.new(np, np + cf.LookVector)
        mr.AssemblyLinearVelocity = Vector3.zero
        mr.AssemblyAngularVelocity = Vector3.zero

        if not S.guardGyro or S.guardGyro.Parent ~= mr then
            if S.guardGyro then S.guardGyro:Destroy() end
            S.guardGyro = Instance.new("BodyGyro")
            S.guardGyro.Name = "GuardGyro"
            S.guardGyro.Parent = mr
            S.guardGyro.MaxTorque = Vector3.new(4000, 4000, 4000)
            S.guardGyro.D = 1000
            S.guardGyro.P = 10000
        end
        S.guardGyro.CFrame = CFrame.new(mr.Position, mr.Position + cf.LookVector)

        for _, p in pairs(Players:GetPlayers()) do
            if p ~= player and p.Character and not isWhitelisted(p) then
                local pr = p.Character:FindFirstChild("HumanoidRootPart")
                if pr then
                    local d = (pr.Position - mr.Position).Magnitude
                    if d < 10 then
                        local now = tick()
                        if not S.guardFlingCooldown[p.Name] or now - S.guardFlingCooldown[p.Name] > 5 then
                            S.guardFlingCooldown[p.Name] = now
                            startFling(p)
                            task.spawn(function() task.wait(5) if bools.fling and S.flingTarget == p then stopFling() end end)
                        end
                    end
                end
            end
        end
    end)
end
unguard = function()
    bools.guard = false
    if S.guardLoop then S.guardLoop:Disconnect() S.guardLoop = nil end
    if S.guardGyro then S.guardGyro:Destroy() S.guardGyro = nil end
    S.guardTarget = nil S.guardFlingCooldown = {}
    stopEmoteTrack(S.guardEmoteTrack) S.guardEmoteTrack = nil
    local h = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
    if h then h.PlatformStand = false end
    removeVelocity() S.currentAction = "Idle"
end

local function toggleAntiAfk(notify)
    if S.antiAfkCon then S.antiAfkCon:Disconnect() S.antiAfkCon = nil end
    if S.antiAfkHeartbeat then S.antiAfkHeartbeat:Disconnect() S.antiAfkHeartbeat = nil end
    if getconnections then
        for _, c in getconnections(player.Idled) do
            pcall(function() c:Disable() end) pcall(function() c:Disconnect() end)
        end
    end
    local function pulse()
        pcall(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new()) end)
        pcall(function()
            local v = Instance.new("VirtualInputManager")
            v:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            v:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            v:Destroy()
        end)
    end
    S.antiAfkCon = player.Idled:Connect(pulse)
    local lp = tick()
    S.antiAfkHeartbeat = RunService.Heartbeat:Connect(function() if tick() - lp >= 10 then lp = tick() pulse() end end)
    if notify ~= false then respondWithCmd("Anti idle enabled.", "antiafk") end
end
local function rejoin()
    if S.rejoinPending then return end
    S.rejoinPending = true respondWithCmd("Rejoining...", "rejoin")
    task.wait(0.5) TeleportService:Teleport(game.PlaceId, player)
end
local function autoSummon()
    local op = Players:FindFirstChild(masterUsername)
    if not op or not op.Character then return end
    local tr = op.Character:FindFirstChild("HumanoidRootPart")
    local mr = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not tr or not mr then return end
    removeVelocity() mr.CFrame = tr.CFrame + tr.CFrame.RightVector * -5 * (index or 1)
end
if index then task.wait(2) pcall(autoSummon) end
if antiAFK and index then pcall(toggleAntiAfk, false) end

Players.PlayerRemoving:Connect(function(p)
    S.guardFlingCooldown[p.Name] = nil
    if S.guardTarget == p and unguard then unguard() end
    if S.hoverTarget == p and unhover then unhover() end
    if S.flingTarget == p and stopFling then stopFling() end
    if S.liftTarget == p then stopLift() end
    if S.dropkickTarget == p and stopDropkick then stopDropkick() end
    if S.headSitTarget == p then unheadsit() end
end)

-- ============ MILITARY PHRASES ============
local recentMessages = {}
local function isDuplicate(msg)
    local id = msg.MessageId if not id then return false end
    local now = tick()
    if recentMessages[id] and (now - recentMessages[id]) < 2 then return true end
    recentMessages[id] = now
    for k, t in pairs(recentMessages) do if now - t > 10 then recentMessages[k] = nil end end
    return false
end
local function handleMilitaryPhrase(sp, txt)
    if sp.Name ~= masterUsername then return false end
    local atk = txt:match("^SQUAD, ATTACK (.+)!$")
    if atk then
        sendChat(randomMilitaryResponse())
        local t = findPlayer(atk)
        if t then startFling(t) S.currentAction = "Flinging " .. t.Name else sendChat("TARGET NOT FOUND, SIR!") end
        return true
    end
    local prot = txt:match("^SQUAD, PROTECT (.+)!$")
    if prot then
        sendChat(randomMilitaryResponse())
        local t = findPlayer(prot)
        if t then guard(t) S.currentAction = "Protecting " .. t.Name else sendChat("TARGET NOT FOUND, SIR!") end
        return true
    end
    if txt == "SQUAD, ATTENTION!" then
        sendChat(randomMilitaryResponse())
        stopAll()
        local op = Players:FindFirstChild(masterUsername)
        if op and op.Character and player.Character then
            local tr = op.Character:FindFirstChild("HumanoidRootPart")
            local mr = player.Character:FindFirstChild("HumanoidRootPart")
            if tr and mr then
                removeVelocity()
                mr.CFrame = tr.CFrame + tr.CFrame.RightVector * -5 * (index or 1)
            end
        end
        startLoopingEmote(SQUAD_ATTENTION_ANIM_ID, "Squad Attention")
        return true
    elseif txt == "GET DOWN!" then
        sendChat(randomMilitaryResponse())
        stopAll()
        startLoopingEmote(GETDOWN_ANIM_ID, "Get Down")
        return true
    elseif txt == "SQUAD, PRESENT ARMS!" then
        sendChat(randomMilitaryResponse())
        stopAll()
        startLoopingEmote(PRESENT_ARMS_ANIM_ID, "Present Arms")
        return true
    elseif txt == "SQUAD, ORDER ARMS!" then
        sendChat(randomMilitaryResponse())
        stopAll()
        S.currentAction = "Idle"
        return true
    elseif txt == "SQUAD, HALT!" then
        sendChat(randomMilitaryResponse())
        stopAll()
        return true
    elseif txt == "SQUAD, FORWARD QUICK MARCH!" then
        sendChat(randomMilitaryResponse())
        stopAll()
        startMarch()
        return true
    elseif txt == "SQUAD, RIGHT TURN!" then sendChat(randomMilitaryResponse()) turnBot(-90) return true
    elseif txt == "SQUAD, LEFT TURN!" then sendChat(randomMilitaryResponse()) turnBot(90) return true
    elseif txt == "SQUAD, ABOUT TURN!" then sendChat(randomMilitaryResponse()) turnBot(180) return true
    elseif txt == "SQUAD, RIGHT INCLINE!" then sendChat(randomMilitaryResponse()) turnBot(-45) return true
    elseif txt == "SQUAD, LEFT INCLINE!" then sendChat(randomMilitaryResponse()) turnBot(45) return true
    elseif txt == "SQUAD, CENTER FACE!" then sendChat(randomMilitaryResponse()) centerFace() return true
    end
    return false
end

-- ============ COMMAND DISPATCHER ============
local PRESERVE_EMOTE_COMMANDS = {
    emote1 = true, emote2 = true, emote3 = true,
    say = true, credits = true, status = true,
    announce = true, antiafk = true, rejoin = true,
    whitelist = true, unwhitelist = true, w = true,
}

local function runCommand(sp, isOS, msg)
    if not msg or type(msg) ~= "string" then return false end
    if msg:sub(1, #cmdPrefix) ~= cmdPrefix then return false end
    local cmd = msg:sub(#cmdPrefix + 1)
    local parts = {}
    for w in cmd:gmatch("%S+") do parts[#parts+1] = w end
    if #parts == 0 then return false end
    local command = parts[1] table.remove(parts, 1)
    local sel, args
    if command == "lift" or command == "elevator" or command == "dropkick" or command == "d" then
        sel, args = parseSelectorFromArgs(parts) if not sel then sel = "bot1" end
    else sel, args = parseBotSelector(parts) end
    if not shouldExecute(sel) then return false end
    if not PRESERVE_EMOTE_COMMANDS[command] then
        if stopCurrentEmote then pcall(stopCurrentEmote) end
    end
    local function gtp()
        local tn = args[1]
        if tn and tn:lower() == "me" then return sp end
        if tn and tn:lower() == "owner" then return Players:FindFirstChild(masterUsername) end
        if not tn or tn == "" then return sp end
        return findPlayer(tn)
    end

    if command == "stop" then stopAll() respondWithCmd("All commands stopped.", command)
    elseif command == "status" then respondWithCmd(displayName .. " (" .. S.currentAction .. ")", command)
    elseif command == "untower" then bools.tower = false S.currentAction = "Idle" respondWithCmd("Tower formation removed.", command)
    elseif (command == "align" or command == "s" or command == "bring"
            or command == "summon" or command == "sum") then
        stopAll() local t = gtp()
        if t then align(t) S.currentAction = "Summoned to " .. t.Name respondWithCmd("Summoned to " .. t.Name .. ".", command)
        else respondWithCmd("Player not found.", command) end
    elseif command:sub(1,7) == "dance" then
        local n = args[1] or "" sendChat("/e dance" .. (n ~= "" and " " .. n or ""))
        S.currentAction = "Dancing" respondWithCmd("Dance performed.", command)
    elseif command == "emote1" then startLoopingEmote(EMOTE1_ID, "Emote 1") respondWithCmd("Playing emote 1.", command)
    elseif command == "emote2" then startLoopingEmote(EMOTE2_ID, "Emote 2") respondWithCmd("Playing emote 2.", command)
    elseif command == "emote3" then startLoopingEmote(EMOTE3_ID, "Emote 3") respondWithCmd("Playing emote 3.", command)
    elseif command == "spin" then
        local spd = tonumber(args[1]) or 20 S.currentAction = "Spinning"
        respondWithCmd("Spinning at speed " .. spd .. ".", command)
        spawnThread("spin", spin, spd)
    elseif command == "unspin" then
        bools.spin = false
        if S.spinMover then S.spinMover:Destroy() S.spinMover = nil end
        S.currentAction = "Idle" respondWithCmd("Stopped spinning.", command)
    elseif command == "ws" then
        local w = tonumber(args[1])
        if w then player.Character.Humanoid.WalkSpeed = w respondWithCmd("Walk speed set to " .. w .. ".", command)
        else respondWithCmd("Invalid speed.", command) end
    elseif command == "undance" then
        player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        S.currentAction = "Idle" respondWithCmd("Dance stopped.", command)
    elseif command == "say" then local mt = table.concat(args, " ") if mt ~= "" then sendChat(mt) end
    elseif command == "fix" then fix() S.currentAction = "Fixing" respondWithCmd("Bot " .. index .. " has been fixed.", command)
    elseif command == "unorbit" then
        bools.orbit = false bools.orbit2 = false workspace.Gravity = 196.2
        S.currentAction = "Idle" respondWithCmd("Stopped orbiting.", command)
    elseif command == "goto" then
        stopAll() local t = gtp()
        if t then gotoPlayer(t) S.currentAction = "Teleported to " .. t.Name respondWithCmd("Teleported to " .. t.Name .. ".", command)
        else respondWithCmd("Player not found.", command) end
    elseif command == "tower" then
        stopAll() local t = gtp()
        if t then tower(t) S.currentAction = "Towering on " .. t.Name respondWithCmd("Tower formation on " .. t.Name .. ".", command)
        else respondWithCmd("Player not found.", command) end
    elseif command == "unfollow" then
        bools.follow = false
        local h = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
        if h and h.WalkSpeed ~= 16 then h.WalkSpeed = 16 end
        S.currentAction = "Idle" respondWithCmd("Stopped following.", command)
    elseif command == "orbit" then
        stopAll() local t = gtp()
        local r = tonumber(args[2]) or 6 local s = tonumber(args[3]) or 2
        if startOrbit(1, t, r, s) then
            S.currentAction = "Orbiting " .. (t and t.Name or "owner")
            respondWithCmd("Orbiting " .. (t and t.Name or "owner") .. " (style 1).", command)
        else respondWithCmd("Player not found.", command) end
    elseif command == "orbit2" then
        stopAll() local t = gtp()
        local r = tonumber(args[2]) or 6 local s = tonumber(args[3]) or 2
        if startOrbit(2, t, r, s) then
            S.currentAction = "Orbiting " .. (t and t.Name or "owner")
            respondWithCmd("Orbiting " .. (t and t.Name or "owner") .. " (style 2).", command)
        else respondWithCmd("Player not found.", command) end
    elseif command == "unstalk" then bools.stalk = false S.currentAction = "Idle" respondWithCmd("Stopped stalking.", command)
    elseif command == "stalk" then
        stopAll() local t = gtp()
        if t then S.currentAction = "Stalking " .. t.Name respondWithCmd("Stalking " .. t.Name .. ".", command) spawnThread("stalk", stalk, t)
        else respondWithCmd("Player not found.", command) end
    elseif command == "follow" then
        stopAll() local t = gtp()
        if t then
            bools.follow = true S.currentAction = "Following " .. t.Name
            respondWithCmd("Following " .. t.Name .. ".", command) spawnThread("follow", followPlayer, t)
        else respondWithCmd("Player not found.", command) end
    elseif (command == "fling" or command == "f") then
        local t = gtp() startFling(t)
        S.currentAction = "Flinging " .. (t and t.Name or "owner")
        respondWithCmd("Fling mode activated on " .. (t and t.Name or "owner") .. ".", command)
    elseif command == "unfling" then stopFling() S.currentAction = "Idle" respondWithCmd("Fling mode deactivated.", command)
    elseif (command == "dropkick" or command == "d") then
        local t = gtp()
        if t then dropkick(t) respondWithCmd("Dropkicking " .. t.Name .. ".", command)
        else respondWithCmd("Player not found.", command) end
    elseif (command == "hover" or command == "h") then
        local t = gtp() hover(t)
        respondWithCmd("Hovering beside " .. (t and t.Name or "owner") .. ".", command)
    elseif command == "unhover" then unhover() respondWithCmd("Hover stopped.", command)
    elseif command == "credits" then respondWithCmd("Created by Byfron Development. This script is called Byfron's Alt Control", command)
    elseif command == "antifling" then
        local v = args[1] and args[1]:lower()
        if v == "false" then
            disableAf() respondWithCmd("Antifling disabled.", command)
        elseif v == "true" or v == nil then
            local wasEnabled = afUserWants
            enableAf()
            if wasEnabled then respondWithCmd("Antifling is already enabled.", command)
            else respondWithCmd("Antifling enabled.", command) end
        else respondWithCmd("Usage: .antifling true/false", command) end
    elseif command == "unantifling" then
        disableAf() respondWithCmd("Antifling disabled.", command)
    elseif (command == "nuke" or command == "n") then
        if bools.nuke then respondWithCmd("Nuke already running.", command)
        else startNuke() respondWithCmd("Nuke started.", command) end
    elseif command == "unnuke" then
        if bools.nuke then stopNuke() respondWithCmd("Nuke stopped.", command)
        else respondWithCmd("Nuke is not active.", command) end
    elseif command == "announce" then
        local v = args[1] and args[1]:lower()
        if v == "true" then
            announceEnabled = true if GENV then GENV.announce = true end
            respondWithCmd("Announcements enabled.", command)
        elseif v == "false" then
            announceEnabled = false if GENV then GENV.announce = false end
            respondWithCmd("Announcements disabled.", command)
        else respondWithCmd("Usage: .announce true/false", command) end
    elseif command == "headsit" then
        local t = gtp() headsit(t)
        S.currentAction = "Headsitting " .. (t and t.Name or "owner")
        respondWithCmd("Headsit on " .. (t and t.Name or "owner") .. ".", command)
    elseif command == "unheadsit" then unheadsit() S.currentAction = "Idle" respondWithCmd("Headsit stopped.", command)
    elseif command == "lift" then
        local t = gtp()
        if t then startLift(t) S.currentAction = "Lifting " .. t.Name respondWithCmd("Lift activated on " .. t.Name .. ".", command)
        else respondWithCmd("Player not found.", command) end
    elseif command == "elevator" then
        local t = gtp()
        if t then startLift(t) S.currentAction = "Elevator on " .. t.Name respondWithCmd("Elevator activated on " .. t.Name .. ".", command)
        else respondWithCmd("Player not found.", command) end
    elseif command == "freezelift" then
        if S.liftActive then freezelift() respondWithCmd("Platform frozen.", command)
        else respondWithCmd("No lift active to freeze.", command) end
    elseif command == "unlift" then stopLift() S.currentAction = "Idle" respondWithCmd("Lift stopped.", command)
    elseif command == "antiafk" then
        local nn = (args[1] and args[1]:lower() == "nonotify")
        if S.antiAfkCon then
            S.antiAfkCon:Disconnect() S.antiAfkCon = nil
            if S.antiAfkHeartbeat then S.antiAfkHeartbeat:Disconnect() S.antiAfkHeartbeat = nil end
            respondWithCmd("Anti idle disabled.", command)
        else toggleAntiAfk(not nn) end
    elseif command == "rejoin" then rejoin()
    elseif (command == "guard" or command == "g" or command == "protect") then
        local t = gtp()
        if t then guard(t) respondWithCmd("Guard mode activated on " .. t.Name .. ".", command)
        else respondWithCmd("Player not found.", command) end
    elseif command == "unguard" then unguard() respondWithCmd("Guard mode deactivated.", command)
    elseif (command == "whitelist" or command == "w") then
        if not isOS then respondWithCmd("Only the owner can manage the whitelist.", command) return true end
        local tn = args[1]
        if not tn then respondWithCmd("Usage: .whitelist <player>", command) return true end
        local t = findPlayer(tn)
        if not t then respondWithCmd("Player not found.", command) return true end
        if isWhitelisted(t) then respondWithCmd(t.Name .. " is already whitelisted.", command)
        else whitelist[#whitelist+1] = t.Name rebuildWhitelistSet() respondWithCmd(t.Name .. " has been whitelisted.", command) end
    elseif command == "unwhitelist" then
        if not isOS then respondWithCmd("Only the owner can manage the whitelist.", command) return true end
        local tn = args[1]
        if not tn then respondWithCmd("Usage: .unwhitelist <player>", command) return true end
        local t = findPlayer(tn)
        if not t then respondWithCmd("Player not found.", command) return true end
        if t.Name == masterUsername then respondWithCmd("Cannot unwhitelist owner.", command) return true end
        for i, n in ipairs(whitelist) do
            if n == t.Name then
                table.remove(whitelist, i)
                rebuildWhitelistSet()
                respondWithCmd(t.Name .. " has been unwhitelisted.", command)
                return true
            end
        end
        respondWithCmd(t.Name .. " is not whitelisted.", command)
    end
    return true
end

-- ============ EXPORTS ============
getgenv().ByfronControl = {
    runCommand   = runCommand,
    sendChat     = sendChat,
    cmdPrefix    = cmdPrefix,
    index        = index,
    isOwner      = isOwner,
    userName     = userName,
    displayName  = displayName,
    active       = true,
    commandToken = GENV and GENV.commandToken or nil,
}

-- ============ SUPABASE POLLER ============
do
    local SB_URL  = "https://wawgyvneofhaqeqeunht.supabase.co"
    local SB_KEY  = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Indhd2d5dm5lb2ZoYXFlcWV1bmh0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk0OTYyNjEsImV4cCI6MjEwNTA3MjI2MX0.JtMFa1oVMR5qTewrrmLc5OlH2DIv9tiyzb1yaGUOtUc"
    local SB_TOKEN = GENV and GENV.commandToken or nil
    local POLL_MS  = 500
    local CACHE_FILE = "byfron_lastcmd_" .. tostring(index or 0) .. ".txt"

    local function httpGet(url, headers)
        local req = (syn and syn.request) or (http and http.request) or http_request or request
        if not req then return nil end
        local ok, resp = pcall(req, { Url = url, Method = "GET", Headers = headers })
        if not ok then return nil end
        return resp
    end
    local function loadLastId()
        if isfile and isfile(CACHE_FILE) then
            local ok, content = pcall(readfile, CACHE_FILE)
            if ok and content then
                local n = tonumber(content)
                if n then return n end
            end
        end
        return nil
    end
    local function saveLastId(id)
        if writefile then pcall(writefile, CACHE_FILE, tostring(id)) end
    end
    local function fetchMaxId()
        local resp = httpGet(SB_URL .. "/rest/v1/commands?select=id&order=id.desc&limit=1", {
            ["apikey"]        = SB_KEY,
            ["Authorization"] = "Bearer " .. SB_KEY,
        })
        if resp and resp.Body then
            local ok, data = pcall(function() return HttpService:JSONDecode(resp.Body) end)
            if ok and type(data) == "table" and #data > 0 and type(data[1].id) == "number" then
                return data[1].id
            end
        end
        return 0
    end

    if index and not SB_TOKEN then
        warn("[Poller] getgenv().commandToken not set — poller disabled.")
    end

    if index and SB_TOKEN then
        _G.__ByfronSupabasePoller = true
        task.spawn(function()
            local lastSeenId = loadLastId()
            local maxId = fetchMaxId() or 0
            if lastSeenId == nil or lastSeenId > maxId then
                lastSeenId = maxId
                saveLastId(lastSeenId)
            end

            while _G.ByfronAltActive and _G.__ByfronSupabasePoller do
                pcall(function()
                    local url = SB_URL .. "/rest/v1/commands?select=id,cmd,token&id=gt."
                                .. lastSeenId .. "&order=id.asc"
                    local resp = httpGet(url, {
                        ["apikey"]        = SB_KEY,
                        ["Authorization"] = "Bearer " .. SB_KEY,
                    })

                    if resp and resp.Body and resp.Body ~= "" then
                        local ok, data = pcall(function()
                            return HttpService:JSONDecode(resp.Body)
                        end)
                        if ok and type(data) == "table" then
                            local dirty = false
                            for _, record in ipairs(data) do
                                if type(record.id) == "number" then
                                    lastSeenId = record.id
                                    dirty = true
                                end
                                if record.token == SB_TOKEN and type(record.cmd) == "string" then
                                    local ownerPlayer = Players:FindFirstChild(masterUsername)
                                    pcall(runCommand, ownerPlayer or player, true,
                                          cmdPrefix .. record.cmd)
                                end
                            end
                            if dirty then saveLastId(lastSeenId) end
                        end
                    end
                end)
                task.wait(POLL_MS / 1000)
            end
        end)
    end
end

-- ============ CHAT LISTENER ============
local function connectChatListener()
    local general = TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXGeneral")
    _G.__ByfronChatListener = general.MessageReceived:Connect(function(message)
        pcall(function()
            if not _G.ByfronAltActive then return end
            if not message.TextSource then return end
            if isDuplicate(message) then return end
            local sp = Players:GetPlayerByUserId(message.TextSource.UserId)
            if not sp then return end
            if not index then return end
            if handleMilitaryPhrase(sp, message.Text) then return end
            if not isWhitelisted(sp) then return end
            runCommand(sp, sp.Name == masterUsername, message.Text)
        end)
    end)
end
pcall(connectChatListener)

-- ============ DEATH / RESPAWN WATCHER ============
local function onBotDeath()
    if bools.spin then
        bools.spin = false
        if S.spinMover then S.spinMover:Destroy() S.spinMover = nil end
    end
    if bools.dropkick and stopDropkick then pcall(stopDropkick) end
    if bools.fling and stopFling then pcall(stopFling) end
    if bools.nuke and stopNuke then pcall(stopNuke) end
    if S.emoteTrack and stopCurrentEmote then pcall(stopCurrentEmote) end
end

local function watchDeath(char)
    if not char then return end
    local h = char:FindFirstChildWhichIsA("Humanoid")
    if not h then h = char:WaitForChild("Humanoid", 5) end
    if h then
        h.Died:Connect(onBotDeath)
    end
end

if player.Character then watchDeath(player.Character) end
player.CharacterAdded:Connect(function(char)
    watchDeath(char)
    task.wait(0.5)
    resetCharacterPhysics()
end)

if printHelp then
    print("╔═══════════════════════════════════════════════════════════╗")
    print("║        Byfron Alt Control V4 - Loaded Successfully       ║")
    print("║     Created by Byfron Development                        ║")
    print("╚═══════════════════════════════════════════════════════════╝")
    print("  Military Drill Phrases (owner only, no prefix):")
    print("    SQUAD, ATTENTION!        SQUAD, HALT!      GET DOWN!")
    print("    SQUAD, PRESENT ARMS!     SQUAD, ORDER ARMS!")
    print("    SQUAD, FORWARD QUICK MARCH!")
    print("    SQUAD, RIGHT TURN!       SQUAD, LEFT TURN!     SQUAD, ABOUT TURN!")
    print("    SQUAD, RIGHT INCLINE!    SQUAD, LEFT INCLINE!")
    print("    SQUAD, CENTER FACE!")
    print("    SQUAD, ATTACK <name>!    SQUAD, PROTECT <name>!")
    print("  Commands (prefix: " .. cmdPrefix .. "):")
    print("  .status .stop .fix .credits .follow .unfollow .goto .tower .untower")
    print("  .align .s .bring .summon .sum .stalk .unstalk .orbit .orbit2 .unorbit")
    print("  .fling(.f) .unfling .dropkick(.d) .antifling [true/false] .unantifling")
    print("  .nuke(.n) .unnuke .announce [true/false]")
    print("  .headsit .unheadsit .lift .freezelift .unlift .elevator")
    print("  .emote1 .emote2 .emote3 .guard(.g)(.protect) .unguard")
    print("  .spin .unspin .ws .dance .undance .say .hover(.h) .unhover")
    print("  .antiafk .rejoin .whitelist(.w) .unwhitelist")
    print("  UI enabled on bots (polling)")
    print("════════════════════════════════════════════════════════════")
end