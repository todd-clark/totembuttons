# Changelog

## 0.2.93

- Check macro markers without creating protected buttons during slot changes. Refresh copies after combat on regular bars and the crossbar.

## 0.2.92

- Fix clicking and dragging additional buttons from settings when a bar label is hidden. Keep Lightning Bolt’s short macro name separate from the label widget.

## 0.2.91

- Share resource tint and mana-cost fallback across all buttons and both bar types.
- Use the displayed spell for resource checks, including alternate Magma Totem, and refresh when spell usability changes.

## 0.2.90

- Apply the shared low-mana fallbacks to the Paladin seal picker, including when a seal is active.

## 0.2.89

- Restore motion on both proc bolts after verifying their alternating colors.

## 0.2.88

- Temporarily freeze both proc bolts along the top edge for segment color inspection.

## 0.2.87

- Alternate colored and white segments in the Stormstrike and Maelstrom lightning bolts.

## 0.2.86

- Share the same proc indicator renderer between Stormstrike and Maelstrom Weapon.

## 0.2.85

- Move the combat Maelstrom bolt from an addon-owned frame while Blizzard controls its five-stack visibility.

## 0.2.84

- Animate the combat Maelstrom bolt with a native looping path while retaining the five-stack glow.

## 0.2.83

- Restore the static yellow Maelstrom glow for the native combat display.

## 0.2.82

- Attach the animated yellow lightning to the native five-stack Maelstrom glow.

## 0.2.81

- Use the native five-stack bar to show the existing yellow Maelstrom artwork.

## 0.2.80

- Use readable Maelstrom Weapon counts in combat and keep the native glow as a fallback.

## 0.2.79

- Keep the native Maelstrom aura display active before combat and retain the last readable button position.
- Add `/totembuttons maelstrom` to report native glow setup and visibility.

## 0.2.78

- Give the Maelstrom Weapon indicator a golden-yellow glow.

## 0.2.77

- Use Blizzard’s native five-stack aura display to glow on Lightning Bolt in combat.

## 0.2.76

- Follow Blizzard’s Lightning Bolt proc overlay when combat hides the Maelstrom Weapon stack count.

## 0.2.75

- Use a shorter macro name for the Lightning Bolt button so it can be placed on the action bar.

## 0.2.74

- Add a Lightning Bolt button that shares Stormstrike’s animated proc indicator and lights up at five Maelstrom Weapon stacks.

## 0.2.73

- Calculate spell and global cooldown swipe bounds once per layout pass for each slot.

## 0.2.72

- Fit the left edge of the rounded square swipe to the visible icon opening.

## 0.2.71

- Fit the padded rounded swipe to the square slot by expanding it evenly from the native cooldown center.

## 0.2.70

- Restore Blizzard’s rounded square swipe artwork for comparison at the existing bounds and draw order.

## 0.2.69

- Restore cooldown draw order so the Stormstrike global cooldown sweep stays visible.

## 0.2.68

- Match native frame levels for square cooldowns on buttons without separate aura overlays.

## 0.2.67

- Restore default square cooldown swipe artwork on native slot bounds.

## 0.2.66

- Use the host slot’s native square cooldown bounds on action bars and the crossbar.

## 0.2.65

- Anchor square cooldown sweeps directly to all four icon edges.

## 0.2.64

- Keep square cooldown swipes clear of the right and bottom icon borders.

## 0.2.63

- Fit the rounded-square cooldown swipe to the full icon without the previous inset.

## 0.2.62

- Round square cooldown-swipe corners with Blizzard’s shipped swipe texture.

## 0.2.61

- Match native square cooldown bounds and fit round sweeps inside the visible icon trim.

## 0.2.60

- Keep cooldown sweeps inside the action-slot border while retaining their full-size artwork.

## 0.2.59

- Draw full-size square and round cooldown sweeps using swipe art independent from the action-slot masks.

## 0.2.58

- Account for the transparent edge of Ellesmere’s round button mask in Totem Buttons cooldown sweeps.

## 0.2.57

- Match cooldown sweeps to the displayed icon on action bars and the gamepad crossbar, including active shield timers.

## 0.2.56

- Remind dwarves to enable Find Treasure even while Find Minerals or Find Herbs is active.

## 0.2.55

- Add Find Treasure to the out-of-combat tracking reminder for dwarves.

## 0.2.54

- Restore the active-effect sweep shading on regular and gamepad bars while retaining the shared sweep renderer.

## 0.2.53

- Use the same sweep direction, opacity, and styling for timed effects, spell cooldowns, and the global cooldown on regular and gamepad bars.

## 0.2.52

- Share cooldown sweep shaping across native aura, spell, and global cooldown widgets on regular and gamepad bars.

