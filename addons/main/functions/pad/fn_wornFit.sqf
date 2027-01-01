// Straps one on: [unit, copy]. Uses the measured fit, plus what this player set under Configure Addons.
params ["_unit", "_object"];
LODESTAR_wornFit params ["_place", "_along", "_away"];
LODESTAR_wornWish params ["_turn", "_slide", "_size", "_side", "_lift"];
_along = vectorNormalized _along;
_away = vectorNormalized (_away vectorDiff (_along vectorMultiply (_away vectorDotProduct _along)));
private _across = _away vectorCrossProduct _along;
// The top of the screen points across the arm, away from whoever holds it up to read.
private _top = (_across vectorMultiply cos _turn) vectorAdd (_away vectorMultiply sin _turn);
private _up = (_away vectorMultiply cos _turn) vectorDiff (_across vectorMultiply sin _turn);
private _shift = (_along vectorMultiply _slide) vectorAdd (_top vectorMultiply _side) vectorAdd (_up vectorMultiply _lift);
_object attachTo [_unit, _place vectorAdd (_shift vectorMultiply 0.01), "LeftForeArm", true];
_object setVectorDirAndUp [_top, _up];
// Powered armour has a thicker arm, and the plates of Star Wars armour a little. The setting comes on top.
private _suit = toLowerANSI uniform _unit;
private _armour = switch (true) do {
    case ("spartan" in _suit || {"mjolnir" in _suit}): {1.25};
    case ([uniform _unit, "CfgWeapons"] call LODESTAR_fnc_universe == "STARWARS"): {1.1};
    default {1};
};
_object setObjectScale (_armour * (1 + _size / 100)); // last, because turning an object resets its size
