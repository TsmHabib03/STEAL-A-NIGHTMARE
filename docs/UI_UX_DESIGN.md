# UI and UX design

**Mobile-first proposal · Review with [systems](GAMEPLAY_SYSTEMS.md) and [art direction](ART_DIRECTION.md)**

A player should be able to tell where home is, what earns coins and what can be stolen while moving with one thumb. Lead with the next action. Reserve full explanations for a tapped detail or confirmation.

## Play screen

Landscape is the working baseline. Keep the center clear enough to frame the target stand and the exit at the same time. Respect Roblox controls, top bar, safe insets and cutouts. Position relative to the usable viewport.

| Zone | Roaming | Carrying or defending |
| --- | --- | --- |
| Upper left below platform controls | Dream Coins and current rate, e.g. “240 · +3/s” with a coin icon | Keep rate visible and mark a temporary change |
| Top center | Next short goal or a single notice | High-priority role banner, target, direction and server countdown |
| Upper right | Home marker, shield state and labeled menu | Shield during wind-up, carrier marker during pursuit |
| Left edge above movement | Bag and Dex shortcuts, collapsible on compact layouts | Hide browsing shortcuts |
| Lower left | Native thumbstick area | Preserve movement |
| Lower right above jump | One labeled context action with target name | Tag or Cancel, separated from jump and the camera drag area |
| World space | Own door glyph, slot lamp, nearby interaction label | Home trail, labeled carrier or guest return clock |

Home is a guidance marker. It cannot teleport a carrier. Make alerts survive menus, camera turns and muted audio. If a raid starts during browsing, collapse the sheet, preserve selection and restore it only on request after resolution. An in-flight financial operation blocks raid participation until resolved.

## Screen flows

| Surface | Content and primary action | Alternate and failure paths |
| --- | --- | --- |
| Join | Room preparation and current step, then focus on the safe lamp | “Finding a room” for full servers. “Your collection is still loading” with Retry for recoverable reads. No blank zero balance |
| Starter | One card, guaranteed Tucklet, 100 coins, “Hatch for 100” | If already hatched, resume “Place Tucklet” with an arrow to slot 1 |
| Market | Egg tabs, large shell, price, exact outcome names and percentages, free capacity, fixed purchase button | Locked offers show the prerequisite. Show “Need 40 more coins” or “Bag full · Manage”. Refresh a changed offer before confirming |
| Reveal | Species portrait, rarity word and glyph, income rate and New discovery or Duplicate | Skip immediately to result. Offer “Place at home” guidance or “Keep stored”. Preserve the starter goal if dismissed |
| Bag and placement | Two-column compact grid, filters for Stored and Displayed, selected details, current rate → projected rate | Select a creature then a slot. Preview swaps. Require “Place in open slot” after an exposure explanation. Stored duplicates have a separate release review |
| Release review | Show selected creature, how many remain and “No coins returned”. Default to Keep | Require a distinct “Release one” tap. Dismissal changes nothing. Refresh on conflicts |
| Base board | Current tier, next slot, landmark illustration, exact upgrade cost and available coins | At max tier show the Bell Loft marker. Disable actions when busy. No rebirth control in this phase |
| Dex | Found count out of six, silhouettes, source egg and unlock clues. Tap a discovery for art, rate and fiction | Show the egg list even for missing entries. Temporary guests never mark a discovery |
| Settings | Audio groups, mute, reduced motion, low effects, readable text size and prompt help | Preview locally. Preserve navigation focus and support reset to defaults |

On narrow phones use one full-width sheet with a scrolling body and fixed primary action. On tablets and PC split list and detail with a bounded width. Preserve the selected ID when changing size. Allow text wrap and a taller action row. Do not cover the odds with the purchase button. If portrait is enabled later, stack the HUD into two lines and retest the controls.

## Chase copy and controls

| Phase | Thief | Defender |
| --- | --- | --- |
| Inspect | “Steal Wickwink · Earn for 30s after delivery” or specific block reason | “Open slot · A thief can earn its income for 30s” |
| Wind-up | “Stay close · 2s” plus Cancel | “Wickwink targeted · Shield now” or shield cooldown and a direction marker |
| Carry | “Reach your moon · 15s” and decreasing timer | “Tag the carrier” plus direction and distance. Enable Tag in reach |
| Visit | “Guest earning +2/s · 30s” | “Wickwink returns in 30s” and a paused-rate symbol on the empty slot |
| Return | “Visit ended” or the interruption reason | “Wickwink is home · +2/s” and protection remaining |

Project countdowns from server deadlines. At zero wait for confirmation before enabling another action. Never show a successful purchase or transfer optimistically. Keep pending feedback visible after closing a sheet. Use “Checking your hatch…” after an uncertain reply and refresh the original operation. Avoid repeated confirmation taps and duplicate notices.

| Intent | Touch | Keyboard and mouse | Gamepad candidate |
| --- | --- | --- | --- |
| Interact, Steal or Tag | Tap the named action | E or click | X |
| Shield | Tap shield glyph | Q | Y |
| Open bag or Dex | Tap labeled shortcut | B or N | D-pad left or right |
| Navigate and confirm | Tap item then action | Arrows and Enter or click | D-pad and A |
| Back or cancel | Visible Back or Cancel | Close button or C for raid cancel | B |

Use [Input Action System](https://create.roblox.com/docs/input/input-action-system) contexts for roaming, menus and chases. Keep movement native. Switch prompt glyphs when preferred input changes. Route Back to the topmost sheet first and restore focus to the invoking control. Preserve platform-reserved keys and test conflicts before shipping. No drag-only placement or hover-only information.

## Accessibility and test targets

- Start with 48 × 48 screen-pixel touch targets, 8 pixels between adjacent actions and 16 pixel body text at reference scale. Check actual physical usability and a 30% text expansion on the smallest selected device.
- Pair color with shape, word and timer. Use high-contrast solid backplates over changing scenery. Aim for at least 4.5 to 1 body text contrast. Keep number width stable as balances tick.
- Replace camera kicks, looping flares and quick zooms with still portraits and short fades in reduced motion. Avoid flashes, startling volume jumps and forced camera changes.
- Check a small phone, cutout phone, tablet, keyboard, mixed touch/gamepad and controller-only focus. Verify every primary flow, status recovery, audio-off raid and interrupted purchase without relying on instructions from a tester.