## 0.2.51

- Apply the slot shape to native aura countdown sweeps, including the Paladin seal timer on round action bars.

## 0.2.50

- Give the Judgement button Blizzard’s low-mana blue tint priority over inactive gray, with a mana cost check when spell usability is inconclusive.

## 0.2.49

- Refresh regular-bar icons, cooldowns, and native aura layers when Ellesmere action bar strata changes.

## 0.2.48

- Keep active aura artwork aligned with action bars that move during Ellesmere Advanced Fade, including the combat restore.

## 0.2.47

- Preserve saved flyout selections when spellbook refreshes temporarily use a fallback spell. Save changes on flyout confirmation across mouse, keyboard, and gamepad.

## 0.2.46

- Apply circular masks when native aura artwork is initialized so active in-range totems match the base icon.

## 0.2.45

- Match circular EllesmereUI spell icons on regular action bars, including Totem Buttons aura artwork.

## 0.2.44

- Detect Stormstrike cooldown resets in combat using the cooldown activity flags when numeric timing is restricted.

## 0.2.43

- Show Stormstrike reset lightning only after its own cooldown is confirmed to have ended early.

## 0.2.42

- Cycle the Warrior Stances button through learned stances on a normal press, with direct selection available from the flyout.

## 0.2.41

- Keep the Warrior Stances button in sync when a macro or another button changes the active stance.

## 0.2.40

- Add a Warrior Stances button with a flyout for learned stances and optional stance changes on click or gamepad confirmation, enabled by default.

## 0.2.39

- Restore the Stormstrike reset lightning on dedicated Totem Buttons slots, including the native crossbar.

## 0.2.38

- Keep the active Battle Shout aura artwork in full color in combat, including on copied buttons.

## 0.2.37

- Suppress the low-Rage tint on Battle Shout while its buff is active.

## 0.2.36

- Give the standard blue resource tint priority over inactive gray on Battle Shout and other tracked effect buttons.

## 0.2.35

- Add a Warrior Battle Shout button with rank selection, buff tracking, global cooldown, and low-rage tint.

## 0.2.34

- Use Blizzard's standard low-mana tint on all buttons, including seals shown by Judgement.

## 0.2.33

- Make the low-mana tint visibly blue when the Judgement button shows a seal.

## 0.2.32

- Hide the global cooldown sweep while the Paladin button shows Judgement.

## 0.2.31

- Shorten settings labels and move control details into hover tooltips.

## 0.2.30

- Remove the Stormstrike reset indicator and its option. Keep the dedicated Stormstrike button and autoattack.
- Clarify the gathering tracking option.

## 0.2.29

- Restore reset-only lightning on the dedicated Stormstrike button and remove the temporary readiness mode and old button scan.

## 0.2.28

- Add a dedicated Stormstrike button that starts autoattack and carries the lightning indicator on action bars and the gamepad crossbar.

## 0.2.27

- Recognize spell-backed Stormstrike macro slots and look up other macros by their action-bar name.

## 0.2.26

- Temporarily show the Stormstrike lightning whenever it is off cooldown to diagnose the action-button display.

## 0.2.25

- Show the Stormstrike reset indicator on macros that cast Stormstrike even when their resolved spell ID is unavailable.

## 0.2.24

- Detect early Stormstrike resets using cooldown activity when the client hides the remaining duration in combat.

## 0.2.23

- Draw Judgement's cooldown sweep above its colored aura artwork on action bars and the gamepad crossbar.

## 0.2.22

- Use Blizzard's aura display to restore Judgement's color when a seal is applied in combat.

## 0.2.21

- Gray out Judgement without an active seal when the Paladin gray-out option is enabled, and describe it in the option tooltip.

## 0.2.20

- Restore normal button icons on combat entry and refresh the gathering reminder when combat ends.

## 0.2.19

- Show gathering tracking on action buttons out of combat when tracking is off. Enable the option by default.

## 0.2.18

- Add a per-character gathering tracking reminder setting, off by default.

## 0.2.17

- Limit the gathering tracking reminder to Find Herbs and Find Minerals.

## 0.2.16

- Show a center-screen reminder when a known herb, mineral, or fish tracker is available and gathering tracking is off.

## 0.2.15

- Let the Judgement button apply the chosen seal out of combat while a different seal is still active.

## 0.2.14

- Retain the seal chosen from the Judgement flyout in combat and refresh the button when combat ends.

## 0.2.13

- Clarify the two-press Judgement sequence and label the Seals flyout's cast-on-selection setting.

## 0.2.12

- Restore separate presses for applying a Paladin seal and casting Judgement.

## 0.2.11

