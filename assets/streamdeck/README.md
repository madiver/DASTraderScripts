# Stream Deck assets and local setup

The repository stores background images and an installation receipt, not an
importable Stream Deck profile. Profiles live outside Git. Configure button
shortcuts from [keymap.yaml](../../keymap.yaml) after installing the matching DAS
hotkey map; the receipt does not install buttons on another machine.

## Automatic short-locate toggle

The new page 5 AL OFF / AL ON control uses row 1, column 6 (`5,0`), default OFF.
It selects explicit `Set Auto Locate Off` / `Set Auto Locate On` presets with
`Ctrl+Alt+Win+F5` / `F6`; Mac uses Control+Option+Command. Enabled states are
OFF and ON, labeled `AL / OFF` and `AL / ON` on two lines. The locate routes
are STG live and TESTSL SIM; these do not change the execution route selector. The source cap is the minimum of 0.5% of current Last,
$0.05/share, and $15 divided by the missing shares, floored to $0.0001/share.

Windows uses display-only reset group 5 and Mac group 4, state 0. LOAD CFG
resets the toggle alongside each profile's existing configuration controls.
The control cycles independently and does not synchronize unrelated buttons.
It reuses the **TP ON/OFF** toggle's exact embedded backgrounds and centered
12-point font styling, so it introduces no external image dependency. OFF is
green as the default (index 0), and ON is red, as requested.
SIM GUARDS follows the same default-green convention: OFF text is green and
ON text is red in both profiles; its hotkeys and selected state are preserved.

