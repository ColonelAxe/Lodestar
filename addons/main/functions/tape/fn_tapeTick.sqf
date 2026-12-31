#include "..\..\shared.hpp"
// Server only, ten times a second: every helmet writes its recorder every two seconds, a few people at a time.
private _who = missionNamespace getVariable ["LODESTAR_blackBox", 2];
if (_who == 0) exitWith {};
if (LODESTAR_tapeQueue isEqualTo []) then {
    if (CBA_missionTime < LODESTAR_tapeNext) exitWith {};
    LODESTAR_tapeNext = CBA_missionTime + 2;
    private _players = (call LODESTAR_fnc_players) select {alive _x};
    LODESTAR_tapeQueue = +_players;
    if (_who == 2 && {count _players < MAX_TAPES}) then {
        private _sides = _players apply {side group _x};
        _sides = _sides arrayIntersect _sides;
        private _others = (allUnits - _players) select {alive _x && {side group _x in _sides} && {!unitIsUAV vehicle _x}};
        LODESTAR_tapeQueue append (_others select [0, MAX_TAPES - count _players]);
    };
    LODESTAR_tapeShare = ceil (count LODESTAR_tapeQueue / 18) max 1;
};
{[_x] call LODESTAR_fnc_tapeSample} forEach (LODESTAR_tapeQueue select [0, LODESTAR_tapeShare]);
LODESTAR_tapeQueue = LODESTAR_tapeQueue select [LODESTAR_tapeShare, 1000];
