# Changelog

All notable changes to this repository will be documented in this file.
Entries are historical and can describe behavior superseded by later entries,
including within Unreleased. Use README/USERGUIDE and current source for setup.

## 0.3.3 - Unreleased

### Added
- Add explicit AL OFF/ON presets (`Ctrl+Alt+Win+F5/F6`) and the shared `Ensure Short Locates` helper across all 16 manual short entries. Request only the missing shares, cap the rate at the minimum of 0.5% of Last, $0.05/share and $15/request, and wait for confirmed account/symbol availability before canceling existing orders. Default OFF; document the separate native fee-inclusive $15 setting.
- Independent long/short no-fill entry timeout presets: 10s, 15s, 30s, INDEF (0), with 10s defaults. Capture deadlines per submitted entry, handle midnight rollover, monitor shorts even with protection off, and yield unfilled inline buys to the timer. Add LONG TIMEOUT / SHORT TIMEOUT controls on settings page 5 of both Stream Deck profiles. Keep partial-fill and exit rules unchanged.

### Removed
- Remove FLASH CRASH TRIG: delete the trigger, alert builder and exit executor; remove its three keymap entries, runtime state, timer dispatch and configuration fields. Clear its button slot in both physical and Virtual Stream Deck profiles. Keep GTFO, stops, take profit, hijack protection and routing behavior unchanged.

### Fixes
- Submit all six manual Cover buttons and Hijack Exit directly with explicit account/symbol-bound order objects, bypassing Montage entry-trigger validation. Preserve full/half/quarter sizing, native price rounding, capped Ask+ or plain Bid pricing, ordinary AUTOL/manual routing, urgent BESTL routing, and existing stop/TP handling and exit deadlines. Recheck signed position before sending; abort on unavailable, flat, reversed or changed Montage context. Keep the converted sources identical on Windows and Mac and add regressions for direct submission, racing fills, independent protection and rejected covers. Other Sell, TP and GTFO paths already submit directly.
- Update AUTOL for Ocean One's December 15, 2026 fee schedule: compare BESTL at $0.0010/share during 09:30-16:00 ET and $0.0025/share outside those hours with SMRTL at $0.0015/share. Use 0.45% for taking sub-dollar liquidity, moving its crossover to approximately $0.333333. Read the DAS market clock per applicable submission; retain ARCA1L for expected adding and BESTL for urgent exits. Apply the same resolver on Windows and Mac, with regression coverage for fees, session boundaries and submitted routes.
- Add independent 1s and 5s long/short entry-timeout presets before 10s. Both controls now cycle through 1s, 5s, 10s, 15s, 30s and INDEF; retain 10s as the script/LOAD CFG default and preserve the four existing shortcuts. Use Group 6 reset state 2 without coupling normal cycling. Add 70 deadline regression scenarios, including all entry tiers, unchanged pending deadlines and inline polling.
- Add a quarter-size quantity preset (`Alt+Ctrl+Shift+4`) and six BID MULT states in ascending order: 1/4x, 1/2x, 1x, 1.5x, 2x, 3x. All long/short tier buttons show 25/50/75/125 shares at 1/4x with the default base sizes; preserve the 1x startup/reset default, existing presets and risk checks. Add 40 sizing regression scenarios.
- Skip remaining-locate queries and AutoLocate before all 16 manual short entries when `GetQuoteObj(symbol, account).ETB` confirms the stock is already shortable. Preserve the requested quantity, account/symbol checks, AL OFF behavior, queued GTFO priority, and capped locate fallback when ETB is not confirmed. Add 41 ETB regression scenarios.
- Make the coordinated Momo swap skip missing optional chart/time-sales windows and return safely when either montage is absent; cover all window combinations and equal symbols in source tests.
- Synchronize Short Locate when selecting SIM or LIVE: verify the montage account, copy its context with `FillLocate`, set the automatic-route override, then issue `LocateInquire TESTSL/STG` with the montage Share quantity to refresh the visible route. Skip invalid inputs, resynchronize repeated mode selections, and keep inquiries independent of the AL flag. Windows account/route refresh reported working on 2026-12-04.
- Match AL to the TP toggle style and use default-green OFF/red ON labels for AL and SIM GUARDS. Document platform-specific reset groups, route-visibility requirements and reference layout.
- Refresh public setup, binding counts and verification notes. Keep machine-specific receipts and local development metadata outside the published files; publish only account placeholders and portable human-facing setup instructions.
- Isolate both Stream Deck entry-timeout selectors in reset-only Toggle Group 5. Append a display-only reset to LOAD CFG in both page-5 profiles so LONG and SHORT return to 10s while retaining independent cycling. Preserve BID/ASK offset groups 3/4, their reset values and all original LOAD CFG steps; update setup documentation and the local installation receipt.
- Reconcile rejected short submissions against scoped recorded orders rather than stale submission-template open shares. For unrecorded submissions, allow publication time, request cancellation, require two complete empty SELL scans on distinct seconds, and refresh signed position before releasing the pending long-entry guard. Preserve working-order, unavailable-data, late-fill and INDEF behavior; add all-tier rejection and reconciliation regressions.
- Review shared documentation against current source: correct inline no-fill handoff and legacy partial-fill settings, distinguish native cover and timer-owned exit deadlines, document all timeout bindings and reset behavior, clarify manual versus automatic BE, installation scope, and unverified Display/reserve behavior. Identify retained graph outputs as an older extraction snapshot.
- Add signed entry offsets consistently for both buys and shorts: negative values price below Bid/Ask and positive values price above. Correct all eight offset-short scripts, preserve the already-correct offset buys and routing logic, move offset-short shortcuts to Ctrl+Alt+Shift+F1–F8 to avoid Windows shell conflicts, and label offset entry buttons ASK±/BID± across both Stream Deck profiles. Keep the five-choice selectors on page 5 only and retain separate exit cushions. Log the reference quote, signed offset and limit; reject short limits that round to zero.
- Use BESTL in AUTOL's $1-and-above band after FREE1 destination-availability cancellations. Keep FREE1L as a manual preset; add no automatic fallback, retry, or rerouting.
- Keep the fixed-dollar cushion for ordinary full/half/quarter Bid- sells and Ask+ covers, capped by `$exitOffsetMaxPct` (default `0.05`, or 5% of the current reference quote; `0` disables the cap). Enforce the ceiling after tick rounding, use a single native precision for covers below $0.25, and log the final submitted cover limit. Preserve stop-limit, GTFO, backstop, and hijack pricing. Add regression cases for the reported LUCD/GPUS price-distance failures.
- Correct the SMRT limit route identifier to `SMRTL` in both the manual preset and AUTOL resolver, removing the extra A that selected the wrong route. Rename the preset source and keymap entry to match; retain `Alt+Ctrl+Win+6`.
- Restore the trading behavior in the supplied `Hotkey-20261015-062456.htk` baseline. Remove the subsequently added overlap coordinator and its tracking/recovery paths, which let rejected `NewOrder` templates block exits from later manual positions. Preserve the baseline $0.50 stop, Bid-minus shorts, public bindings, Stream Deck page work, and earlier performance improvements. Repeated exits again have the baseline overlap risk.
- Retain the history lookup correction verified on DAS 5.8.4.4: use `RefNum>=nextReference` and initialize the result before each search.