- Cast the selected Paladin seal and Judgement on the same press when starting out of combat with no active seal.

## 0.2.10

- Fix the Paladin Judgement button so selecting a seal updates its icon and cast action out of combat.

## 0.2.09

- Reduce the inward and outward reach of the Stormstrike lightning zigzag by 25%.


## 0.2.08

- Halve the number of Stormstrike lightning zigzags and restore their original depth.


## 0.2.07

- Halve the depth of the Stormstrike lightning zigzag.


## 0.2.06

- Show the low-mana tint while Lightning Shield is active, including when its native aura artwork is restricted.

## 0.2.05

- Double the length of the Stormstrike lightning bolt.


## 0.2.04

- Draw the Stormstrike lightning above slot artwork and extend its inward zigzag.


## 0.2.03

- Double the Stormstrike lightning thickness and let the bolt cross the slot edge as it circles.


## 0.2.02

- Loop the Stormstrike reset lightning for as long as the indicator is active.


## 0.2.01

- Release the current controller, flyout, and cooldown updates as 0.2.01.


## 0.1.102

- Refresh the shared GCD sample only on cooldown events and skip redundant crossbar visibility writes.

## 0.1.101

- Read the GCD from WoW Forever's reference spell so the sweep receives an active cooldown.

## 0.1.100

- Show a separate global cooldown sweep on regular and native gamepad Totem Buttons without replacing their active-effect timers.

## 0.1.99

- Scale the in-range aura artwork to match the crossbar icon when a controller layer expands in combat, preventing red edges from showing through.

## 0.1.98

- Refresh the controller grid from one slot snapshot, detach stale artwork before repainting, and refresh position changes even when button size stays the same.

## 0.1.97

- Keep in-range totem artwork aligned with the native crossbar when controller layers move in combat.

## 0.1.96

- Stop polling Blizzard-owned aura children for visibility. Their native timers update independently.

## 0.1.95

- Skip native aura buttons when WoW marks them forbidden, preventing errors during timer tracking and aura artwork updates.

## 0.1.94

- Record the first blocked native gamepad interaction call and its Lua stack each session to diagnose the loot popup.

## 0.1.93

- Remove addon registration from Blizzard's crossbar focus callbacks to reduce taint during loot transitions. Refresh the Stormstrike glow through the queued artwork updates instead.

## 0.1.92

- Defer crossbar visual updates from Blizzard focus and layout callbacks, and guard unavailable slot state during UI transitions such as looting.

## 0.1.91

- Restore the controller Sentry Totem view toggle through a dedicated secure action.

## 0.1.90

- Restore the 0.1.88 casting path after the controller Sentry Totem change caused button failures.

## 0.1.89

- Tap an active Sentry Totem on the native controller crossbar to switch views out of combat.

## 0.1.88

- Show the Stormstrike reset indicator on native gamepad crossbar buttons, including after changing layers during a reset.

## 0.1.87

- Show the Magma Totem icon when holding Fire Nova on the controller crossbar has reached the cast threshold.

## 0.1.86

- Hold and release the Fire Nova slot on the native gamepad crossbar to drop Magma Totem. A tap still casts Fire Nova.

## 0.1.85

- Reuse existing macros when placing buttons in Gamepad UI. Each crossbar slot keeps its own spell selection.

## 0.1.84

- Keep the controller totem sweep above the in-range aura art and hide the macro label while Totem Buttons owns the slot.

## 0.1.83

- Use the regular button timer, range tint, and active spell artwork on the native controller crossbar.

## 0.1.82

- Position controller flyouts above the crossbar slot captured at button-down, with a visible fallback if its coordinates are unavailable.

## 0.1.81

- Restore the visible flyout fallback for hidden or unavailable slot anchors.

## 0.1.80

- Anchor flyouts above the slot that opened them, including across controller layer visibility changes.

## 0.1.79

- Shorten the controller hold required to open a flyout.


## 0.1.78

- Open controller flyouts as soon as the hold is recognized, while the slot button is still down.

## 0.1.77

- Keep controller press and release on the native crossbar binding to avoid dropping quick taps when the key is rebound mid-press.

## 0.1.76

- Detect native gamepad UI mode and fit Totem Buttons icons to Blizzard's crossbar icon masks.

## 0.1.75

- Listen for both edges on bindable controller slots and restart hold tracking on a new press after a missed release.

## 0.1.74

- Restore the previous controller initialization and input handling after the hold timer caused macro icons to appear as question marks.

## 0.1.73

- Measure controller holds with a timed secure frame so quick taps cast and only hold-and-release opens the flyout.

## 0.1.72

- Add an Appearance checkbox to toggle the Stormstrike reset indicator. It is enabled by default.

