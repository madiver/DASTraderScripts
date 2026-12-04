// Group: Utilities & toggles
// Internal inputs: M, myAcc, mySym and qty from a validated short entry.
// AutoLocate returns before acceptance; Located supplies remaining availability.
$shortLocateReady = 1;
if (GetVar("autoLocate") != 1) { return; }
$shortLocateReady = 0;
$locateAccount = $myAcc;
$locateSymbol = $mySym;
$locateQuantity = $qty;
if (!IsObj($M) || $locateQuantity < 1) { return; }
if (StrTrim("" + $M.Account) != $locateAccount || StrTrim("" + $M.Symb) != $locateSymbol) {
    MsgLog("Short aborted: montage changed before locate.");
    return;
}
$locateStarted = GetSecond();
// ETB is independent of purchased locates. Use the selected account's stock lookup.
// It is a Boolean, not a quantity reservation; DAS still validates the short size.
$locateEtb = 0;
$locateEtbQuote = GetQuoteObj($locateSymbol, $locateAccount);
if (IsObj($locateEtbQuote)) { $locateEtb = $locateEtbQuote.ETB; }
if (StrTrim("" + $M.Account) != $locateAccount || StrTrim("" + $M.Symb) != $locateSymbol) {
    MsgLog("Short aborted: montage changed during shortability check.");
    return;
}
if (GetVar("autoLocate") != 1 || GetVar("GTFO_PENDING_ACCOUNT") != "") { return; }
if ($locateEtb == 1) {
    $shortLocateReady = 1;
    MsgLog("Already shortable: skipping auto-locate for " + $locateAccount + " " + $locateSymbol + ".");
    return;
}
$locateAvailable = $M.Located;
if (StrTrim("" + $M.Account) != $locateAccount || StrTrim("" + $M.Symb) != $locateSymbol) {
    MsgLog("Short aborted: montage changed during locate availability query.");
    return;
}
if (GetVar("autoLocate") != 1 || GetVar("GTFO_PENDING_ACCOUNT") != "") { return; }
$locateElapsed = GetSecond() - $locateStarted;
if ($locateElapsed < 0) { $locateElapsed = $locateElapsed + 86400; }
if ($locateElapsed >= 15) {
    MsgLog("Short aborted: locate availability query exceeded fifteen seconds.");
    return;
}
if ($locateAvailable < 0) {
    MsgLog("Short aborted: remaining locate availability is unavailable for " + $locateAccount + " " + $locateSymbol + ".");
    return;
}
if ($locateAvailable >= $locateQuantity) {
    $shortLocateReady = 1;
    return;
}
$locateRoute = "STG";
if ($locateAccount == $TRSIM) { $locateRoute = "TESTSL"; }
$locateRequested = $locateQuantity - $locateAvailable;
// Price this purchase from the current last trade, then apply both cost caps.
$locateQuote = GetQuoteObj($locateSymbol);
if (!IsObj($locateQuote)) {
    MsgLog("Short aborted: current share price unavailable for locate cap.");
    return;
}
$locateReference = $locateQuote.Last;
if ($locateReference > 0) {
    $locateMaxPrice = $locateReference * 0.005;
} else {
    MsgLog("Short aborted: current share price unavailable for locate cap.");
    return;
}
if ($locateMaxPrice > 0.05) { $locateMaxPrice = 0.05; }
$locateBudgetPrice = 15 / $locateRequested;
if ($locateMaxPrice > $locateBudgetPrice) { $locateMaxPrice = $locateBudgetPrice; }
// Floor to $0.0001/share; never round upward past the percentage or $15 budget.
$locatePriceUnits = $locateMaxPrice * 10000;
$locatePriceUnits = $locatePriceUnits - ($locatePriceUnits % 1);
$locateMaxPrice = $locatePriceUnits / 10000;
if ($locateMaxPrice <= 0) {
    MsgLog("Short aborted: locate price cap is below $0.0001 per share.");
    return;
}
$locatePreviousShare = $M.Share;
$M.Share = $locateRequested;
$M.AutoLocateMaxPrice = $locateMaxPrice;
$M.AutoLocateRoute = $locateRoute;
$M.AutoLocate;
if (StrTrim("" + $M.Account) != $locateAccount || StrTrim("" + $M.Symb) != $locateSymbol) {
    MsgLog("Short aborted: montage changed during AutoLocate.");
    return;
}
$M.Share = $locatePreviousShare;
$locateElapsed = GetSecond() - $locateStarted;
if ($locateElapsed < 0) { $locateElapsed = $locateElapsed + 86400; }
// Wait at most fifteen seconds, including the initial availability query.
// Refresh after AutoLocate because a recent Located result can remain cached.
while ($locateElapsed < 15) {
    if (GetVar("autoLocate") != 1 || GetVar("GTFO_PENDING_ACCOUNT") != "") {
        MsgLog("Short aborted: auto-locate disabled or emergency exit requested.");
        return;
    }
    Wait(100);
    if (StrTrim("" + $M.Account) != $locateAccount || StrTrim("" + $M.Symb) != $locateSymbol) {
        MsgLog("Short aborted: montage changed while waiting for locates.");
        return;
    }
    if (GetVar("autoLocate") != 1 || GetVar("GTFO_PENDING_ACCOUNT") != "") { return; }
    $locateAvailable = $M.Located;
    if (StrTrim("" + $M.Account) != $locateAccount || StrTrim("" + $M.Symb) != $locateSymbol) {
        MsgLog("Short aborted: montage changed during locate confirmation.");
        return;
    }
    if (GetVar("autoLocate") != 1 || GetVar("GTFO_PENDING_ACCOUNT") != "") { return; }
    $locateElapsed = GetSecond() - $locateStarted;
    if ($locateElapsed < 0) { $locateElapsed = $locateElapsed + 86400; }
    if ($locateElapsed >= 15) {
        MsgLog("Short aborted: insufficient confirmed locates for " + $locateAccount + " " + $locateSymbol + " after fifteen seconds. Inspect Short Locate before retrying.");
        return;
    }
    if ($locateAvailable >= $locateQuantity) {
        $shortLocateReady = 1;
        MsgLog("Locates available: " + $locateAvailable + " " + $locateSymbol + " in " + $locateAccount + ".");
        return;
    }
    $locateElapsed = GetSecond() - $locateStarted;
    if ($locateElapsed < 0) { $locateElapsed = $locateElapsed + 86400; }
}
MsgLog("Short aborted: insufficient confirmed locates for " + $locateAccount + " " + $locateSymbol + " after fifteen seconds. Inspect Short Locate before retrying.");
