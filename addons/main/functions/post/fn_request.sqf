#include "..\..\shared.hpp"
// Server only. A player asks to change a screen: [unit, post id, action, screen number, value, field].
if (!isServer) exitWith {};
params [
    ["_unit", objNull, [objNull]],
    ["_id", -1, [0]],
    ["_action", "", [""]],
    ["_index", -1, [0]],
    ["_value", [], [[]]],
    ["_number", 0, [0]]
];
if (isNull _unit) exitWith {};
// Nobody can send a request in someone else's name.
if (isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != owner _unit}) exitWith {};

private _posts = missionNamespace getVariable ["LODESTAR_posts", []];
if (_id < 0 || {_id >= count _posts}) exitWith {};
private _post = _posts select _id;
if (([_unit, _post] call LODESTAR_fnc_canUse) != "") exitWith {};
private _screens = _post select POST_SCREENS;
if (_index < 0 || {_index >= count _screens}) exitWith {};
private _screen = _screens select _index;
private _isTable = _screen select SCR_SURFACE == TABLE_SURFACE;
private _field = [_screen, _number] call LODESTAR_fnc_field;
if (_field isEqualTo []) exitWith {};

private _changed = switch (_action) do {
    case "MAP";
    case "STANDBY": {
        _field set [SCR_CONTENT, _action];
        true
    };
    case "VEHICLES";
    case "RADIO": {
        if (_isTable) exitWith {false};
        _field set [SCR_CONTENT, _action];
        true
    };
    case "CAMERA": {
        _value params [["_kind", "", [""]], ["_object", objNull, [objNull]], ["_label", "", [""]], ["_vision", 0, [0]], ["_which", [], [[]]]];
        private _still = _kind == "PHOTO";
        if (_isTable || {!_still && {isNull _object}} || {!(_kind in ["DRONE", "HELMET", "FIXED", "PHOTO"])} || {!(_vision in [0, 1, 2])}) exitWith {false};
        // Only cameras of the player's own side.
        private _side = side group _unit;
        private _pose = [];
        private _allowed = switch (_kind) do {
            case "PHOTO": {
                (LODESTAR_store getOrDefault [_which param [0, -1, [0]], [sideUnknown, []]]) params ["_owner", "_record"];
                if (_record isEqualTo [] || {_owner != _side}) exitWith {false};
                private _photo = if (_record select REC_KIND == "PHOTO") then {_record select REC_DATA} else {(_record select REC_DATA) param [4, []]};
                if (_record select REC_KIND in ["PHOTO", "CONTACT"] && {_photo isNotEqualTo []}) then {_pose = _photo select [1, 3]};
                _pose isNotEqualTo []
            };
            case "DRONE": {unitIsUAV _object && {side _object == _side}};
            case "HELMET": {_object isKindOf "Man" && {side group _object == _side}};
            default {(missionNamespace getVariable ["LODESTAR_cameras", []]) findIf {_x select 0 == _object && {_x select 2 in [sideUnknown, _side]}} >= 0};
        };
        if (!_allowed) exitWith {false};
        _field set [SCR_CONTENT, "CAMERA"];
        _field set [SCR_SOURCE, [_kind, _object, _label select [0, 60], _vision, _pose]];
        true
    };
    case "VISION": {
        _value params [["_vision", 0, [0]]];
        if (_field select SCR_CONTENT != "CAMERA" || {!(_vision in [0, 1, 2])}) exitWith {false};
        private _source = +(_field select SCR_SOURCE);
        _source set [SRC_VISION, _vision];
        _field set [SCR_SOURCE, _source];
        true
    };
    case "VIEW": {
        _value params [["_x", 0, [0]], ["_y", 0, [0]], ["_metres", 0, [0]]];
        if (!finite _x || {!finite _y} || {!finite _metres}) exitWith {false};
        _field set [SCR_CONTENT, "MAP"];
        _field set [SCR_CENTRE, [0 max _x min worldSize, 0 max _y min worldSize]];
        _field set [SCR_METRES, MIN_METRES max _metres min (worldSize * 2)];
        true
    };
    case "ALL_MAP": {
        private _centre = +(_field select SCR_CENTRE);
        private _metres = _field select SCR_METRES;
        {
            _x set [SCR_CONTENT, "MAP"];
            _x set [SCR_FIELDS, []];
            _x set [SCR_CENTRE, +_centre];
            _x set [SCR_METRES, _metres];
        } forEach _screens;
        true
    };
    case "ALL_STANDBY": {
        {_x set [SCR_CONTENT, "STANDBY"]; _x set [SCR_FIELDS, []]} forEach _screens;
        true
    };
    case "FIELDS": {
        // How many things this screen shows at once.
        _value params [["_count", 0, [0]]];
        if (_isTable || {!(_count in [1, 2, 4])}) exitWith {false};
        private _fields = (_screen select SCR_FIELDS) select [0, _count - 1];
        while {count _fields < _count - 1} do {
            _fields pushBack [objNull, 0, "", "STANDBY", +(_screen select SCR_CENTRE), _screen select SCR_METRES, ["", objNull, "", 0]];
        };
        _screen set [SCR_FIELDS, _fields];
        true
    };
    case "TABLE": {
        // Fit the 3D picture to the table: [bigger or smaller, higher or lower], in metres.
        _value params [["_grow", 0, [0]], ["_raise", 0, [0]]];
        if (!_isTable || {!finite _grow} || {!finite _raise}) exitWith {false};
        _screen set [SCR_SIZE, 0.4 max ((_screen select SCR_SIZE) + _grow) min 6];
        _screen set [SCR_LIFT, -3 max ((_screen select SCR_LIFT) + _raise) min 3];
        true
    };
    case "THREAT": {
        // For the whole side.
        [side group _unit, _value param [0, 0, [0]], [_unit] call LODESTAR_fnc_callsign] call LODESTAR_fnc_setThreat;
        false
    };
    case "RESTART": {
        // For everyone at this command post.
        [_id, "MANUAL"] call LODESTAR_fnc_rebootPost;
        false
    };
    case "SURFACE": {
        // Next part of the same object that no other screen uses.
        if (_isTable) exitWith {false};
        private _object = _screen select SCR_OBJECT;
        private _current = _screen select SCR_SURFACE;
        private _total = count getObjectTextures _object;
        private _used = (_screens select {_x select SCR_OBJECT == _object}) apply {_x select SCR_SURFACE};
        private _next = -1;
        for "_step" from 1 to (_total - 1) do {
            private _try = (_current + _step) % _total;
            if !(_try in _used) exitWith {_next = _try};
        };
        if (_next < 0) exitWith {false};
        _screen set [SCR_SURFACE, _next];
        true
    };
    default {false};
};
if (_changed) then {publicVariable "LODESTAR_posts"};