### Performance
- Move TP and half/quarter manual-exit fill polling to account/symbol-scoped timer stages. Preserve the initial cancellation settling waits (TP 300 ms, manual partial 100 ms), confirm residual-order closure before replacing protection, and size replacement stops from fresh signed positions. GTFO, cancellation, full exits, and backstop actions interrupt pending partial-exit automation.
- Arm clean fresh entries on the first filled-position timer tick when no working SELL is found. Keep separate cancellation staging for existing SELLs and scale-ins, and continue retrying missing position/average data.
- Remove the inline-entry 1,000 ms padding wait before stop arming. Enforce a configurable per-account/symbol entry cooldown before a subsequent inline buy using the DAS second clock, including midnight rollover.
- Add position-only reads for routine timer and entry-fill polling, skip unnecessary montage fallback, and skip disabled hijack checks. Expand the in-memory regression model to cover asynchronous exits, cancellation acknowledgments, timeout rollover, and lookup/wait counts.

### Features
- Default `$orderRoute` to AUTOL when Set Global Variables runs at startup or through LOAD CFG. Urgent exits therefore use BESTL by default; the stored FLSH1L emergency route remains available when a manual route is selected.
- Make short page 4 an offset page: add Tier 1-4 Ask-minus shorts at `Ask - $entryAskOffset` on `Alt+Ctrl+Shift+Win+S/D/F/G`, alongside the existing Bid-minus shorts. Preserve page 3's plain Ask/Bid shorts and all five quantity states. Add signed ASK/BID offset controls in empty page 4 slots, synchronized with settings page 5 in both physical and Virtual profiles. Defaults price Ask-minus one cent above Ask and Bid-minus one cent below Bid.
- Add AUTOL (`Alt+Ctrl+Win+7`): resolve every limit submission using BESTL at $1+, SMRTL above the $0.0015/0.0036 crossover and below $1, and BESTL at/below the crossover. FREE1L remains a manual option. Marketable orders use the opposite quote; resting orders use the limit. Urgent GTFO/backstop/hijack exits use BESTL in AUTOL mode. Preserve native STOP routing and manual presets; add no route retry or fallback. Put green AUTOL first on page 5 of both Stream Deck profiles, followed by white FREE1L/BESTL/SMRTL and red ARCA1L/FLSH1L, using the local six-state Advanced Toggles update.
- Add a SMRTL limit order route preset, bound to `Alt+Ctrl+Win+6`, and enable the fifth option on the existing route button in both Stream Deck profiles.
- Insert a duplicate of short-entry page 3 as page 4 in the physical and Virtual Stream Deck profiles, moving settings to page 5. Replace the copied Bid shorts with Tier 1–4 Bid- hotkeys (`Alt+Ctrl+Shift+Win+H/J/K/L`) using the signed `$entryBidOffset`, preserving all five quantity states and the original page.
- Add a FLASH1L limit order route preset, bound to `Alt+Ctrl+Win+F4`, and a fourth option with orange text on the existing route button in both Stream Deck profiles.
- Add a BESTL limit order route preset, bound to `Alt+Ctrl+Win+4`, alongside ARCA1L and FREE1L. Update the existing route button on both physical and Virtual Stream Deck profiles to cycle through all three routes.
- Add Tier 1–4 short-at-Bid hotkeys (`Alt+Ctrl+Shift+H/J/K/L`) and full/half/quarter cover-at-Bid hotkeys (`Alt+Ctrl+Shift+N/B/V`), all with no offset. Add matching buttons to page 3 of both Stream Deck profiles, including all five multiplier states for Bid shorts.
- Add half and quarter Ask+ cover hotkeys (`Alt+Ctrl+Shift+X` / `Alt+Ctrl+Shift+Z`) with whole-share sizing, and place their buttons to the left of Cover 1/1 on page 3 of both physical and Virtual Stream Deck profiles.
- Update route codes from `ARCAL` to `ARCA1L`, `FLASHL` to `FLSH1L`, and `FREEL` to `FREE1L`, including route preset hotkeys and physical/Virtual Stream Deck labels.
- Display full entry-button quantities exceeding three digits on their own line on both physical and Virtual Stream Deck profiles.
- Increase tier base sizes from 50/100/200/300 to 100/200/300/500 shares and update all five multiplier labels on the 20 entry buttons in each physical and Virtual Stream Deck profile.
- Add `swap_internal.das` as **Momo Swap Internal**, bound to `Ctrl+Shift+F12` in the canonical keymap, for coordinated primary/secondary montage swaps.
- Disable position-size hijack protection by default (`$hijackProtection = 0`); set it to `1` to opt in.
- Add independent Bid+ and Ask+ buy-entry offsets, each with `-0.03`, `-0.02`, `-0.01`, `+0.01`, and `+0.03` presets and a separate five-state Stream Deck toggle reset by LOAD CFG. Defaults are BID `+0.01` and ASK `-0.01` in the scripts and Stream Deck reset actions.
- Bind the new -2-cent presets to `Alt+Ctrl+Shift+Win+5` (BID) and `Alt+Ctrl+Shift+Win+F5` (ASK), and insert them between -3 and -1 cents on the page 4 Stream Deck buttons.
- Add configurable tier base sizes—`$tier1ShareSize` 100 (MIB), `$tier2ShareSize` 200 (IB), `$tier3ShareSize` 300 (`buy_25_*`), and `$tier4ShareSize` 500 (`buy_50_*`)—scaled together by `$qtyMult` (default `1.0`).
- Add hotkey presets for setting `$qtyMult` to `0.5x`, `1.0x`, `1.5x`, `2.0x`, or `3.0x`.
- Derive `$maxPositionSize` from `$tier4ShareSize * $qtyMult` and recalculate it whenever a multiplier preset changes.
- Add isolated manual hotkeys to sell short Tiers 1–4 at Ask and cover 100% at Ask without arming long-side stops, take profit, or entry state.
- Default `$applyLiveGuardsToSim` to `0` so hijack and rehab guards remain live-only unless explicitly enabled in SIM.
- Add a `$0.30` fixed stop-loss preset bound to `Alt+Ctrl+Win+=`.
- Add a `$0.50` fixed stop-loss preset bound to `Alt+Ctrl+Win+5`.
- Change the default fixed stop loss from `$0.10` to `$0.50` per share.
- Increase the default take-profit partial from 25% to 50% of the position.
- Increase the default per-trade risk cap from `$100` to `$2,000`.

