local _, addon = ...
local stormstrike = 17364
local whiteBoltColor = { 1, 1, 1 }

local function CreateLightningLines(glow, color)
    local lines = {}
    for index = 1, 4 do
        local line = glow:CreateLine(nil, "OVERLAY", nil, 7)
        line:SetThickness(4)
        local segmentColor = index % 2 == 1 and color or whiteBoltColor
        line:SetColorTexture(segmentColor[1], segmentColor[2], segmentColor[3], 1)
        lines[index] = line
    end
    return lines
end

local function EdgePoint(progress, offset, width, height)
    local edge = progress % 4
    if edge < 1 then return edge * width, height + offset end
    if edge < 2 then return width + offset, (2 - edge) * height end
    if edge < 3 then return (3 - edge) * width, -offset end
    return -offset, (edge - 3) * height
end

local lightningBolt, maelstromAura = 403, 408505
local maelstromAuraIDs = { [maelstromAura] = true, [408498] = true, [53817] = true, [344179] = true }
local maelstromGlowColor = { 1, 0.77, 0.20 }
local maelstromBoltColor = { 1, 0.94, 0.47 }

local function CreateProcIndicator(parent, motionHost, opacityHost, glowColor, boltColor, CreateButtonHighlight)
    local glow = CreateButtonHighlight(parent, glowColor)
    local fadeTarget = opacityHost or glow
    -- Aura-owned lines inherit the stack gate. Their anchors belong to a
    -- sibling of the aura container, so playback edits no restricted frames.
    local driver = CreateFrame("Frame", nil, motionHost)
    driver:SetAllPoints(motionHost)
    driver:Hide()
    local points = {}
    for index = 1, 5 do
        points[index] = driver:CreateTexture()
        points[index]:SetSize(1, 1)
    end
    local elapsed = 0
    local function MovePoints(self, delta)
        elapsed = elapsed + delta
        local width, height = self:GetSize()
        local progress = (elapsed % 0.65) / 0.65 * 4
        for index, point in ipairs(points) do
            local x, y = EdgePoint(progress + (index - 1) * 0.20,
                index % 2 == 0 and 3.75 or -5.25, width, height)
            point:SetPoint("CENTER", self, "BOTTOMLEFT", x, y)
        end
        fadeTarget:SetAlpha(1 - math.min(elapsed / 0.65, 1) * 0.45)
    end
    MovePoints(driver, 0)
    for index, line in ipairs(CreateLightningLines(glow, boltColor)) do
        line:SetStartPoint("CENTER", points[index])
        line:SetEndPoint("CENTER", points[index + 1])
    end
    driver:SetScript("OnShow", function(self)
        elapsed = 0
        MovePoints(self, 0)
    end)
    driver:SetScript("OnUpdate", MovePoints)
    return glow, driver
end

local function ConfigureMaelstromGlow(host, CreateButtonHighlight)
    local content = CreateFrame("Frame", nil, host)
    content:SetAllPoints(host)
    content:SetAlpha(0)
    local opacityHost = CreateFrame("Frame", nil, content)
    opacityHost:SetAllPoints(content)
    local container = CreateFrame("AuraContainer", nil, opacityHost, "CustomAuraContainerTemplate")
    container:SetAllPoints(opacityHost)
    container:SetUnit("player")
    host.maelstromStatus = "registering"
    container:AddAuraSlot("maelstrom", "HELPFUL", {
        candidateFilters = { includeSpellIDs = maelstromAuraIDs },
        initializeFrame = function(frame)
            if frame:IsForbidden() then
                host.maelstromStatus = "aura frame forbidden at initialization"
                return
            end
            frame:ClearAllPoints()
            frame:SetAllPoints(container)
            frame:SetFrameLevel(host:GetFrameLevel() + 1)
            pcall(frame.SetMouseClickEnabled, frame, false)
            pcall(frame.EnableMouseMotion, frame, false)
            local fill = CreateFrame("StatusBar", nil, frame)
            fill:SetAllPoints(frame)
            fill:SetFrameLevel(frame:GetFrameLevel() + 1)
            fill:SetStatusBarTexture([[Interface\Buttons\WHITE8X8]])
            fill:SetStatusBarColor(0, 0, 0, 0)
            -- The native threshold controls visibility. Our art is a child of
            -- the bar so it inherits that visibility independently of the fill.
            local interpolation = Enum and Enum.StatusBarInterpolation
            frame:SetApplicationBar(fill, {
                minApplications = 5,
                maxApplications = 5,
                interpolation = interpolation and interpolation.Immediate,
            })
            local ok, glow, driver = pcall(CreateProcIndicator, fill, host, opacityHost,
                maelstromGlowColor, maelstromBoltColor, CreateButtonHighlight)
            if ok then
                glow:Show()
                host.maelstromStatus = "five-stack bar initialized"
                host.maelstromBoltDriver = driver
                driver:SetShown(host.showMaelstromNative == true)
            else
                CreateButtonHighlight(fill, maelstromGlowColor):Show()
                host.maelstromStatus = "five-stack bar initialized, bolt setup failed: " .. tostring(glow)
            end
        end,
    })
    if host.maelstromStatus == "registering" then
        host.maelstromStatus = "aura slot registered, waiting for its frame"
    end
    return content
