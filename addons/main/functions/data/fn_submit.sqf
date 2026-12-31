#include "..\..\shared.hpp"
// Server only. A player sends something: [unit, kind, data]. Everything in it is checked here.
if (!isServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_kind", "", [""]], ["_data", [], [[]]]];
if (isNull _unit || {!alive _unit}) exitWith {};
// Nobody can send in someone else's name.
if (isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != owner _unit}) exitWith {};
// The sender always hears why something was not sent, and the log keeps it.
private _done = false;
private _refuse = {
    diag_log text format ["[Lodestar] %1 from %2 refused: %3", _kind, name _unit, _this];
    if (!_quiet) then {
        if (hasInterface && {_unit == player}) then {hint _this} else {[_this, "REFUSED"] remoteExecCall ["LODESTAR_fnc_receive", _unit]};
    };
};
private _quiet = _kind == "CALLSIGN"; // sent again by itself
if (diag_tickTime - (_unit getVariable ["LODESTAR_lastSend", -1]) < 0.15) exitWith {"Not sent, that was too fast. Try again." call _refuse};
_unit setVariable ["LODESTAR_lastSend", diag_tickTime];

private _side = side group _unit;
private _leader = [_unit] call LODESTAR_fnc_isLeader;
private _validPosition = {
    _this isEqualType [] && {count _this >= 2} && {(_this select [0, 2]) isEqualTypeAll 0} && {finite (_this select 0)} && {finite (_this select 1)}
};
private _validColour = {_this in COLOURS || {isClass (configFile >> "CfgMarkerColors" >> _this)}};
private _clean = {(_this select [0, MAX_TEXT]) trim [" ", 0]};
private _tell = {([_side] + _this) call LODESTAR_fnc_tellSide};
private _stored = {
    // Finds a record of the sender's own side.
    private _entry = LODESTAR_store getOrDefault [_this, []];
    if (_entry isEqualTo [] || {_entry select 0 != _side}) exitWith {[]};
    _entry select 1
};

private _marker = {
    params [["_type", "", [""]], ["_position", [], [[]]], ["_colour", "gold", [""]], ["_label", "", [""]], ["_direction", 0, [0]]];
    if (!(_type in MARKERS) && {!isClass (configFile >> "CfgMarkers" >> _type)}) exitWith {[]};
    if (!(_colour call _validColour) || {!(_position call _validPosition)} || {!finite _direction}) exitWith {[]};
    [_type, _position select [0, 2], _colour, (_label call _clean) select [0, 40], _direction % 360]
};

private _photo = {
    // Returns the photo, or [] when something in it is wrong.
    params [["_place", [], [[]]], ["_from", [], [[]]], ["_direction", [], [[]]], ["_fov", 0.75, [0]], ["_vision", 0, [0]], ["_seen", [], [[]]], ["_note", "", [""]]];
    if (!(_place call _validPosition) || {count _from != 3} || {count _direction != 3} || {!((_from + _direction) isEqualTypeAll 0)} || {(_from + _direction) findIf {!finite _x} >= 0}) exitWith {[]};
    if (vectorMagnitude _direction < 0.5 || {!finite _fov} || {!(_vision in [0, 1, 2])}) exitWith {[]};
    _seen = (_seen select [0, MAX_SEEN]) select {_x isEqualTypeArray ["", 0, 0, 0] && {finite (_x select 1)} && {finite (_x select 2)} && {finite (_x select 3)}};
    [_place select [0, 2], _from, vectorNormalized _direction, 0.02 max _fov min 1.2, _vision, _seen apply {[_x select 0 select [0, 30], 0 max (_x select 1) min 1, 0 max (_x select 2) min 1, _x select 3]}, _note call _clean]
};

