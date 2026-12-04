local _, addon = ...
local stormstrike = 17364

local function AnimateLightning(glow)
    local lines = {}
    for index = 1, 4 do
        local line = glow:CreateLine(nil, "OVERLAY", nil, 7)
        line:SetThickness(4)
        line:SetColorTexture(0.86, 0.97, 1, 1)
        lines[index] = line
    end

    local function EdgePoint(progress, offset, width, height)
        local edge = progress % 4
        if edge < 1 then return edge * width, height + offset end
        if edge < 2 then return width + offset, (2 - edge) * height end
        if edge < 3 then return (3 - edge) * width, -offset end
        return -offset, (edge - 3) * height
    end

    local elapsed = 0
    local function Update(self, delta)
        elapsed = elapsed + delta
        local width, height = self:GetSize()
        local progress = elapsed / 0.65 * 4
        local x, y = EdgePoint(progress, -5.25, width, height)
        for index, line in ipairs(lines) do
            local nextX, nextY = EdgePoint(progress + index * 0.20,
                index % 2 == 1 and 3.75 or -5.25, width, height)
            line:SetStartPoint("BOTTOMLEFT", self, x, y)
            line:SetEndPoint("BOTTOMLEFT", self, nextX, nextY)
            x, y = nextX, nextY
        end
        self:SetAlpha(1 - math.min(elapsed / 0.65, 1) * 0.45)
    end
    glow:SetScript("OnShow", function(self)
        elapsed = 0
        Update(self, 0)
        self:SetScript("OnUpdate", Update)
    end)
    glow:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
end

function addon.StartStormstrikeReset(Readable, CreateButtonHighlight)
    local slots = {}
    local cooldownEnd, castWindowEnd, resetTimer

    function addon.PaintStormstrikeReset(art, button, eligible)
        slots[art] = eligible and button or nil
        local glow = art.stormstrikeResetGlow
        local show = eligible and resetTimer ~= nil
        if show and not glow then
            glow = CreateButtonHighlight(button, { 0.53, 0.83, 1 })
            AnimateLightning(glow)
            art.stormstrikeResetGlow = glow
        end
        if glow then
            if show then
                glow:SetFrameStrata(button:GetFrameStrata())
                glow:SetFrameLevel(art.gcd:GetFrameLevel() + 8)
            end
            glow:SetShown(show)
        end
    end

    local function ClearReset()
        if not resetTimer then return end
        resetTimer:Cancel()
        resetTimer = nil
        for art in pairs(slots) do
            if art.stormstrikeResetGlow then art.stormstrikeResetGlow:Hide() end
        end
    end

    local function ShowReset()
        cooldownEnd, castWindowEnd = nil, nil
        if resetTimer then return end
        resetTimer = C_Timer.NewTimer(5, ClearReset)
        for art, button in pairs(slots) do
            addon.PaintStormstrikeReset(art, button, true)
        end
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
    events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    events:SetScript("OnEvent", function(_, event, first, second, third)
        if event == "SPELL_UPDATE_COOLDOWN" then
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
            cooldownEnd, castWindowEnd = nil, nil
            ClearReset()
        else
            cooldownEnd, castWindowEnd = nil, nil
        end
    end)
end
