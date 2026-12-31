#include "..\..\shared.hpp"
// Player side. The server sends a new, changed or removed record.
params ["_record", ["_change", "NEW"]];
if (!hasInterface || {isNil "LODESTAR_records"}) exitWith {};
// Only the server may send these.
if (isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != 2}) exitWith {};

if (_change == "REFUSED") exitWith {hint _record};
if (_change == "SYNC") exitWith {
    {
        if (_x select REC_KIND == "TIMER") then {_x select REC_DATA set [2, (_x select REC_DATA select 2) + CBA_missionTime]};
        LODESTAR_records set [_x select REC_ID, _x];
    } forEach _record;
    call LODESTAR_fnc_refreshDevice;
};
private _id = _record select REC_ID;
if (_change == "REMOVE") exitWith {
    LODESTAR_records deleteAt _id;
    call LODESTAR_fnc_refreshDevice;
};
_record = +_record;
_record set [6, CBA_missionTime];
LODESTAR_records set [_id, _record];

_record params ["", "_kind", "", "_author", "_group", "_data"];
if (_kind == "TIMER") then {_data set [2, (_data select 2) + CBA_missionTime]};
private _mine = _group == group player && {_author == [player] call LODESTAR_fnc_callsign};
if (_kind == "ALERT") then {
    // The newest alert of a sensor replaces the one before.
    {
        private _other = LODESTAR_records get _x;
        if (_x != _id && {_other select REC_KIND == "ALERT"} && {_other select REC_DATA select 0 == _data select 0}) then {LODESTAR_records deleteAt _x};
    } forEach keys LODESTAR_records;
    // It sounds in the command post, for everyone who stands there.
    {
        private _post = _x;
        private _near = (_post select POST_OBJECTS) select {alive _x && {player distance _x < 40}};
        if (_post select POST_NAME != "" && {_near isNotEqualTo []} && {_post select POST_SIDE in [sideUnknown, side group player]}) then {(_near select 0) say3D ["LODESTAR_sensor", 40]};
    } forEach (missionNamespace getVariable ["LODESTAR_posts", []]);
};
// Someone without a device sees and hears nothing.
private _equipped = [player] call LODESTAR_fnc_deviceKind != "";
if (_equipped) then {
    switch (_kind) do {
        case "MESSAGE": {
            private _channel = [_record] call LODESTAR_fnc_channelOf;
            private _device = uiNamespace getVariable ["LODESTAR_device", displayNull];
            private _reading = !isNull _device && {_device getVariable ["LODESTAR_page", ""] == "COMMS"} && {(_device getVariable "LODESTAR_data") getOrDefault ["channel", ""] == _channel};
            if (!_mine && {!_reading}) then {
                LODESTAR_unread set [_channel, (LODESTAR_unread getOrDefault [_channel, 0]) + 1];
                LODESTAR_lastChannel = _channel;
                private _to = switch (_data select 0) do {
                    case "ALL": {"to everyone"};
                    case "LEADERS": {"to leaders"};
                    case "PLAYER": {"to you"};
                    default {"to your group"};
                };
                [format ["%1, %2", _author, _to], _data select 2, "message"] call LODESTAR_fnc_toast;
            };
        };
        case "ORDER": {
            _data params ["_target", "_targetName", "_task", "_position", "_note", "_state"];
            private _forUs = _target == group player;
            if (_change == "NEW" && {_forUs}) then {
                private _text = format ["%1 at grid %2.", _task, mapGridPosition _position];
                if (_note != "") then {_text = format ["%1 %2", _text, _note]};
                [format ["Order from %1", _author], _text, "order"] call LODESTAR_fnc_toast;
            };
            if (_change == "STATE" && {_mine} && {!_forUs}) then {
                [_targetName, ["Order done", "Order accepted"] select (_state == "ACCEPTED"), "accept"] call LODESTAR_fnc_toast;
            };
        };
        case "LINE": {
            // Whoever flies hears about a new flight path, and gets it when they have none yet.
            if (_change == "NEW" && {_data param [2, "line"] == "route"} && {objectParent player isKindOf "Air"} && {[player] call LODESTAR_fnc_seat != ""}) then {
                if (LODESTAR_route < 0) then {[_id] call LODESTAR_fnc_setRoute};
                if (!_mine) then {[format ["Flight path from %1", _author], format ["%1 points. %2", count (_data select 0), ["Choose it on the Flight page.", "It is on your cockpit screen."] select (LODESTAR_route == _id)], "order"] call LODESTAR_fnc_toast};
            };
        };
        case "ALERT": {
            // For leaders, whoever is at a command post, and the group that placed it. The others see it on the map.
            if (_data param [3, grpNull] == group player || {[player] call LODESTAR_fnc_operator}) then {
                [format ["Movement, %1", _data select 0], format ["%1 at grid %2", _data select 2, mapGridPosition (_data select 1)], "sensor"] call LODESTAR_fnc_toast;
            };
        };
        case "TIMER": {
            _data params ["_label", "_seconds"];
            if (!_mine) then {[format ["Timer from %1", _author], format ["%1 in %2.", _label, [_seconds] call LODESTAR_fnc_clock], "accept"] call LODESTAR_fnc_toast};
        };
        case "PHOTO": {
            if (!_mine) then {
                [format ["Photo from %1", _author], [_data select 6, format ["Grid %1. Open it in Photos.", mapGridPosition (_data select 0)]] select (_data select 6 == ""), "message"] call LODESTAR_fnc_toast;
            };
        };
        case "BLACKBOX": {
            if (_change == "NEW") then {
                [format ["Black box of %1", _data select 0], "Read out. On your tablet: Reports, Black box, then Play on the holo table or on the map.", "order"] call LODESTAR_fnc_toast;
            };
        };
        case "CONTACT": {
            if (!_mine && {_change == "NEW"}) then {
                [format ["Contact, %1", _author], format ["%1 %2 at grid %3%4", _data select 2, _data select 0, mapGridPosition (_data select 1), [". With photo.", ""] select (_data param [4, []] isEqualTo [])], "contact"] call LODESTAR_fnc_toast;
            };
        };
    };
};
call LODESTAR_fnc_refreshDevice;
