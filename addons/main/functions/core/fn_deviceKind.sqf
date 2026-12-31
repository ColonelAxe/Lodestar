// "TABLET", "HANDHELD" or "" when this unit has nothing to open.
params ["_unit"];
// Using one that stands in the world.
if (hasInterface && {_unit == player} && {!isNull (missionNamespace getVariable ["LODESTAR_prop", objNull])}) exitWith {["TABLET", "HANDHELD"] select (LODESTAR_prop isKindOf "LODESTAR_PropHandheld")};
private _items = items _unit + assignedItems _unit;
if ("LODESTAR_Tablet" in _items) exitWith {"TABLET"};
if ("LODESTAR_Handheld" in _items) exitWith {"HANDHELD"};
if ([_unit] call LODESTAR_fnc_seat != "") exitWith {"TABLET"};
if (missionNamespace getVariable ["LODESTAR_everyone", false]) exitWith {"HANDHELD"};
""
