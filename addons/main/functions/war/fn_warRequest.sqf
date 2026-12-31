#include "..\..\shared.hpp"
// Server only. Leaders and people at a command post steer the campaign: [unit, action, data]
//   START [name], CONTINUE [id], END, LEAVE_OUT, ZONE [name, position, radius, state], NEXT [text, position]
if (!isServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_what", "", [""]], ["_data", [], [[]]]];
if (isNull _unit || {!alive _unit}) exitWith {};
if (isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != owner _unit}) exitWith {};
private _refuse = {
    if (hasInterface && {_unit == player}) then {hint _this} else {[_this, "REFUSED"] remoteExecCall ["LODESTAR_fnc_receive", _unit]};
};
if !([_unit] call LODESTAR_fnc_operator) exitWith {"Only group leaders and people at the command post can change the campaign." call _refuse};
private _side = side group _unit;
private _number = ([west, east, independent, civilian] find _side) + 1;
if (_number < 1) exitWith {};
private _war = [_side] call LODESTAR_fnc_war;
private _words = {(_this select 0 select [0, _this select 1]) trim [" ", 0]};

switch (_what) do {
    case "START": {
        _data params [["_name", "", [""]]];
        _name = [_name, 30] call _words;
        if (_name == "" || {_war isNotEqualTo []}) exitWith {};
        private _id = 1 + selectMax ([0] + (LODESTAR_wars apply {_x select WAR_ID}));
        systemTime params ["_year", "_month", "_day"];
        LODESTAR_wars pushBack [_id, _name, _number, format ["%1-%2-%3", _year, (["", "0"] select (_month < 10)) + str _month, (["", "0"] select (_day < 10)) + str _day], [], [], [], ["", "", []], true];
        // The oldest that ended makes room.
        if (count LODESTAR_wars > 8) then {
            private _old = LODESTAR_wars findIf {!(_x select WAR_ON)};
            if (_old >= 0) then {LODESTAR_wars deleteAt _old};
        };
        call LODESTAR_fnc_warShare;
    };
    case "CONTINUE": {
        _data params [["_id", -1, [0]]];
        private _index = LODESTAR_wars findIf {_x select WAR_ID == _id && {_x select WAR_SIDE == _number}};
        if (_index < 0 || {_war isNotEqualTo []}) exitWith {};
        LODESTAR_wars select _index set [WAR_ON, true];
        call LODESTAR_fnc_warShare;
    };
    case "END": {
        if (_war isEqualTo []) exitWith {};
        call LODESTAR_fnc_warSave;
        _war set [WAR_ON, false];
        call LODESTAR_fnc_warShare;
    };
    case "LEAVE_OUT": {
        // Everything of this mission goes, and nothing more is written.
        if (_war isEqualTo []) exitWith {};
        private _id = _war select WAR_ID;
        private _before = LODESTAR_warNow getOrDefault [_id, []];
        if (_before isEqualTo ["OUT"]) exitWith {};
        if (_before isNotEqualTo []) then {
            _before params ["_ground", "_fallen", "_next"];
            _war set [WAR_GROUND, _ground];
            _war set [WAR_FALLEN, _fallen];
            _war set [WAR_NEXT, _next];
            (_war select WAR_OPS) deleteAt (count (_war select WAR_OPS) - 1);
        };
        LODESTAR_warNow set [_id, ["OUT"]];
        call LODESTAR_fnc_warShare;
    };
    case "ZONE": {
        _data params [["_name", "", [""]], ["_position", [], [[]]], ["_radius", 200, [0]], ["_state", "", [""]]];
        if (count _position < 2 || {!((_position select [0, 2]) isEqualTypeAll 0)} || {!finite _radius} || {!finite (_position select 0)} || {!finite (_position select 1)}) exitWith {};
        if (_war isEqualTo []) exitWith {"No campaign is running." call _refuse};
        if (LODESTAR_warNow getOrDefault [_war select WAR_ID, []] isEqualTo ["OUT"]) exitWith {"This mission does not count for the campaign." call _refuse};
        [_side, _name, _position, _radius, _state] call LODESTAR_fnc_warZone;
    };
    case "NEXT": {
        _data params [["_text", "", [""]], ["_position", [], [[]]]];
        if (_war isEqualTo [] || {count _position == 1} || {_position isNotEqualTo [] && {!((_position select [0, 2]) isEqualTypeAll 0)}}) exitWith {};
        if ([_war] call LODESTAR_fnc_warStart isEqualTo []) exitWith {"This mission does not count for the campaign." call _refuse};
        _war set [WAR_NEXT, [[_text, 80] call _words, worldName, _position select [0, 2]]];
        call LODESTAR_fnc_warShare;
    };
};
