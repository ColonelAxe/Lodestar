// Server only. Something happened in Lodestar that a When module may wait for: [kind, name, side]
// Scripts can listen too: ["LODESTAR_event", {params ["_kind", "_name", "_side"]; ...}] call CBA_fnc_addEventHandler;
params ["_kind", ["_name", ""], ["_side", sideUnknown]];
["LODESTAR_event", [_kind, _name, _side]] call CBA_fnc_localEvent;
private _number = ["SENSOR", "CALL", "BOX", "PLACE", "TIMER", "ORDER"] find _kind;
if (_number < 0) exitWith {};
_number = _number + 5; // the same order as in the list of the module
{
    private _wanted = toLowerANSI ((_x getVariable ["LODESTAR_whenText", ""]) trim [" ", 0]);
    if (
        _x getVariable ["LODESTAR_when", 0] == _number
        && {_wanted in ["", toLowerANSI _name]}
        && {_side == [_x getVariable ["LODESTAR_whenSide", 0]] call LODESTAR_fnc_kitSide}
        && {!(_x getVariable ["LODESTAR_happened", false]) || {_x getVariable ["LODESTAR_whenRepeat", 0] == 1}}
    ) then {[_x] call LODESTAR_fnc_kitFire};
} forEach (missionNamespace getVariable ["LODESTAR_whens", []]);
