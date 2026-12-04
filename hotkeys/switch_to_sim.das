// =====================
// SWITCH TO SIM MODE
// Group: Global controls & config
// =====================
// Switches UI filters and montage accounts to SIM,
// then updates the AcctState chart button inline
// and refreshes Short Locate with a route-specific inquiry.

// --- Get current account from Primary_OE ---
$M = GetWindowObj("Primary_OE");
if (!IsObj($M)) { return; }

// Force string + trim
$account = StrTrim("" + $M.Account);
if (StrLen($account) == 0) { return; }

// --- Only act if currently LIVE (account does NOT start with TR) ---
if (StrFind($account, "TR") == -1)
{
    // Bring position windows to front (if they exist)
    $pos = GetWindowObj("Positions_Sim");
    if (IsObj($pos)) { $pos.AlwaysOnTop; }

    $pos = GetWindowObj("Positions_Live");
    if (IsObj($pos)) { $pos.AlwaysOnTop; }

    // Filter Trades window to SIM
    FocusWindow Trades;
    SetFilter Account %%SIMULATED%%;
    DoFilter;

    // Filter Orders window to SIM
    FocusWindow Orders;
    SetFilter Account %%SIMULATED%%;
    DoFilter;

    // Switch montage(s) to SIM account
    FocusWindow Primary_OE;
    Account %%SIMULATED%%;

    // --- Update AcctState chart button INLINE ---
    $btn = GetCustButObj("AcctState");
    if (IsObj($btn))
    {
        // Re-read account after switch to be explicit
        $acct2 = StrTrim("" + $M.Account);

        if (StrLen($acct2) == 0)
        {
            $btn.Text = "UNKNOWN";
            $btn.BkColor = Color("Gray");
            $btn.FgColor = Color("Black");
        }
        else if (StrFind($acct2, "TR") >= 0)
        {
            $btn.Text = "SIM";
            $btn.FgColor = Color("Black");
            $btn.BkColor = Color("Yellow");
        }
        else
        {
            // Defensive fallback (should not happen)
            $btn.Text = "LIVE";
            $btn.FgColor = Color("White");
            $btn.BkColor = Color("Blue");
        }
    }

}

// Resynchronize even when this mode is already selected. Verify the actual
// montage account before copying it; a failed account switch must not retarget
// Short Locate or send an inquiry on the wrong account.
if (StrTrim("" + $M.Account) == "%%SIMULATED%%")
{
    FocusWindow Primary_OE;
    FillLocate;
    $M.AutoLocateRoute = "TESTSL";
    // FillLocate sets the account first; LocateInquire uses that selected account.
    // The inquiry also selects the visible route. No AutoLocate/LocateLowest is run.
    $modeLocateShares = $M.Share;
    $modeLocateSymbol = StrTrim("" + $M.Symb);
    if ($modeLocateShares > 0 && StrLen($modeLocateSymbol) > 0)
    {
        $M.Exec("LocateInquire TESTSL " + $modeLocateShares + ";");
    }
    else
    {
        MsgLog("Short Locate inquiry skipped: select a symbol and positive share quantity in Primary_OE.");
    }
}