See [the installation receipt](auto-locate-installation.json) for profile paths,
backups, and activation evidence. Both manifests were installed with the toggle
OFF. The agent did not compile or load a hotkey map; the user subsequently tested
the Windows keymap in SIM and confirmed that unhiding TESTSL resolved its route
error. Install the matching keymap before using the button on another host. Set **Short Locate → Configure → Single Locate Max Cost$ = 15** in
each platform for the fee-inclusive limit, and qualify native MacDAS host
support before relying on the Mac flow.
See [the user guide](../../USERGUIDE.md#automatic-short-locates) for purchase,
timeout, and abort behavior. No live locate or order was used for verification.

## Offset toggle backgrounds

- `bid-offset-green.png`: green microchip outline for BID OFFSET.
- `ask-offset-red.png`: red microchip outline for ASK OFFSET.

Color references were sampled from the existing DAS Trader profile: buy background
`#00FF00`, sell background `#FF0000`. Both icons keep a black interior and background;
the plugin draws the offset value and label separately. The same icon is used for
all five states on each side.

On page 5 of both DAS Trader profiles, the offset and timeout buttons use two
centered lines at size 12. The top line is **BID**, **ASK**, **LONG**, or **SHORT**;
the bottom line shows the signed dollar offset or the timeout (`10s`, `15s`,
`30s`, or `INDEF`). The red and green borders use the same artwork as before.

Created with the built-in image generation/editing tool from the existing blue
microchip background, then downscaled to 156 x 160 pixels for Stream Deck.

## Green edit prompt

Use case: precise-object-edit. Edit target: image 1, a 78x80 pixel Stream Deck button background showing a blue microchip outline and pins on a uniform very dark background. Supporting color reference: image 2 is the existing buy button whose green is exactly sRGB #00FF00 (RGB 0,255,0). Perform ONLY a precise color replacement of the blue microchip outline and its pins with that exact #00FF00 green. Preserve the original chip geometry, stroke thickness, rounded corners, pin positions and counts, scale, margins, 78:80 aspect ratio, empty chip interior, and every dark background area exactly as in image 1. Keep antialiased outline edges. Output a single standalone icon, ideally at its original 78x80 dimensions. No text, no added labels, no filled green interior, no green background, no glow, no shadows, no gradients, no extra elements. This is a strict recolor of the original icon, not a redesign.

## Red edit prompt

Use case: precise-object-edit. Edit target: image 1, a 78x80 pixel Stream Deck button background showing a blue microchip outline and pins on a uniform very dark background. Supporting color reference: image 2 is the existing sell button whose red is exactly sRGB #FF0000 (RGB 255,0,0). Perform ONLY a precise color replacement of the blue microchip outline and its pins with that exact #FF0000 red. Preserve the original chip geometry, stroke thickness, rounded corners, pin positions and counts, scale, margins, 78:80 aspect ratio, empty chip interior, and every dark background area exactly as in image 1. Keep antialiased outline edges. Output a single standalone icon, ideally at its original 78x80 dimensions. No text, no added labels, no filled red interior, no red background, no glow, no shadows, no gradients, no extra elements. This is a strict recolor of the original icon, not a redesign.

## Entry timeout buttons

Two Advanced Toggles cycle actions are on settings page 5 of both physical and
Virtual DAS Trader profiles. Their local positions, verified on 2026-10-30, are:

| Button | Location (human numbering) | Choices | Shortcuts in choice order |
| --- | --- | --- | --- |
| LONG TIMEOUT | Row 3, column 7 (`6,2`) | 10s, 15s, 30s, INDEF | Ctrl+Alt+Shift+F9/F10/F11/F12 |
| SHORT TIMEOUT | Row 3, column 8 (`7,2`) | 10s, 15s, 30s, INDEF | Ctrl+Alt+F9/F10/F11/F12 |

The buttons reuse the green/red offset backgrounds, enable four states, start
at 10s, and disable the remaining two plugin states. They do not control sizing
mode actions or synchronize across keys/profiles. Every press sends an explicit
preset for future entries; it does not change a pending entry's captured deadline.
Long and short defaults in DAS are independent and both start at 10s.

Both timeout buttons use Toggle Group 5 with `syncAcrossKeys: false` and
`controlsModeActions: false`, so they cycle independently. LOAD CFG sets their
DAS defaults to 10s and resets their displays to the same value. Inactive
profile buttons apply the recorded reset when they next appear.

Reset Group applies to every member of its group even when sync across keys is
off. The timeouts previously inherited offset groups 3/4, causing LOAD CFG's
offset resets to select LONG INDEF and SHORT 30s. Do not reuse an offset group
for a timeout selector.

Restarting DAS or running Set Global Variables directly still resets only DAS
defaults. Use LOAD CFG or select explicit presets to align the displays with
DAS after those actions or after switching profiles with different selections;
the display is not live feedback from DAS.

[entry-timeout-installation.json](entry-timeout-installation.json) records the
profile/page identities, backup location, and last verification. On 2026-10-30,
both saved profiles passed in-memory checks using the installed plugin's reset
and cycle functions: offset isolation, both timeout displays resetting to 10s,
deferred resets for inactive controls, independent cycling and no selector
hotkeys during resets. The physical profile visibly rendered LONG and SHORT at
10s after the repair. LOAD CFG itself was not executed against DAS during this
verification.

Advanced Toggles initially unloaded with “missing ownership verification” on
relaunch, then loaded successfully after a local plugin installation appeared in
the app log. The final visual check showed working labels. Plugin availability
is still required for all toggle/reset actions. No profile export, plugin
license, or broker/DAS configuration is supplied here.

## LOAD CFG defaults

Both DAS Trader profiles bring DAS forward, send `Ctrl+,` once to run Set
Global Variables, then reset these Advanced Toggles groups without sending
the selectors' hotkeys:

| Group | State (zero based) | Defaults |
| --- | --- | --- |
| 3 | 3 | BID OFFSET +$0.01 |
| 4 | 2 | ASK OFFSET -$0.01 |
| 5 | 0 | AUTOL, quantity 1×, both timeouts 10s, Stops/TP/Spread Check on, Rehab/SIM Guards/Multi-Position off |
| 2 | 3 | $0.50 stop distance on pages 1–4 |

There is no multiplier button on page 5. LOAD CFG saves the group 5 reset even
if no multiplier selector is visible. The first trading page opened after the
reset reads the shared 1× selection and updates its Buy/Short share labels.
Only multiplier selectors synchronize across group 5 during normal cycling;
the route, timeout, and feature selectors remain independent. A later multiplier
selection carries across both decks and pages. Entry buttons and multiplier
selectors use Mode Group 2, separate from the other local profiles' Mode Group 1.
Stop distance has its own reset group and applies the recorded reset when its
page opens.

LIVE and SIM account actions are untouched. The labels reflect the reset and
preset selections; they do not read DAS state. The
[installation record](load-cfg-installation.json) lists the backup and checks.