private _marked = objNull;
private _checked = switch (_kind) do {
    case "PHOTO": {_data call _photo};
    case "MESSAGE": {
        _data params [["_channel", "", [""]], ["_target", grpNull, [grpNull, ""]], ["_text", "", [""]], ["_position", [], [[]]]];
        _text = _text call _clean;
        if (_text == "" || {!(_channel in ["ALL", "LEADERS", "GROUP", "PLAYER"])}) exitWith {[]};
        if (_channel == "GROUP" && {!(_target isEqualType grpNull) || {isNull _target} || {side _target != _side}}) exitWith {[]};
        private _name = "";
        if (_channel == "PLAYER") then {
            private _people = (call LODESTAR_fnc_players) select {_x != _unit && {side group _x == _side} && {_target isEqualTo getPlayerUID _x}};
            if (_people isNotEqualTo []) then {_name = name (_people select 0)};
        };
        if (_channel == "PLAYER" && {_name == ""}) exitWith {[]};
        if !(_position call _validPosition) then {_position = []};
        [_channel, _target, _text, _position select [0, 2], getPlayerUID _unit, _name]
    };
    case "ORDER": {
        _data params [["_target", grpNull, [grpNull]], ["_task", "", [""]], ["_position", [], [[]]], ["_note", "", [""]], ["_table", false, [false]]];
        // From the 3D table: whoever stands at the command post, or only leaders, as the server chose.
        if (_table) then {
            private _who = missionNamespace getVariable ["LODESTAR_tableOrders", 2];
            _table = (_who == 2 || {_who == 1 && {_leader}}) && {LODESTAR_posts findIf {
                _x select POST_NAME != "" && {([_unit, _x] call LODESTAR_fnc_canUse) == ""} && {(_x select POST_SCREENS) findIf {_x select SCR_SURFACE == TABLE_SURFACE} >= 0}
            } >= 0};
        };
        if (!_table && {!_leader} && {!(missionNamespace getVariable ["LODESTAR_ordersByAll", false])}) exitWith {[]};
        if (isNull _target || {side _target != _side} || {!(_position call _validPosition)}) exitWith {[]};
        if !(_task in ["Move", "Attack", "Defend", "Recon", "Regroup"]) exitWith {[]};
        [_target, groupId _target, _task, _position select [0, 2], _note call _clean, "NEW"]
    };
    case "CONTACT": {
        _data params [["_type", "", [""]], ["_position", [], [[]]], ["_strength", "", [""]], ["_note", "", [""]], ["_picture", [], [[]]], ["_thing", objNull, [objNull]]];
        if (!(_type in ["infantry", "vehicle", "armour", "air", "static", "unknown"]) || {!(_position call _validPosition)}) exitWith {[]};
        // The same one marked again moves, it doesn't double.
        if (!isNull _thing && {_thing distance2D _position < 200}) then {_marked = _thing};
        [_type, _position select [0, 2], _strength select [0, 20], _note call _clean, if (_picture isEqualTo []) then {[]} else {_picture call _photo}]
    };
    case "PING": {
        _data params [["_position", [], [[]]]];
        if !(_position call _validPosition) exitWith {[]};
        [_position select [0, 2]]
    };
    case "LINE": {
        _data params [["_points", [], [[]]], ["_colour", "gold", [""]], ["_shape", "line", [""]]];
        if (count _points < 2 || {count _points > MAX_POINTS} || {_points findIf {!(_x call _validPosition)} >= 0}) exitWith {[]};
        if (!(_colour call _validColour) || {!(_shape in SHAPES)}) exitWith {[]};
        [_points apply {_x select [0, 2]}, _colour, _shape]
    };
    case "TIMER": {
        // Everyone on the side sees it, or only the sender's own group.
        _data params [["_label", "", [""]], ["_seconds", 0, [0]], ["_ours", false, [false]]];
        if (!([_unit] call LODESTAR_fnc_operator) || {!finite _seconds} || {_seconds < 5} || {_seconds > 7200}) exitWith {[]};
        _label = (_label call _clean) select [0, 24];
        [[_label, "Timer"] select (_label == ""), round _seconds, CBA_missionTime + round _seconds, [grpNull, group _unit] select _ours]
    };
    case "MARKER": {_data call _marker};
    case "MARKER_EDIT": {
        private _record = (_data param [0, -1, [0]]) call _stored;
        if (_record isEqualTo [] || {_record select REC_KIND != "MARKER"}) exitWith {[]};
        if (!_leader && {_record select REC_GROUP != group _unit}) exitWith {[]};
        private _new = (_data select [1, 5]) call _marker;
        if (_new isEqualTo []) exitWith {[]};
        _record set [REC_DATA, _new];
        _done = true;
        [_record, "STATE"] call _tell;
        []
    };
    case "ORDER_STATE": {
        _data params [["_id", -1, [0]], ["_state", "", [""]]];
        private _record = _id call _stored;
        if (_record isEqualTo [] || {_record select REC_KIND != "ORDER"} || {!(_state in ["ACCEPTED", "DONE"])}) exitWith {[]};
        // The group that got the order, or the one who gave it.
        if !(group _unit in [_record select REC_DATA select 0, _record select REC_GROUP]) exitWith {[]};
        _record select REC_DATA set [ORDER_STATE, _state];
        _done = true;
        [_record, "STATE"] call _tell;
        if (_state == "DONE") then {["ORDER", _record select REC_DATA select 1, _side] call LODESTAR_fnc_kitEvent};
        []
    };
    case "REMOVE": {
        _data params [["_id", -1, [0]]];
        private _record = _id call _stored;
        if (_record isEqualTo [] || {_record select REC_KIND == "MESSAGE"}) exitWith {[]};
        if (!_leader && {_record select REC_GROUP != group _unit}) exitWith {[]};
        LODESTAR_store deleteAt _id;
        _done = true;
        [_record, "REMOVE"] call _tell;
        []
    };
    case "CALLSIGN": {
        _data params [["_name", "", [""]]];
        _unit setVariable ["LODESTAR_callsign", [_name] call LODESTAR_fnc_cleanName, true];
        _done = true;
        []
    };
    case "GROUP_NAME": {
        _data params [["_name", "", [""]]];
        _name = [_name] call LODESTAR_fnc_cleanName;
        // Two groups with one name would share a conversation.
        if (!_leader || {_name == ""} || {allGroups findIf {side _x == _side && {_x != group _unit} && {groupId _x == _name}} >= 0}) exitWith {[]};
        group _unit setGroupIdGlobal [_name];
        _done = true;
        []
    };
    default {[]};
};
if (_done) exitWith {};
if (_checked isEqualTo []) exitWith {
    (switch (_kind) do {
        case "MESSAGE": {"Message not sent. That group or player can't be reached."};
        case "ORDER": {"Order not sent. Only group leaders can give orders."};
        case "TIMER": {"Timer not started. Group leaders and people at the command post can."};
        case "GROUP_NAME": {"Only the group leader can change this, to a name no other group has."};
        default {"The command post refused this change."};
    }) call _refuse;
};

