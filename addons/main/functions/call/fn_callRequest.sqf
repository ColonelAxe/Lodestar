#include "..\..\shared.hpp"
// Server only. A player calls, answers or hangs up: [unit, "CALL", "ANSWER", "SPOT" or "END", post id, player or call id, place ASL, heading]
if (!isServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_what", "", [""]], ["_id", -1, [0, objNull]], ["_place", [0, 0, 0], [[]], 3], ["_heading", 0, [0]]];
if (isNull _unit || {!alive _unit}) exitWith {};
if (isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != owner _unit}) exitWith {};
if (isNil "LODESTAR_calls") then {LODESTAR_calls = []};
private _refuse = {
    if (hasInterface && {_unit == player}) then {hint _this} else {[_this, "REFUSED"] remoteExecCall ["LODESTAR_fnc_receive", _unit]};
};
if (_what == "CALL") exitWith {
    private _post = if (_id isEqualType 0) then {(missionNamespace getVariable ["LODESTAR_posts", []]) param [_id, []]} else {[]};
    if (_post isNotEqualTo [] && {[_unit, _post] call LODESTAR_fnc_callAt}) exitWith {"You are standing there already." call _refuse};
    if ([_unit] call LODESTAR_fnc_deviceKind == "" && {LODESTAR_posts findIf {[_unit, _x] call LODESTAR_fnc_callAt} < 0}) exitWith {"You need a tablet or wrist terminal to call." call _refuse};
    private _problem = [_unit, _id] call LODESTAR_fnc_startCall;
    if (_problem != "") then {_problem call _refuse};
};
private _index = LODESTAR_calls findIf {(_x select CALL_ID) isEqualTo _id};
if (_index < 0) exitWith {};
private _call = LODESTAR_calls select _index;
private _target = _call select CALL_POST;
private _there = [_unit, _target] call LODESTAR_fnc_callThere;
private _valid = {(_place + [_heading]) isEqualTypeAll 0 && {(_place + [_heading]) findIf {!finite _x} < 0} && {_place distance getPosASL _unit < 12}};
if (_what == "END" && {_there || {_unit == _call select CALL_WHO}}) exitWith {
    LODESTAR_calls deleteAt _index;
    publicVariable "LODESTAR_calls";
};
// Between two players: where the other one stands, seen from this one. Again after they walked on.
if (_what == "SPOT" && {_target isEqualType objNull} && {_call select CALL_STATE == "LIVE"} && {_there || {_unit == _call select CALL_WHO}}) exitWith {
    if !(call _valid) exitWith {};
    if (_there) then {
        _call set [CALL_PLACE, _place];
        _call set [CALL_HEADING, _heading];
    } else {
        _call set [CALL_BACK, [_place, _heading]];
    };
    publicVariable "LODESTAR_calls";
};
if (_what == "ANSWER" && {_there} && {_call select CALL_STATE == "RING"}) then {
    if !(call _valid) exitWith {};
    _call set [CALL_STATE, "LIVE"];
    _call set [CALL_PLACE, _place];
    _call set [CALL_HEADING, _heading];
    _call set [CALL_SINCE, CBA_missionTime];
    publicVariable "LODESTAR_calls";
    ["CALL", [_target] call LODESTAR_fnc_callName, side group _unit] call LODESTAR_fnc_kitEvent;
};
