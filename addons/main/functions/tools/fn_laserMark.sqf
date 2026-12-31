// Marks what you aim at. An enemy becomes a contact on everyone's map, anything else a spot that fades.
if (!alive player || {[player] call LODESTAR_fnc_deviceKind == ""}) exitWith {};
if (diag_tickTime - (missionNamespace getVariable ["LODESTAR_markedAt", -9]) < 0.6) exitWith {};
LODESTAR_markedAt = diag_tickTime;
(call LODESTAR_fnc_markLook) params ["_place", "_thing"];
if (_place isEqualTo []) exitWith {hint "Nothing there to mark. Aim at the enemy or at the ground."};
private _spot = _place select [0, 2];
private _side = side group player;
if (isNull _thing || {!alive _thing}) exitWith {
    ["PING", [_spot]] call LODESTAR_fnc_send;
    ["Spot marked", format ["Grid %1. No enemy there.", mapGridPosition _place], "accept"] call LODESTAR_fnc_toast;
};
private _person = _thing isKindOf "CAManBase";
private _crew = if (_person) then {[_thing]} else {crew _thing select {alive _x}};
private _config = configOf _thing;
private _theirs = if (_crew isEqualTo []) then {[east, west, independent, civilian] param [getNumber (_config >> "side"), civilian]} else {side group (_crew select 0)};
if (_side == _theirs || {_side getFriend _theirs >= 0.6}) exitWith {hint "That is not an enemy."};
private _type = switch (true) do {
    case (_person): {"infantry"};
    case (_thing isKindOf "Air"): {"air"};
    case (_thing isKindOf "StaticWeapon"): {"static"};
    case (_thing isKindOf "Tank" || {_thing isKindOf "Wheeled_APC_F"}): {"armour"};
    default {"vehicle"};
};
private _name = if (_person) then {"1"} else {getText (_config >> "displayName") select [0, 20]};
if (_name == "") then {_name = "1"};
["CONTACT", [_type, _spot, _name, ["", "Empty"] select (_crew isEqualTo []), [], _thing]] call LODESTAR_fnc_send;
["Marked for everyone", format ["%1 %2, grid %3", _name, _type, mapGridPosition _place], "accept"] call LODESTAR_fnc_toast;
