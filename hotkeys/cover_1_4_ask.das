// Serialize manual actions; nested protection calls explicitly bind context.
if (GetVar("tradeActionDepth") * 1 > 0 && GetVar("TRADE_CONTEXT_ACCOUNT") == "") {
    MsgLog("Trade action already running; retry after it completes.");
    return;
}
$tradeActionDepth = GetVar("tradeActionDepth") * 1 + 1;
if ($tradeActionDepth == 1) { $tradeActionUntil = GetSecond() + 30; }
// =====================
// COVER 1/4 AT ASK+
// Group: Cover orders: Ask+
// =====================
// Cancels current-symbol orders and submits an explicit account-bound limit.
// Preserve direction-aware closing without inheriting Montage entry triggers.
// Cancellation and submission are not atomic; an older order can still fill.

FocusWindow Primary_OE;

$M = GetWindowObj("Primary_OE");
if (!IsObj($M)) {
    MsgBox("Cover 1/4 aborted: Primary_OE montage unavailable.");
    ExecHotkey("End Trade Action");
    return;
}

$myAcc = StrTrim("" + $M.Account);
$mySym = StrTrim("" + $M.Symb);

if ($myAcc == "" || $mySym == "") {
    MsgBox("Cover 1/4 aborted: account or symbol unavailable.");
    ExecHotkey("End Trade Action");
    return;
}
if ($orderRoute == "") {
    MsgBox("Cover 1/4 aborted: orderRoute is not configured.");
    ExecHotkey("End Trade Action");
    return;
}
if (Ask <= 0) {
    MsgBox("Cover 1/4 aborted: Ask is unavailable.");
    ExecHotkey("End Trade Action");
    return;
}

// Bind the signed account position before cancelling; never trade an unknown
// position or switch to the opposite direction after a racing fill.
SetVar("TRADE_CONTEXT_ACCOUNT", $myAcc);
SetVar("TRADE_CONTEXT_SYMBOL", $mySym);
ExecHotkey("Load Trade Context");
if ($tradeContextValid != 1 || $tradePositionValid != 1 || $posNow == 0) {
    ExecHotkey("End Trade Action");
    return;
}
$coverAccount = $trade.account;
$coverSymbol = $trade.symbol;
$coverDirection = 1;
if ($posNow < 0) { $coverDirection = -1; }
$tradeAccountObj.CancelOrder("BUY|SELL", $coverSymbol, 0);
ExecHotkey("Invalidate Trade Alerts");
Wait(100);

$symNow = StrTrim("" + $M.Symb);
if ($symNow != $mySym || StrTrim("" + $M.Account) != $myAcc) {
    MsgBox("Cover 1/4 aborted: montage account or symbol changed.");
    ExecHotkey("End Trade Action");
    return;
}
$coverAsk = Ask;
if ($coverAsk <= 0) {
    MsgBox("Cover 1/4 aborted: Ask is unavailable after cancelling orders.");
    ExecHotkey("End Trade Action");
    return;
}
// Keep the dollar cushion, capped for low-priced ordinary exits.
$exitCushion = $exitOffset;
$exitCushionCap = $coverAsk * $exitOffsetMaxPct;
if ($exitOffsetMaxPct > 0 && $exitCushion > $exitCushionCap) { $exitCushion = $exitCushionCap; }
$px = $coverAsk + $exitCushion;
if ($px <= 0) {
    MsgBox("Cover 1/4 aborted: Ask is unavailable.");
    ExecHotkey("End Trade Action");
    return;
}

Price=$px;
// Use DAS's montage-native price rounding. Function-based Round() did not
// alter calculated prices reliably in the Open Ocean DAS build.
if ($px >= 1) { Price=Round2; }
if ($px < 1 && $px >= 0.25) { Price=Round3; }
if ($px < 0.25) { Price=Round4; }
// Preserve native DAS rounding, but keep the final limit inside the ceiling.
if ($exitOffsetMaxPct > 0 && Price > $coverAsk + $exitCushionCap) {
    $exitPriceInc = 0.01;
    if ($px < 1) { $exitPriceInc = 0.001; }
    if ($px < 0.25) { $exitPriceInc = 0.0001; }
    Price=Price-$exitPriceInc;
    if ($px >= 1) { Price=Round2; }
    if ($px < 1 && $px >= 0.25) { Price=Round3; }
    if ($px < 0.25) { Price=Round4; }
}
if (Price <= 0) {
    MsgLog("Cover aborted: no positive limit at the supported price precision.");
    ExecHotkey("End Trade Action");
    return;
}
$px = Price;
// Resolve AUTOL immediately before this submission; manual routes pass through.
$routeRequest = $orderRoute;
$routeSide = "B";
if ($coverDirection > 0) { $routeSide = "S"; }
$routeLimit = Price;
$routeBid = Bid;
$routeAsk = Ask;
$routeUrgent = 0;
ExecHotkey("Resolve Order Route");
if ($resolvedOrderRoute == "") {
    ExecHotkey("End Trade Action");
    return;
}
// Recheck identity and signed size immediately before creating the order.
// Use the fresh remaining size for every fraction, including full exits.
if (StrTrim("" + $M.Account) != $coverAccount || StrTrim("" + $M.Symb) != $coverSymbol) {
    MsgLog("Cover aborted: montage account or symbol changed before submission.");
    ExecHotkey("End Trade Action");
    return;
}
ExecHotkey("Read Position Only");
if ($tradePositionValid != 1 || $posNow * $coverDirection <= 0) {
    ExecHotkey("End Trade Action");
    return;
}
$coverPos = $posNow * $coverDirection;
$coverQty = $coverPos / 4;
$coverQty = $coverQty - ($coverQty % 1);
if ($coverQty < 1) { $coverQty = 1; }
if ($coverQty > $coverPos) { $coverQty = $coverPos; }
$coverOrder = NewOrderObj();
$coverOrder.Account = $coverAccount;
$coverOrder.Symbol = $coverSymbol;
$coverOrder.Route = $resolvedOrderRoute;
$coverOrder.Tif = "DAY+";
$coverOrder.Side = $routeSide;
$coverOrder.Type = "L";
$coverOrder.Price = $px;
$coverOrder.Share = $coverQty;
$coverOrder.Send();
if (($useAutoStop == "Yes" || $useTakeProfit == "Yes") && $tradeContextValid == 1 && $coverDirection < 0) {
    // The timer waits for working BUY orders before protecting remaining shorts.
    $trade.active = 1;
    $trade.shortWatch = 1;
    $trade.shortCoverPending = 1;
}

MsgLog("Cover 1/4: submitted " + $coverQty + "-share direct exit for " + $mySym + " at Ask+ " + $px + " via " + $resolvedOrderRoute + ".");

ExecHotkey("End Trade Action");
