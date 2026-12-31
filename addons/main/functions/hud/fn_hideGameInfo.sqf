// Hides or shows the game's own weapon and stance panel: [hide]. Does nothing when it is already so.
params ["_hide"];
if (_hide isEqualTo LODESTAR_infoHidden) exitWith {};
LODESTAR_infoHidden = _hide;
if (!isNil "ace_common_fnc_showHud") exitWith {
    // ACE lets several mods share this without undoing each other.
    ["lodestar", [[], [true, false]] select _hide] call ace_common_fnc_showHud;
};
private _now = shownHUD;
_now set [1, !_hide];
showHUD _now;
