local function read(path)
    local file = assert(io.open(path, "rb"))
    local content = file:read("*a")
    file:close()
    return content
end

local folder = "TotemButtons/"
local toc = read(folder .. "TotemButtons.toc")
local version = assert(toc:match("## Version: ([%d.]+)"))
assert(read("CHANGELOG.md"):find("## " .. version .. "\n", 1, true), "Missing release notes")
local sources = {}
local main
for filename in toc:gmatch("[^\r\n]+") do
    if filename:match("^%w+%.lua$") then
        assert(not main, "Entry point must load after its modules")
        local path = folder .. filename
        sources[#sources + 1] = { path = path, chunk = assert(loadfile(path)) }
        local source = read(path)
        -- Texture paths may also use long strings. Only compile the remaining code snippets.
        source = source:gsub("SetTexture%(%[%[.-%]%]%)", "")
        for snippet in source:gmatch("%[%[(.-)%]%]") do
            assert(loadstring(snippet, path .. " (secure snippet)"))
        end
        if filename == "TotemButtons.lua" then main = source end
    end
end
assert(main and #sources == 6, "Incomplete addon load list")

local addon = {}
for index = 1, #sources - 1 do sources[index].chunk("TotemButtons", addon) end
assert(addon.BuildSettings and addon.CreateCrossbar)
assert(addon.StartGatheringReminder and addon.StartSpellProcs)
assert(addon.WithFlyoutModifier("ALT-1", "CTRL") == "ALT-CTRL-1")
assert(addon.WithFlyoutModifier("CTRL-1", "CTRL") == nil)
assert(addon.WithFlyoutModifier("PAD1", "SHIFT") == nil)
assert(addon.WithFlyoutModifier("-", "SHIFT") == "SHIFT--")
assert(addon.CanBindFlyout("NONE", "", "ours"))
assert(addon.CanBindFlyout("", "ours", "ours"))
assert(not addon.CanBindFlyout("ACTIONBUTTON1", "", "ours"))
assert(not addon.CanBindFlyout("", "another addon", "ours"))

local old = { shiftFlyouts = true }
addon.MigrateHoverModifier(old)
assert(old.requireHoverModifier == true and old.shiftFlyouts == nil)
local explicit = { requireHoverModifier = false, shiftFlyouts = true }
addon.MigrateHoverModifier(explicit)
assert(explicit.requireHoverModifier == false and explicit.shiftFlyouts == nil)

-- Exercise the actual settings pickup path while a bar owns the hidden label.
do
    local function helper(name)
        return assert(main:match("local function " .. name .. "%b().-\nend"))
    end
    local run = assert(loadstring(table.concat({
        helper("HideMacroLabel"), helper("RestoreMacroLabel"), helper("ButtonMacroBody"),
        helper("NormalizeMacroBody"), helper("PickUpButton"),
        helper("MacroButtonKey"),
        "return HideMacroLabel, RestoreMacroLabel, PickUpButton, MacroButtonKey",
    }, "\n")))
    local picked, created, body
    local env = setmetatable({
        Readable = function() return true end,
        InCombatLockdown = function() return false end,
        GetCursorInfo = function() end,
        ScanButtonMacros = function() return {}, {} end,
        addon = { IsGamepadUIEnabled = function() return false end },
        TotemButtonsDB = {},
        CreateMacro = function(name, _, text) created, body = name, text return 121 end,
        GetMacroBody = function() return body end,
        PickupMacro = function(id) picked = id end,
    }, { __index = _G })
    setfenv(run, env)
    local hide, restore, pickup, marker = run()
    assert(marker(nil) == nil and marker("/cast Foo") == nil)
    assert(marker("# ElementTotemButtons:fire\r\n") == "fire")
    local slotEvent = assert(main:match('if event == "ACTIONBAR_SLOT_CHANGED".-elseif event == "UNIT_SPELLCAST_SUCCEEDED"'))
    assert(slotEvent:find("MacroButtonKey(", 1, true) and not slotEvent:find("MacroButton(", 1, true))
    local definitions = assert(main:match("local paladinSeals = .-local elements = .-or {}"))
    local count = 0
    for _, class in ipairs({"PALADIN", "SHAMAN", "WARRIOR"}) do
        local loadButtons = assert(loadstring(definitions .. "\nreturn elements"))
        setfenv(loadButtons, { class = class, isShaman = class == "SHAMAN", isPaladin = class == "PALADIN" })
        for _, state in ipairs(loadButtons()) do
            count = count + 1
            local key = state.key
            local label = { alpha = 0.8, GetAlpha = function(self) return self.alpha end,
                SetAlpha = function(self, value) self.alpha = value end }
            state.host = { Name = label, GetName = function() end }
            hide(state)
            assert(label.alpha == 0)
            for _, copy in ipairs({false, true}) do
                picked, state.onBar = nil, copy
                pickup(state, false)
                local base = key == "lightningbolt" and "Bolt" or state.label
                assert(picked == 121 and created == "TB " .. base .. (copy and " 2" or ""))
                assert(#created <= 16 and marker(body) == key .. (copy and "-2" or ""))
            end
            restore(state)
            assert(label.alpha == 0.8)
        end
    end
    assert(count == 15)
end

local selectSource = assert(main:match('SetAttribute%("selectSpell", %[%[(.-)%]%]'))
local confirmSource = assert(main:match('SetAttribute%("confirmChoice", %[%[(.-)%]%]'))
local function fakeFrame()
    return {
        GetAttribute = function(self, key) return self[key] end,
        SetAttribute = function(self, key, value) self[key] = value end,
        GetFrameRef = function(self, key) return self[key] end,
    }
end
local flyout = fakeFrame()
flyout.button, flyout.keyButton = fakeFrame(), fakeFrame()
local function secureSnippet(source)
    return setfenv(assert(loadstring(source)), { self = flyout })
end
local selectSpell = secureSnippet(selectSource)
local confirmChoice = secureSnippet(confirmSource)
local updateJudgement = secureSnippet(assert(main:match('SetAttribute%("updateJudgement", %[%[(.-)%]%]')))
local attributes = { selectSpell = selectSpell, updateJudgement = updateJudgement }
function flyout:RunAttribute(attribute, ...)
    return assert(attributes[attribute])(...)
end
function flyout:CallMethod(method, spell)
    assert(method == "SaveFlyoutSelection")
    self.savedSelection = spell
end
function flyout:Hide()
    self.hidden = true
end
flyout.choice1 = fakeFrame()
selectSpell(3599)
assert(flyout.button.spell1 == 3599 and flyout.keyButton.spell == 3599)
selectSpell(nil)
assert(flyout.button.spell1 == 3599 and flyout.keyButton.spell == 3599 and flyout.savedSelection == nil)
flyout.choice1.totemSpell = 3599
confirmChoice(1)
assert(flyout.savedSelection == 3599 and flyout.hidden)
flyout.isJudgementPicker = true
flyout.judgementSpell = 20271
flyout["sealName-20154"] = "Seal of Righteousness"
flyout["sealName-20164"] = "Seal of Justice"
local function checkJudgementSpell(spell)
    assert(flyout.button.spell1 == spell and flyout.keyButton.spell == spell)
end
flyout["state-judgementcombat"] = "peace"
flyout.activeSeal = false
flyout.choice1.totemSpell = 20154
confirmChoice(1)
assert(flyout.selectedSeal == 20154 and flyout.savedSelection == 20154)
checkJudgementSpell(20154)
flyout.activeSeal = "Seal of Righteousness"
updateJudgement("peace")
checkJudgementSpell(20271)
flyout["state-judgementcombat"] = "fighting"
selectSpell(20164)
assert(flyout.selectedSeal == 20164 and flyout.savedSelection == 20154)
flyout.choice1.totemSpell = 20164
confirmChoice(1)
assert(flyout.selectedSeal == 20164 and flyout.savedSelection == 20164)
checkJudgementSpell(20271)
updateJudgement("peace")
checkJudgementSpell(20164)
flyout.activeSeal = "Seal of Justice"
updateJudgement("peace")
checkJudgementSpell(20271)
local crossbar = read(folder .. "Crossbar.lua")
local beforeClick = assert(loadstring(assert(crossbar:match("local beforeClick = %[%[(.-)%]%]"))))
local afterClick = assert(loadstring(assert(crossbar:match("local afterClick = %[%[(.-)%]%]"))))
local slot, owner, sentry = fakeFrame(), fakeFrame(), fakeFrame()
slot.tbPhysicalButton, slot.useOnKeyDown = 1, true
flyout.castOwner = owner
flyout.keyButton["*spell-sentryview"] = "Sentry Totem"
owner.RunAttribute = function(_, method)
    if method == "resolveGatheringSpell" then return owner.gatheringSpell end
    assert(method == "resolveMouseoverUnit")
    return "mouseover"
end
owner.GetFrameRef = function(_, key)
    error("Normal controller casting must not look up the Sentry status: " .. key)
end
local env = { self = slot, pending = {}, pressed = {}, ticks = {} }
setfenv(beforeClick, env)
setfenv(afterClick, env)
local function release(spell, held, expectedAction, expectedSpell)
    flyout.keyButton.spell = spell
    env.pending[1], env.pressed[1], env.ticks[1] = flyout, slot, held
    local action, cleanup = beforeClick()
    assert(action == expectedAction and cleanup == true and slot.useOnKeyDown == false)
    assert(slot["*spell-" .. expectedAction] == expectedSpell)
    afterClick()
    assert(slot.useOnKeyDown == true and slot["*spell-" .. expectedAction] == nil)
end
release(3599, 0, "TotemButtonsRelease", 3599)
owner.gatheringSpell = 2580
release(3599, 0, "TotemButtonsRelease", 2580)
flyout.keyButton.spell2 = 8190
flyout.CallMethod = function() end
release(1535, "alternate", "TotemButtonsRelease", 8190)
owner.gatheringSpell = nil
local stormstrikeMacro = "/startattack [harm,nodead]\n/cast Stormstrike"
flyout.keyButton.spell, flyout.keyButton.stormstrikeMacro = 17364, stormstrikeMacro
env.pending[1], env.pressed[1], env.ticks[1] = flyout, slot, 0
local action, cleanup = beforeClick()
assert(action == "TotemButtonsStormstrike" and cleanup == true)
assert(slot["*macrotext-TotemButtonsStormstrike"] == stormstrikeMacro)
afterClick()
assert(slot["*macrotext-TotemButtonsStormstrike"] == nil and slot.useOnKeyDown == true)
flyout.keyButton.stormstrikeMacro = nil
owner.GetFrameRef = function() return sentry end
sentry["state-sentrycombat"], sentry.sentryActive = "peace", true
release(6495, 0, "TotemButtonsSentryView", "Sentry Totem")
sentry["state-sentrycombat"] = "combat"
release(6495, 0, "TotemButtonsRelease", 6495)
sentry["state-sentrycombat"], sentry.sentryActive = "peace", false
release(6495, 0, "TotemButtonsRelease", 6495)

print("Totem Buttons checks passed")
