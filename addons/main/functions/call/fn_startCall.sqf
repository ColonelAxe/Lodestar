#include "..\..\shared.hpp"
// Server only. Someone calls a command post or a player: [unit, post id or player]. Mission makers can let an AI commander call too.
// Returns "" or why not.
params [["_unit", objNull, [objNull]], ["_id", 0, [0, objNull]]];
if (!isServer) exitWith {"Only the server can do this."};
if (isNil "LODESTAR_calls") then {LODESTAR_calls = []};
private _busy = {
    params ["_person"];
    LODESTAR_calls findIf {_x select CALL_WHO == _person || {(_x select CALL_POST) isEqualTo _person}} >= 0
};
private _start = {
    LODESTAR_callCount = (missionNamespace getVariable ["LODESTAR_callCount", 0]) + 1;
    _unit setVariable ["LODESTAR_pose", [], true];
    LODESTAR_calls pushBack [LODESTAR_callCount, _unit, _id, "RING", [0, 0, 0], 0, CBA_missionTime, []];
    publicVariable "LODESTAR_calls";
};
if (_id isEqualType objNull) exitWith {
    private _name = [_id] call LODESTAR_fnc_callsign;
    if (!alive _unit) exitWith {"You can't call now."};
    if (!alive _id || {!isPlayer _id}) exitWith {"That player can't be called now."};
    if (_id == _unit) exitWith {"That is you."};
    if (side group _id != side group _unit) exitWith {"You can only call players on your own side."};
    if (lifeState _id == "INCAPACITATED" || {_id getVariable ["ACE_isUnconscious", false]}) exitWith {format ["%1 doesn't answer.", _name]};
    if ([_id] call LODESTAR_fnc_deviceKind == "") exitWith {format ["%1 has no tablet or wrist terminal.", _name]};
    if ([_unit] call _busy) exitWith {"You are in a call already."};
    if ([_id] call _busy) exitWith {format ["%1 is in another call.", _name]};
    _id setVariable ["LODESTAR_pose", [], true];
    call _start;
    ""
};
private _post = (missionNamespace getVariable ["LODESTAR_posts", []]) param [_id, []];
if (_post isEqualTo [] || {_post select POST_NAME == ""}) exitWith {"That command post is gone."};
if (!alive _unit) exitWith {"You can't call now."};
if !(_post select POST_SIDE in [sideUnknown, side group _unit]) exitWith {"That command post belongs to another side."};
if ([_unit] call _busy) exitWith {"You are in a call already."};
if (LODESTAR_calls findIf {(_x select CALL_POST) isEqualTo _id} >= 0) exitWith {format ["%1 is in another call.", _post select POST_NAME]};
call _start;
""