### Bug Fixes
- Isolate automated long entry, stop, TP, backstop, and timer state by account and symbol. Reject shorts in long-only workflows, keep protection tied to its original trade across montage/account swaps, and give alerts account identity plus a trade generation. Scope all order cancellations to the selected account/symbol, defer alerts during active cancel/fill actions, preserve a queued GTFO request for its original account/symbol, and preserve trade state when configuration is reloaded.
- Interpret the single-position guard as one tracked automated long per account; manual shorts do not occupy it. Validate fills and exit quantities from signed position data and recheck after cancellation waits.
- Correct the physical and Virtual Stream Deck plain-ASK buttons to use the matching Tier 1–4 Ask hotkeys in every multiplier state.
- Correct all five size states of the local Stream Deck MIB Bid+ button (including **BUY 25 BID+** at `0.5x`) to send `Alt+Ctrl+Shift+Win+0`; the previous plain-Bid shortcut skipped the configured offset.
- Bind all `GetCurrPos()` reads to the `Primary_OE` montage object so timer-triggered Hijack Exit and other hotkeys do not rely on the caller's window context.
- Make hijack exits direction-aware so oversized longs sell at `Bid - $exitOffset` and oversized shorts cover at `Ask + $exitOffset` using native `SEND=Reverse`.
- Use DAS native `Share=Pos; SEND=Reverse` for full-position covers so short quantities are resolved correctly instead of relying on the advanced montage `Pos` sign.
- Price the full-position cover at `Ask + $exitOffset` to improve execution probability during fast upward moves.
- Make GTFO direction-aware: long positions exit at Bid minus $0.50 and short positions cover at Ask plus $0.50 using `$gtfoRoute` and native `SEND=Reverse`.
- Use signed `GetCurrPos()` in Cancel All so automatic long stops are never re-armed for short positions.
- Snap Cover and direction-aware GTFO prices to valid route tick increments so aggressive exits are not rejected for sub-penny prices.
- Use signed `GetCurrPos()` in the Tier 1 short hotkey so it can add to an existing short while continuing to reject long positions.

