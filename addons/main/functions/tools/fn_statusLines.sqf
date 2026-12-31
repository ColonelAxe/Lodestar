#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Short lines for the visor and the big screens: running timers, a hologram call and the threat level. [[text, colour], ...]
private _lines = ((call LODESTAR_fnc_timers) select {_x select 0 > -6} select [0, 2]) apply {
    _x params ["_left", "_label"];
    if (_left <= 0) then {[format ["%1: now", _label], [GOLD,1]]} else {[format ["%1  %2", [_left] call LODESTAR_fnc_clock, _label], [[ICE,1], [GOLD,1]] select (_left <= 10)]}
};
{
    _x params ["", "_who", "_number", "_state"];
    private _name = [_number] call LODESTAR_fnc_callName;
    private _person = _number isEqualType objNull;
    if (_who == player) then {_lines pushBack [format [["Calling %1", ["Hologram at %1", "Hologram call with %1"] select _person] select (_state == "LIVE"), _name], [HOLO,1]]} else {
        if (_state == "RING" && {[player, _number] call LODESTAR_fnc_callThere}) then {_lines pushBack [format ["Call from %1", [_who] call LODESTAR_fnc_callsign], [GOLD,1]]};
        if (_state == "LIVE" && {_number isEqualTo player}) then {_lines pushBack [format ["Hologram call with %1", [_who] call LODESTAR_fnc_callsign], [HOLO,1]]};
    };
} forEach (missionNamespace getVariable ["LODESTAR_calls", []]);
{
    if (_x select BOX_HOLDER == player) exitWith {
        ([player] call LODESTAR_fnc_tapeHome) params [["_post", "a command post"], ["_place", []]];
        _lines pushBack [format ["Bring %1's recorder to %2%3", _x select BOX_NAME, _post, if (_place isEqualTo []) then {""} else {format [", %1 m", round (player distance _place)]}], [GOLD,1]];
    };
} forEach (missionNamespace getVariable ["LODESTAR_boxes", []]);
private _level = [] call LODESTAR_fnc_threat;
if (_level > 0) then {
    ([_level] call LODESTAR_fnc_threatLook) params ["_name", "_colour"];
    _lines pushBack [format ["Threat: %1", toLowerANSI _name], _colour];
};
_lines
