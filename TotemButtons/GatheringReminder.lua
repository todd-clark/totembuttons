local _, addon = ...

function addon.StartGatheringReminder()
    local _, race = UnitRace("player")
    local priority = { [2580] = 1, [2383] = 2 }
    local treasure = 2481
    local status = CreateFrame("Frame", nil, nil, "SecureHandlerBaseTemplate")
    addon.gatheringStatus = status

    function addon.RefreshGatheringReminder(repaint)
        if InCombatLockdown() then return end
        local spell
        if TotemButtonsDB and TotemButtonsDB.showGatheringTrackingOnButtons ~= false then
            local gatheringActive, treasureActive
            for index = 1, C_Minimap.GetNumTrackingTypes() do
                local info = C_Minimap.GetTrackingInfo(index)
                local id = info and info.spellID
                local active = info and info.active
                if issecretvalue and (issecretvalue(id) or issecretvalue(active)) then
                    if issecretvalue(active) or active then
                        gatheringActive, treasureActive = true, true
                        break
                    end
                elseif id == treasure then
                    treasureActive = active
                elseif priority[id] then
                    if active then gatheringActive = true end
                    if not spell or priority[id] < priority[spell] then spell = id end
                end
            end
            if gatheringActive then spell = nil end
            if not spell and race == "Dwarf" and not treasureActive
                and C_SpellBook.IsSpellKnown(treasure) then
                spell = treasure
            end
        end
        if status:GetAttribute("spell") ~= spell then
            status:SetAttribute("spell", spell)
            repaint = true
        end
        if repaint then addon.OnGatheringReminderChanged() end
    end

    status:RegisterEvent("PLAYER_ENTERING_WORLD")
    status:RegisterEvent("PLAYER_REGEN_DISABLED")
    status:RegisterEvent("PLAYER_REGEN_ENABLED")
    status:RegisterEvent("SPELLS_CHANGED")
    status:RegisterEvent("MINIMAP_UPDATE_TRACKING")
    status:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_REGEN_DISABLED" then
            addon.gatheringInCombat = true
            if status:GetAttribute("spell") then addon.OnGatheringReminderChanged() end
        elseif event == "PLAYER_REGEN_ENABLED" then
            addon.gatheringInCombat = false
            addon.RefreshGatheringReminder(status:GetAttribute("spell") ~= nil)
        else
            addon.RefreshGatheringReminder()
        end
    end)
end
