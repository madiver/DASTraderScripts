# Stream Deck setup and artwork

This directory contains reusable button backgrounds and a reference layout.
It does not contain an importable profile, a plugin, compiled hotkeys, account
configuration or machine-specific installation records. Configure your own
profile after installing the matching [keymap](../../keymap.yaml) and following
the [DAS setup guide](../../USERGUIDE.md#quick-start).

## Automatic short-locate toggle

Use an Advanced Toggles cycle action with two enabled states on page 5, row 1,
column 6 (`5,0`, using zero-based coordinates):

| State | Title | Text color | Windows shortcut |
| --- | --- | --- | --- |
| 0 (default) | AL / OFF, on two lines | Green `#00FF00` | Ctrl+Alt+Win+F5 |
| 1 | AL / ON, on two lines | Red `#FF0000` | Ctrl+Alt+Win+F6 |

Match the TP toggle's backgrounds and centered 12-point font. Green indicates
the default selection here, not that automatic borrowing is enabled. Use the
same convention for SIM GUARDS: OFF green, ON red. Leave unused toggle states
disabled. Each AL state sends its explicit preset; do not use a blind DAS toggle.

For the reference Mac profile, map these shortcuts to Control+Option+Command
with F5/F6 and configure the trading host to receive them. This repository
maintains the DAS scripting baseline; it does not certify another host's native
implementation or supply its application binary.

AL OFF is the script startup default. AL ON checks remaining locates before all
16 manual short entries and purchases only a shortage. Its rate limit is the
minimum of 0.5% of current Last, $0.05/share and $15 divided by the requested
shares, floored to $0.0001/share. Set **Short Locate → Configure → Single Locate
Max Cost$ = 15** separately for the native fee-inclusive limit. Keep TESTSL
visible and confirm both reference locate routes are supported: STG for live
and TESTSL for SIM. See [automatic short locates](../../USERGUIDE.md#automatic-short-locates)
for timing, aborts and broker-specific limits.

The mode-switch presets also copy the montage account into Short Locate and
send a route-specific inquiry using its symbol and positive Share quantity.
This selects the visible route and runs even with AL OFF. These are real broker
inquiries, not display-only updates; they do not invoke AutoLocate or LocateLowest.
See [account and session controls](../../USERGUIDE.md#utilities--toggles).

## Offset and timeout controls

The reference page 5 positions are the same on both platforms:

| Button | Human position | Zero-based cell | Choices | Windows shortcuts |
| --- | --- | --- | --- | --- |
| BID OFFSET | Row 1, column 7 | `6,0` | -3, -2, -1, +1, +3 cents | Ctrl+Alt+Shift+Win+6/5/7/8/9 |
| ASK OFFSET | Row 1, column 8 | `7,0` | -3, -2, -1, +1, +3 cents | Ctrl+Alt+Shift+Win+F6/F5/F7/F8/F9 |
| LONG TIMEOUT | Row 3, column 7 | `6,2` | 10s, 15s, 30s, INDEF | Ctrl+Alt+Shift+F9/F10/F11/F12 |
| SHORT TIMEOUT | Row 3, column 8 | `7,2` | 10s, 15s, 30s, INDEF | Ctrl+Alt+F9/F10/F11/F12 |

Use [keymap.yaml](../../keymap.yaml) as the authority if customizing bindings.
Both timeout controls enable four states and default to 10s. They send explicit
presets for future entries; they do not change a pending entry's captured deadline.
Keep their normal cycling independent (`syncAcrossKeys: false` and
`controlsModeActions: false`).

The supplied 156 × 160 PNG backgrounds are:

- `bid-offset-green.png`: green microchip outline for BID OFFSET.
- `ask-offset-red.png`: red microchip outline for ASK OFFSET.

Both keep a dark interior/background. The plugin draws labels and values over
the artwork. The offset defaults are BID +$0.01 and ASK -$0.01. All five offset
states can reuse the corresponding background. Timeout controls may reuse the
same green/red backgrounds with centered two-line labels.

## LOAD CFG defaults

LOAD CFG brings the trading application forward, sends `Ctrl+,` once to run
Set Global Variables, then applies display-only group resets. Do not send the
selectors' hotkeys as part of those resets. The reference mappings are:

| Controls | Windows group | Mac reference group | Reset state (zero based) | Default |
| --- | --- | --- | --- | --- |
| BID OFFSET | 3 | 3 | 3 | +$0.01 |
| ASK OFFSET | 4 | 5 | 2 | -$0.01 |
| Route, quantity, timeouts and feature selectors | 5 | 4 | 0 | AUTOL; 1×; both timeouts 10s; Stops/TP/Spread Check ON; Rehab/SIM Guards/Multi-Position/AL OFF |
| Fixed stop distance on trading pages | 2 | 2 | 3 | $0.50 |

AL uses the settings reset group for its platform, with independent cycling.
Group numbers are reference values, not reserved plugin identifiers. If other
profiles already use them, choose unused groups and update every related LOAD
CFG reset consistently. Reset-group membership matters even when sync across
keys is off: never put a timeout in an offset group.

There is no multiplier button on page 5. LOAD CFG must still save the settings
group reset so the multiplier and entry labels pick up 1× when a trading page
next appears. Configure related multiplier selectors and entry actions to use
the same Mode Group, separate from unrelated profile modes.

Restarting DAS or directly running Set Global Variables changes script defaults
without updating the Stream Deck displays. Use LOAD CFG or explicit presets to
align the displays. Button labels reflect selections, not live feedback from DAS.
LOAD CFG does not switch accounts or send mode-switch inquiries.

## Validation

Windows SIM/LIVE account and visible-route refresh was reported working on
2026-12-04. The canonical source also passes offline account-mode, trade-isolation
and swap-window checks described in [README](../../README.md#script-regression-checks).
These checks do not establish broker acceptance, borrow fees, fills, or physical
button dispatch on another installation. Verify your own profile bindings,
application focus, route visibility and reset behavior before relying on them.