## 0.1.71

- Native WoW Forever controller crossbar support. Tap the slot button to cast, or hold and release it to open the flyout. On Xbox-style controls, use D-pad Up/Down to browse, A to select, and B to cancel.
- Flyouts share mouse hover and wheel navigation across mouse, keyboard, and controller. Release the modifier to confirm a changed selection.
- Use the selected Modifier key with Fire Nova to drop Magma Totem. Active Sentry Totem switches views with left-click or its keybind out of combat. Right-click dismisses it.
- Consolidate settings into a single panel and update the flyout and Stormstrike highlights with a softer glow.


## 0.1.70

- Share wheel and mouse selection across flyouts and confirm hover selections when the modifier is released.

## 0.1.69

- Remove the Flyouts heading and label the dropdown Modifier key.


## 0.1.68

- Use the selected flyout modifier with Fire Nova to drop Magma Totem.
- Consolidate settings into one panel with no scrolling and shorter shortcut tips.
- Soften the rounded inner and outer glow for Stormstrike and flyout choices. Mouse-opened flyouts highlight the current choice and move the glow as you hover.


## 0.1.67

- Out of combat, left-click an active Sentry Totem or press its keybind to switch views. Right-click dismisses it.


## 0.1.66

- Add keyboard flyouts with a configurable Shift, Ctrl, or Alt modifier. Hold the modifier, open the flyout with the slot bind, scroll to a spell, and release the modifier to select it.
- Support the native Forever controller crossbar. Tap and release to cast, or hold and release to open the flyout for the slot you pressed.
- Add a Paladin Judgement slot with a seal picker for use out of combat when you have no seal active.
- Honor WoW mouseover casting for eligible spells on Totem Buttons slots.
- Show a blue-white lightning highlight on early Stormstrike resets when the client exposes an applicable signal.
- Reduce idle aura and totem polling and avoid full refreshes for unrelated action-slot changes.

## 0.1.65

- Show the Magma Totem shortcuts beside Fire Nova in the options menu.

## 0.1.64

- Ctrl plus a Fire Nova binding drops Magma Totem while the Fire Nova button is active.

## 0.1.63

- Ctrl-left-click Fire Nova to drop the highest learned rank of Magma Totem.

## 0.1.62

- Flash Stormstrike action buttons gold when the game signals a proc or a readable Stormstrike cooldown ends early.

## 0.1.61

- Draw the totem duration sweep and countdown numbers above the buff icon overlay.

## 0.1.60

- Let Blizzard display normal totem artwork over the red tint while the matching buff is active.

## 0.1.59

- Keep active totem tracking and artwork independent of the buff tint setup.

## 0.1.58

- Check totem buffs through Blizzard’s aura filter by default in and out of combat.

## 0.1.57

- Use Blizzard’s aura filter to update the missing-buff tint when direct buff lookups are restricted in dungeon combat.

## 0.1.56

- Tint action buttons Blizzard blue when you lack mana for the selected spell. The red range or missing-buff tint takes priority for an active totem.

## 0.1.55

- Duplicate totem buttons share buff checks and only repaint the tint when it changes.
- Keep buttons and their bindings attached during action-bar refreshes when the slot stays the same, reducing opportunities for the underlying macro icon to flash.

## 0.1.54

- Restore the Shaman spell buttons and the Imbues and Shields and Fire Nova sections in settings.

## 0.1.53

- Make missing-buff tint the main totem option. Enable Include non-buff totems to also tint totems based on distance outside instances.

## 0.1.52

- Track Mana Spring, Healing Stream, Mana Tide, and Grounding through their player buffs. For aura-tracked totems, the red tint reflects buff status even inside dungeons.

## 0.1.51

- Track persistent totem buffs by spell ID at every rank, including resistance totems, Strength of Earth, Windfury, Grace of Air, and Windwall.

## 0.1.50

- Check the actual buff spell IDs for all ranks of Flametongue Totem and Stoneskin Totem.

## 0.1.49

- Remove the extra five-second delay before highlighting a missing totem buff.

## 0.1.48

- Check whether supported totem buffs are active on you, including in dungeons where WoW hides position data.

## 0.1.47

- Show the selected spell in Totem Buttons tooltips when the underlying action bar also handles mouseover.

## 0.1.46

- Hide the underlying question-mark macro icon on default Blizzard and Bartender action bars, as well as EllesmereUI bars.

## 0.1.45

- Added the Totem Buttons logo to the WoW AddOns list and settings panel.
- Tightened the Shaman settings layout so Fire Nova fits inside the settings pane without a scrollbar.
- Let hovering over a Totem Buttons icon count as hovering over its underlying Ellesmere action button.
