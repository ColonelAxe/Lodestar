// Returns to the page before this one, as the player left it.
params ["_display"];
private _history = _display getVariable ["LODESTAR_history", []];
private _last = if (_history isEqualTo []) then {[["HOME", "PAD"] select (_display getVariable "LODESTAR_kind" == "HANDHELD"), createHashMap]} else {_history deleteAt (count _history - 1)};
[_display, _last select 0, _last select 1, true] call LODESTAR_fnc_showPage;