### Cleanup
- Remove dynamic and structured stop modes, their hotkeys, runtime state, entry gates, adaptive stop offsets, and live-candle helper. Use fixed R throughout stops, take profit, and scale-in checks.
- Remove the stop-mode buttons from both buy pages in the physical and Virtual Stream Deck DAS Trader profiles; retain fixed-stop amount presets.
- Rename the chart window reference from `Chart_1m` to `Primary_Chart` in symbol synchronization.
- Remove the five remaining test-toggle hotkeys and scripts, freeing `Alt+Ctrl+Win+T` and `Alt+Ctrl+Shift+Win+2/3/4`; `Alt+Ctrl+Shift+Win+5` is now used by the BID -2-cent preset. The former Max Loss test binding (`Alt+Ctrl+Shift+Win+1`) was already unused.
- Remove all six test buttons from page 4 of the local DAS Trader Stream Deck profile.

## 0.3.2 - 2026-02-11

### Features
- Add manual backstop alert to trigger aggressive limit exits on fast flushes.
- Add `$gtfoRoute` defaulting to `FLASHL` for emergency exits (GTFO/backstop).

### Bug Fixes
- Prevent structured stop state from clearing during pending entry staging.

## 0.3.1 - 2026-01-26

### Features
- Add `$stopMode` ("FIXED", "DYNAMIC", or "STRUCTURED") to modularize stop logic.
- Replace the dynamic-stop toggle with explicit FIXED/dynamic stop mode scripts and key bindings.
- Rename STANDARD stop mode to FIXED.
- Add a structured stop mode toggle script and binding (Alt+Ctrl+Win+S).
- Implement structured stop validation and gating (IB-only for new entries), tied to Chart_1m live data.
- Use structured stop distance for take-profit calculations and stop placement when structured mode is active.
- Normalize symbols in single-position guard tracking to avoid stale locks.
- Re-add $0.10/$0.20 stop-loss preset scripts and key bindings.
- Add micro ice breaker buy hotkeys (buy_mib_*) sized at 1/30 of the base clip.
- Update micro ice breaker sizing to 1/20 of the base clip.
- Add `$orderRoute` global to configure limit order routing (default ARCAL).
- Add hotkeys to switch `$orderRoute` between ARCAL and FREEL.
- Show structured stop failure reason text in entry rejection popups.
- Lower default structured stop buffer to $0.01.
- Swap non-blocking status messages from MsgBox to MsgLog for toggles and stop presets.

