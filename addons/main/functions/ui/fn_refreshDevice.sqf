// Lets the open page update itself. Runs twice a second and after new data.
private _display = uiNamespace getVariable ["LODESTAR_device", displayNull];
if (isNull _display) exitWith {};
if (_display getVariable ["LODESTAR_kind", ""] != "ZEUS" && {!alive player || {lifeState player == "INCAPACITATED"} || {player getVariable ["ACE_isUnconscious", false]}}) exitWith {_display closeDisplay 2};
[_display] call LODESTAR_fnc_statusBar;
[_display, _display getVariable ["LODESTAR_data", createHashMap]] call (_display getVariable ["LODESTAR_refresh", {}]);
