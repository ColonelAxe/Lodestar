#include "..\..\shared.hpp"
// Twice a second: the last three seconds tick, the end has a sound, and a few seconds later the timer is gone.
private _loud = ["sound"] call LODESTAR_fnc_pref && {[player] call LODESTAR_fnc_deviceKind != ""};
private _count = 99;
{
    _x params ["_left", "", "_id"];
    if (_left < -6) then {
        LODESTAR_records deleteAt _id;
        continue;
    };
    private _record = LODESTAR_records get _id;
    if (_left <= 0 && {!(_record param [7, false])}) then {
        _record set [7, true];
        if (_loud) then {playSound "LODESTAR_timer"};
    };
    if (_left > 0) then {_count = _count min ceil _left};
} forEach call LODESTAR_fnc_timers;
if (_count <= 3 && {_count != LODESTAR_lastCount} && {_loud}) then {playSound "LODESTAR_click"};
LODESTAR_lastCount = _count;
