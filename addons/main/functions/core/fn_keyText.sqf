// The player's current key for one of our actions, in words.
params ["_action"];
private _entry = ["Lodestar", _action] call CBA_fnc_getKeybind;
if (isNil "_entry") exitWith {"its key"};
(_entry select 5) params [["_key", -1], ["_modifiers", [false, false, false]]];
if (_key <= 0) exitWith {"its key (not set)"};
private _parts = [];
{if (_modifiers param [_forEachIndex, false]) then {_parts pushBack _x}} forEach ["Shift", "Ctrl", "Alt"];
_parts pushBack ((keyName _key) trim ["""", 0]);
_parts joinString "+"