private _record = [LODESTAR_nextRecord, _kind, [dayTime, "HH:MM"] call BIS_fnc_timeToString, [_unit] call LODESTAR_fnc_callsign, group _unit, _checked];
LODESTAR_nextRecord = LODESTAR_nextRecord + 1;
diag_log text format ["[Lodestar] %1 %2 from %3 shared.", _kind, _record select REC_ID, name _unit];
private _before = -1;
if (!isNull _marked) then {
    {if (_y select 0 == _side && {(_y param [2, objNull]) isEqualTo _marked}) then {_before = _x}} forEach LODESTAR_store;
    if (_before >= 0) then {[(LODESTAR_store deleteAt _before) select 1, "REMOVE"] call _tell};
};
[_record, ["NEW", "MOVED"] select (_before >= 0)] call _tell;
if (_kind == "PING") exitWith {}; // gone in seconds, so late joiners don't need it

LODESTAR_store set [_record select REC_ID, [_side, _record, _marked]];
// Keep the newest records of each kind, so a long mission stays light.
private _ids = keys LODESTAR_store select {
    (LODESTAR_store get _x) params ["_otherSide", "_other"];
    _otherSide == _side && {_other select REC_KIND == _kind}
};
if (count _ids > (switch (_kind) do {case "MESSAGE"; case "MARKER": {150}; case "TIMER": {6}; default {60}})) then {
    _ids sort true;
    private _old = (LODESTAR_store deleteAt (_ids select 0)) select 1;
    [_old, "REMOVE"] call _tell;
};

// An order from the 3D table always moves a squad without players. Other orders only when the server wants that.
if (_kind == "ORDER" && {_data param [4, false, [false]] || {missionNamespace getVariable ["LODESTAR_aiOrders", false]}}) then {
    [_side, _record] call LODESTAR_fnc_moveSquad;
};