### Bug Fixes
- BE stop scripts no longer gate on `$useAutoStop`; BE adjustments still run when auto stops are disabled.

### Cleanup
- Remove daily loss guard, equity baseline hotkeys, and related UI/docs.

## 0.3.0 - 2026-01-20

### Features
- Track daily loss guard health via `DAY_GUARD_OK` and surface it in the config display.
- Auto-unlock the daily loss guard when drawdown drops back below `maxDailyLoss`.
- Add rehab mode toggle hotkey bound to Alt+Ctrl+Win+H.
- Require typed `YES` confirmation to disable rehab mode.
- Add rehab-specific take-profit sizing via `$takeProfitSizeRehab` (applied at trigger time in LIVE and SIM when `$applyLiveGuardsToSim = 1`).
- Add live-only hijack protection that triggers GTFO, locks montages, and blocks new buys when position size exceeds max.
- Add `$applyLiveGuardsToSim` to apply daily loss, hijack, and rehab guards in SIM.
- Default `$applyLiveGuardsToSim` to `1` (guards apply in SIM).
- Add toggle hotkey for `$applyLiveGuardsToSim` (Alt+Ctrl+Win+G).
- Add timer re-arm tracking state (`entryWatch`, `entryLastPos`) to globals and config display.
- Default `$timerMode` to `1` so timer-triggered hotkeys run in timer context by default.
- Add single-position guard (default on) to block buys on a different symbol (script-tracked).
- Add toggle hotkey for the single-position guard (Alt+Ctrl+Win+M).
- Add `$testMode` to skip market-dependent checks and order sends for guard testing.
- Add toggle hotkey for test mode (Alt+Ctrl+Win+T).
- Add test daily loss guard toggle (Alt+Ctrl+Shift+Win+1).
- Add test guard toggles for hijack, single-position, pending entry, and max position size (Alt+Ctrl+Shift+Win+2/3/4/5).
- Restrict test mode and test toggles to SIM when enabling.
- Set default `maxPositionSize` to 500 shares.

### Bug Fixes
- Bind session account from SIM/LIVE switch hotkeys to keep daily loss guard aligned with explicit mode switches.
- Require a set session account for equity baseline scripts (no implicit SIM fallback).
- Check PnL now resolves the session account and baseline internally instead of assuming pre-set variables.
- Fix GTFO to read position from Primary_OE before sending the exit.
- Fix TP executor symbol handoff and pass TP symbol to BE stop scripts.
- Round BE 1/2 protect sizes to whole shares.
- Guard position/primary entry utility scripts when windows are missing.
- Define $tpSymbol and $pegToBid defaults for TP/BE handling.
- Risk cap now uses net risk to the planned stop (including BE scale on adds) when sizing entries.
- Block buy_25/buy_50 initial entries when dynamic stop mode is enabled (warns via MsgBox).
- Cancel timed-out timer-based buy entries instead of leaving them working.
- Re-arm stop/TP on timer ticks when position size increases after a fill.
- Gate buy_25/buy_50 scale-ins on dynamic R when `dynamicStop = 1` and `dynamicStopActive = 1`.
- Cancel existing sell orders before timer-based re-arms on size increases.
- Cancel pending buy orders when montage symbol changes during timer staging to avoid unprotected fills.
- Clamp GTFO exit price to a valid tick and non-negative value when quotes are missing or low.
- Block buys when no session account is set (enforces daily-loss guard setup).
- Set and clear `entryRefPx` so stop fallbacks don't anchor to stale values.
- Keep pending-entry blocking active while allowing the single-position guard to be disabled.
- Move hijack exit enforcement into a dedicated hotkey (`Hijack Exit`) called by the timer to avoid timer script size limits and ensure timer-safe order sends.