end

function addon.StartSpellProcs(Readable, CreateButtonHighlight, CreateDetachedAuraHost, ReadAuraAPI)
    local procs = {
        [stormstrike] = { slots = {}, visuals = {}, glowColor = { 0.53, 0.83, 1 }, boltColor = { 0.86, 0.97, 1 } },
        [lightningBolt] = { slots = {}, visuals = {}, glowColor = maelstromGlowColor, boltColor = maelstromBoltColor },
    }
    local cooldownEnd, castWindowEnd, resetTimer
    local maelstromStacks

    local function PaintGlow(art, button, proc, show)
        local visual = proc.visuals[art]
        if show and not visual then
            local glow, driver = CreateProcIndicator(button, button, nil,
                proc.glowColor, proc.boltColor, CreateButtonHighlight)
            visual = { glow = glow, driver = driver }
            proc.visuals[art] = visual
        end
        if not visual then return end
        local glow = visual.glow
        if show then
            glow:SetFrameStrata(button:GetFrameStrata())
            glow:SetFrameLevel(art.gcd:GetFrameLevel() + 8)
        end
        glow:SetShown(show)
        visual.driver:SetShown(show)
    end

    function addon.PositionMaelstromGlow(art)
        local button = procs[lightningBolt].slots[art]
        local host = art.maelstromGlow
        if not button or not host then return end
        local x, y = art.icon:GetCenter()
        local width, height = art.icon:GetSize()
        if not (Readable(x) and Readable(y) and Readable(width) and Readable(height)
            and x and y and width and height and width > 0 and height > 0) then
            return host.maelstromPositioned
        end
        local scale = button:GetEffectiveScale() / UIParent:GetEffectiveScale()
        host:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x * scale, y * scale)
        host:SetSize(width * scale, height * scale)
        host:SetFrameStrata(button:GetFrameStrata())
        host:SetFrameLevel(art.gcd:GetFrameLevel() + 8)
        host.maelstromPositioned = true
        return host.maelstromPositioned
    end

    local function PaintMaelstrom(art, button, eligible)
        local inCombat = InCombatLockdown()
        if art.maelstromContent then
            local showNative = eligible and inCombat and maelstromStacks == nil
            art.maelstromGlow.showMaelstromNative = showNative
            art.maelstromContent:SetAlpha(showNative and 1 or 0)
            local driver = art.maelstromGlow.maelstromBoltDriver
            if driver then driver:SetShown(showNative) end
        end
        PaintGlow(art, button, procs[lightningBolt], eligible and maelstromStacks ~= nil and maelstromStacks >= 5)
    end

    function addon.PaintButtonProc(art, button, baseSpell, eligible, state)
        local proc = procs[baseSpell]
        if not proc then return end
        proc.slots[art] = eligible and button or nil
        local inCombat = InCombatLockdown()
        if baseSpell == lightningBolt then
            if state and not art.maelstromGlow and not inCombat then
                if not C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
                    C_AddOns.LoadAddOn("Blizzard_AuraContainer")
                end
                if C_AddOns.IsAddOnLoaded("Blizzard_AuraContainer") then
                    art.maelstromGlow = CreateDetachedAuraHost()
                    if eligible then addon.PositionMaelstromGlow(art) end
                    local ok, content = pcall(ConfigureMaelstromGlow, art.maelstromGlow, CreateButtonHighlight)
                    if ok then
                        art.maelstromContent = content
                    else
                        art.maelstromGlow.maelstromStatus = "setup failed: " .. tostring(content)
                    end
                end
            end
            local host = art.maelstromGlow
            if host and art.maelstromContent then
                if eligible then host.auraState = state end
                local positioned = eligible and addon.PositionMaelstromGlow(art)
                -- Leave the native container running while the button is present.
                host:SetShown(positioned == true)
            end
            PaintMaelstrom(art, button, eligible)
        else
            PaintGlow(art, button, proc, eligible and proc.active == true)
        end
    end

    function addon.ReportMaelstromGlow()
        local found
        for art in pairs(procs[lightningBolt].slots) do
            found = true
            local host = art.maelstromGlow
            print("Maelstrom glow: " .. (host and host.maelstromStatus or "native host missing")
                .. (host and host.maelstromPositioned and ", positioned" or ", waiting for position")
                .. (host and host:IsShown() and ", shown" or ", hidden")
                .. ", stacks: " .. (maelstromStacks or "unavailable"))
        end
        if not found then print("Maelstrom glow: no eligible Totem Buttons Lightning Bolt slots") end
    end

    local function SetProcActive(spell, active)
        local proc = procs[spell]
        if proc.active == active then return end
        proc.active = active
        for art, button in pairs(proc.slots) do
            PaintGlow(art, button, proc, active)
        end
    end

    local function RefreshMaelstrom()
        local api = C_UnitAuras
        local aura
        if api then
            aura = ReadAuraAPI(api.GetPlayerAuraBySpellID, maelstromAura)
            if not Readable(aura) or not aura then
                aura = ReadAuraAPI(api.GetAuraDataBySpellName, "player", C_Spell.GetSpellName(maelstromAura), "HELPFUL")
            end
        end
        local stacks
        if Readable(aura) and aura then stacks = aura.applications end
        maelstromStacks = Readable(stacks) and type(stacks) == "number" and stacks or nil
        for art, button in pairs(procs[lightningBolt].slots) do
            PaintMaelstrom(art, button, true)
        end
    end

    local function ClearReset()
        if not resetTimer then return end
        resetTimer:Cancel()
        resetTimer = nil
        SetProcActive(stormstrike, false)
    end

    local function ShowReset()
        cooldownEnd, castWindowEnd = nil, nil
        if resetTimer then return end
        resetTimer = C_Timer.NewTimer(5, ClearReset)
        SetProcActive(stormstrike, true)
    end

    local function CheckCooldown(fromCooldownEvent)
        local now = GetTime()
        local remaining
        -- Ignore the GCD so an early reset can still be seen during it.
        local timer = C_Spell.GetSpellCooldownDuration and C_Spell.GetSpellCooldownDuration(stormstrike, true)
        if Readable(timer) and timer and timer.GetRemainingDuration then
            local value = timer:GetRemainingDuration()
            if Readable(value) and type(value) == "number" then remaining = value end
        end
        local active
        if remaining == nil and Readable(timer) and timer then
            if timer.IsActive then
                local value = timer:IsActive()
                if Readable(value) then active = value end
            elseif timer.IsZero then
                local value = timer:IsZero()
                if Readable(value) and type(value) == "boolean" then active = not value end
            end
        end
        if remaining == nil then
            local info = C_Spell.GetSpellCooldown(stormstrike)
            if Readable(info) and info then
                local onGCD, running = info.isOnGCD, info.isActive
                -- Forever can hide numeric timing while leaving these flags readable.
                -- Blizzard only guarantees isOnGCD on SPELL_UPDATE_COOLDOWN.
                if fromCooldownEvent and Readable(running) and type(running) == "boolean" then
                    if not running then
                        active = false
                    elseif Readable(onGCD) and type(onGCD) == "boolean" then
                        active = not onGCD
                    end
                end
                if Readable(onGCD) and onGCD == false then
                    local start, duration, rate = info.startTime, info.duration, info.modRate
                    if Readable(start) and Readable(duration) and Readable(rate) and start and duration then
                        remaining = math.max(0, start + duration / (rate and rate > 0 and rate or 1) - now)
                    end
                end
            end
        end
        if active == true or (remaining and remaining > 0) then
            ClearReset()
            if remaining and remaining > 0 then
                cooldownEnd = now + remaining
            else
                cooldownEnd = cooldownEnd or castWindowEnd
            end
        elseif (remaining == 0 or active == false) and cooldownEnd then
            if cooldownEnd > now + 0.15 then ShowReset() end
            cooldownEnd, castWindowEnd = nil, nil
        end
    end

    local events = CreateFrame("Frame")
    events:RegisterEvent("SPELL_UPDATE_COOLDOWN")
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:RegisterEvent("PLAYER_REGEN_DISABLED")
    events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    events:RegisterUnitEvent("UNIT_AURA", "player")
    events:SetScript("OnEvent", function(_, event, first, second, third)
        if event == "UNIT_AURA" or event == "PLAYER_REGEN_DISABLED" then
            RefreshMaelstrom()
        elseif event == "SPELL_UPDATE_COOLDOWN" then
            CheckCooldown(true)
        elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
            if not Readable(third) or third ~= stormstrike then return end
            ClearReset()
            cooldownEnd = nil
            local base = GetSpellBaseCooldown and GetSpellBaseCooldown(stormstrike)
            local seconds = Readable(base) and type(base) == "number" and base > 0 and base / 1000 or 8
            castWindowEnd = GetTime() + seconds
            C_Timer.After(0, CheckCooldown)
        elseif event == "PLAYER_ENTERING_WORLD" then
            RefreshMaelstrom()
            cooldownEnd, castWindowEnd = nil, nil
            ClearReset()
        else
            RefreshMaelstrom()
            cooldownEnd, castWindowEnd = nil, nil
        end
    end)
end
