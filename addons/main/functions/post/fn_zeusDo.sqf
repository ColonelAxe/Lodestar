#include "..\..\shared.hpp"
// Server only, after fn_zeus checked who asks: [unit, action, values].
if (!isServer || {isRemoteExecuted}) exitWith {};
params ["_unit", "_action", "_values"];
if (isNil "LODESTAR_posts") then {LODESTAR_posts = []};
if (isNil "LODESTAR_kits") then {LODESTAR_kits = createHashMap};
private _tell = {[_this] remoteExecCall ["LODESTAR_fnc_itemMoved", _unit]};
private _placeOk = {_this isEqualType [] && {count _this == 3} && {_this isEqualTypeAll 0} && {_this findIf {!finite _x} < 0}};

switch (_action) do {
    case "NEW": {
        _values params [["_name", "", [""]], ["_side", 0, [0]], ["_place", [], [[]]], ["_heading", 0, [0]], ["_fresh", true, [true]], ["_screens", 2, [0]], ["_table", true, [true]]];
        if !(_place call _placeOk) exitWith {};
        if ({_x select POST_NAME != ""} count LODESTAR_posts >= MAX_POSTS) exitWith {format ["A mission can have %1 command posts. Remove one first.", MAX_POSTS] call _tell};
        _name = (trim _name) select [0, 40];
        private _kit = [];
        private _objects = [];
        private _marks = [];
        if (_fresh) then {
            ([_place, _heading, 1 max round _screens min 4, _table] call LODESTAR_fnc_kit) params ["_all", "_useful", "_spots"];
            _kit = _all;
            _objects = _useful;
            _marks = _spots;
        } else {
            private _taken = [];
            {_taken append (_x select POST_OBJECTS)} forEach LODESTAR_posts;
            _objects = nearestObjects [ASLToAGL _place, [], 10] select {
                !(_x in _taken) && {typeOf _x != ""} && {!(_x isKindOf "Logic")} && {!(_x isKindOf "Man")} && {!isSimpleObject _x} && {
                    "laptop" in toLowerANSI typeOf _x || {[_x] call LODESTAR_fnc_isHoloTable} || {([_x, true] call LODESTAR_fnc_findSurfaces) isNotEqualTo []}
                }
            };
        };
        if (_objects isEqualTo []) exitWith {"Nothing here can show a picture. Place a laptop and screens within 10 metres, or choose New equipment." call _tell};
        private _id = [_name, [_side] call LODESTAR_fnc_sideOf, _objects, _marks] call LODESTAR_fnc_createPost;
        if (_id < 0) exitWith {{deleteVehicle _x} forEach _kit};
        if (_fresh) then {
            LODESTAR_kits set [_id, _kit];
            {_x addCuratorEditableObjects [_kit, false]} forEach allCurators;
        };
        format ["%1 is ready.", LODESTAR_posts select _id select POST_NAME] call _tell;
    };
    case "CHANGE": {
        _values params [["_id", -1, [0]], ["_name", "", [""]], ["_side", 0, [0]]];
        private _post = LODESTAR_posts param [_id, []];
        _name = (trim _name) select [0, 40];
        if (_id < 0 || {_post isEqualTo []} || {_post select POST_NAME == ""} || {_name == ""}) exitWith {};
        _post set [POST_NAME, _name];
        _post set [POST_SIDE, [_side] call LODESTAR_fnc_sideOf];
        publicVariable "LODESTAR_posts";
    };
    case "REMOVE": {
        _values params [["_id", -1, [0]]];
        if (_id < 0) exitWith {};
        [_id] call LODESTAR_fnc_removePost;
    };
    case "CAMERA": {
        _values params [["_name", "", [""]], ["_side", 0, [0]], ["_place", [], [[]]], ["_heading", 0, [0]], ["_height", 4, [0]], ["_tilt", -15, [0]]];
        if (!(_place call _placeOk) || {!finite _heading} || {!finite _height} || {!finite _tilt}) exitWith {};
        LODESTAR_cameras = (missionNamespace getVariable ["LODESTAR_cameras", []]) select {!isNull (_x select 0)};
        if (count LODESTAR_cameras >= MAX_CAMERAS) exitWith {format ["%1 fixed cameras is the limit.", MAX_CAMERAS] call _tell};
        private _mark = createVehicle ["Land_HelipadEmpty_F", ASLToAGL _place, [], 0, "CAN_COLLIDE"];
        _mark setDir _heading;
        _mark setPosASL (_place vectorAdd [0, 0, 0.5 max _height min 50]);
        [_mark, (trim _name) select [0, 40], [_side] call LODESTAR_fnc_sideOf, _tilt] call LODESTAR_fnc_createCamera;
        {_x addCuratorEditableObjects [[_mark], false]} forEach allCurators;
    };
    case "CAMERA_REMOVE": {
        _values params [["_mark", objNull, [objNull]]];
        private _index = (missionNamespace getVariable ["LODESTAR_cameras", []]) findIf {!isNull _mark && {_x select 0 == _mark}};
        if (_index < 0) exitWith {};
        LODESTAR_cameras deleteAt _index;
        publicVariable "LODESTAR_cameras";
        if (typeOf _mark == "Land_HelipadEmpty_F") then {deleteVehicle _mark};
    };
};
