params ["_name", "_value"];
[_name] call LODESTAR_fnc_pref;
LODESTAR_prefs set [_name, _value];
profileNamespace setVariable ["LODESTAR_prefs", LODESTAR_prefs];
// This one moves our weapon panel, so the visor is built again.
if (_name == "gameInfo") then {("LODESTAR_hud" call BIS_fnc_rscLayer) cutText ["", "PLAIN"]};
call LODESTAR_fnc_hudTick;