### Cleanup
- Update README/USERGUIDE to highlight the user guide, hijack protection, and default globals.
- Expand README/USERGUIDE quick start with constraints and VS Code extension settings.
- Rename `$highJackProtection` to `$hijackProtection`.
- Centralize global buy guards in `Check Global Guards` and expose `$trade_ok`.
- Move the position window toggle hotkey to Alt+Ctrl+Win+P.
- Add a key bindings section to USERGUIDE with Stream Deck guidance and unbound script notes.
- Expand key binding descriptions for clarity and remove confusing wording in SIM/LIVE switch rows.

## 0.2.1 - 2026-01-15

### Features
- Rename ice-breaker entry scripts from buy_10_* to buy_ib_* and update key bindings.
- Add dynamic stop mode for buy_ib entries with spread-based R and TP integration.
- Add dynamic stop toggle hotkey and keymap binding (Alt+Ctrl+Win+D).
- Route entry hotkeys to timer-based stop/TP staging so you can exit immediately; fresh entries skip SELL cancels.

### Bug Fixes
- Gate adaptive stop-limit offsets to dynamic-stop trades only (else use $exitOffset).
- Clear dynamic stop state when flat via the timer script.
- Set Auto Stop no longer forces focus to the Primary_OE montage before reading state.
- Set Take Profit now reads symbol/position from Primary_OE to support timer-based arming.
- Fix Take Profit Executor symbol comparison to avoid unnecessary montage switching.

### Cleanup
- Rename $TRLIVE to $LIVEACT and update references.
- Add USERGUIDE.md with setup, behavior, and workflow documentation.
- Document SIM/LIVE token replacement guidance for manual installs.
- Remove post-send stop verification delay and retry logic in Set Auto Stop to reduce stop placement latency (low risk).

## 0.2.0 - 2026-01-12

### Features
- Apply profit-only scale-in gate across all buy scripts (10/25/50 sizes).
- Use scale-in-specific BE stop when adding to existing positions.
- Enforce projected total-size risk cap on all buy scripts.

### Bug Fixes
- Align cancel-order sequencing to run after scale-in validation.
- Ensure ice-breaker sizing never rounds to zero (minimum 5 shares) on buy_ib scripts.
- Fix buy_ib rehab scale-in gate to use the pre-entry position snapshot.

### Cleanup
- None.

## 0.1.5 - 2026-01-10

### Features
- Increase $qtyMult to 5x (maxPositionSize now 750 shares).
- Remove 100 base share size buy hotkeys due to excessive size (e.g., 100 x qtyMult = 500 shares).
- Add 25 base share size buy hotkeys (e.g., 25 x qtyMult = 100 shares).

### Bug Fixes
- None.

### Cleanup
- None.

## 0.1.4 - 2026-01-08

### Features
- None.

### Bug Fixes
- None.

### Cleanup
- None.

## 0.1.3 - 2026-01-02

### Features
- Add Discord push notification webhook.

### Bug Fixes
- None.

### Cleanup
- Add MIT license.
- Expand the README risk disclaimer.
- Link the DAS Hotkey Tools VS Code extension repo in the README.

## 0.1.2 - 2026-01-01

### Features
- Switch-to-live/sim hotkeys now derive account mode from Primary_OE and update the AcctState button inline (requires AcctState button on Primary_OE).
- Split STP/TP toggles into dedicated scripts and key bindings; removed the combined toggle.
- Global config now shows derived account mode, and globals no longer set $ACCOUNT_STATE.
- Show config now includes rehab/timing counters and session state (DAY_ACC, DAY_EQUITY_START, TRADING_LOCKED).

### Bug Fixes
- Session equity/baseline scripts resolve the active account from Primary_OE instead of $ACCOUNT_STATE.
- Rehab gates in buy hotkeys now detect live mode from Primary_OE and clean up warning text.

### Cleanup
- None.

## 0.1.1 - 2025-12-29

### Features
- Enforced max daily loss using the global $maxDailyLoss value and made the lock sticky for the day.
- Manual starting equity now updates per-account baselines and clears the lock state.

### Bug Fixes
- Partial sell hotkeys now re-arm stops and take-profit alerts after a full fill.
- Bid-offset sell hotkeys now clamp prices to valid tick sizes and non-negative values.
- Full sell hotkeys now guard against zero/short positions to prevent accidental shorts.
- GTFO hotkey now ignores flat/short states to avoid opening shorts.

### Cleanup
- Ignored local DAS Trader Docs folder in git.
- Added macOS metadata files to .gitignore.

## 0.1.0 - 2025-12-26

### Features
- Initial public release of scripts, keymap, and build output.

### Bug Fixes
- None.

### Cleanup
- None.
