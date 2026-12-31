#include "..\..\shared.hpp"
// Server: sends a record to everyone on this side who may see it: [side, record, change]
params ["_side", "_record", ["_change", "NEW"]];
private _out = [_record] call LODESTAR_fnc_outgoing;
private _to = (call LODESTAR_fnc_players) select {side group _x == _side && {[_x, _record] call LODESTAR_fnc_canSee}};
if (hasInterface && {player in _to}) then {
    _to = _to - [player];
    // A frame later, so it counts as coming from this machine and not from the sender.
    [LODESTAR_fnc_receive, [_out, _change]] call CBA_fnc_execNextFrame;
};
if (_to isNotEqualTo []) then {[_out, _change] remoteExecCall ["LODESTAR_fnc_receive", _to]};
