// =====================
// SET SHARE SIZE MULTIPLIER TO 0.25X
// Group: Global controls & config
// =====================
// Scales all four configured tier share sizes and the position-size cap.

$qtyMult = 0.25;
$maxPositionSize = Round($tier4ShareSize * $qtyMult, 0);
MsgLog("Share size multiplier set to 0.25x. Max position size set to " + $maxPositionSize + " shares.");
