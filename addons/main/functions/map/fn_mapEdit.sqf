#include "..\..\shared.hpp"
// Editing with the same moves as on the game's own map. Call with a map to switch it on, later calls are its events.
//   Hold Ctrl and drag: draw.  Double click: new marker, or change the one there.
//   Drag a marker: move it.  Delete: remove what is under the mouse.
// The quick map also has tools in its data ("tool"), so nobody has to know these.
params ["_event", ["_arguments", []]];
if (_event isEqualType controlNull) exitWith {
    private _map = _event;
    _map ctrlAddEventHandler ["MouseButtonDown", {["MouseButtonDown", _this] call LODESTAR_fnc_mapEdit}];
    _map ctrlAddEventHandler ["MouseMoving", {["MouseMoving", _this] call LODESTAR_fnc_mapEdit}];
    _map ctrlAddEventHandler ["MouseButtonUp", {["MouseButtonUp", _this] call LODESTAR_fnc_mapEdit}];
    _map ctrlAddEventHandler ["MouseButtonClick", {["MouseButtonClick", _this] call LODESTAR_fnc_mapEdit}];
    _map ctrlAddEventHandler ["MouseButtonDblClick", {["MouseButtonDblClick", _this] call LODESTAR_fnc_mapEdit}];
    private _display = ctrlParent _map;
    if (_display getVariable ["LODESTAR_editKeys", false]) exitWith {};
    _display setVariable ["LODESTAR_editKeys", true];
    _display displayAddEventHandler ["KeyDown", {
        params ["_display", "_key", "_shift", "_ctrl"];
        if (_key == 50 && _shift && _ctrl && {_display getVariable ["LODESTAR_kind", ""] == "QUICK"}) exitWith {
            _display closeDisplay 2;
            true
        };
        private _data = _display getVariable ["LODESTAR_data", createHashMap];
        private _map = _data getOrDefault ["map", controlNull];
        if (_key != 211 || {isNull _map} || {"form" in _data} || {!((_display getVariable ["LODESTAR_page", ""]) in ["HOLOCOM", "FLIGHT", "QUICK"])} || {!((_data getOrDefault ["mode", "UNIT"]) in ["UNIT", "DRAW"])}) exitWith {false};
        ["Delete", [_map]] call LODESTAR_fnc_mapEdit;
        true
    }];
};
_arguments params ["_map"];
private _display = ctrlParent _map;
private _data = _display getVariable ["LODESTAR_data", createHashMap];
if ("form" in _data) exitWith {};
// Holocom's own tools have their own clicks.
if (_event != "Delete" && {!((_data getOrDefault ["mode", "UNIT"]) in ["UNIT"])}) exitWith {};
private _tool = _data getOrDefault ["tool", "SELECT"];
private _place = {(_map ctrlMapScreenToWorld _this) select [0, 2]};
private _remove = {
    private _record = [_map, _this] call LODESTAR_fnc_recordAt;
    if (_record isNotEqualTo []) then {["REMOVE", [_record select REC_ID]] call LODESTAR_fnc_send};
};
private _hold = {
    // A map that moves along with you stands still while you work on it.
    if (_data getOrDefault ["follow", false]) then {
        _data set ["follow", false];
        [_display] call (_data getOrDefault ["buttons", {}]);
    };
};

switch (_event) do {
    case "MouseButtonDown": {
        _arguments params ["", "_button", "_xs", "_ys", "", "_ctrl"];
        if (_button != 0) exitWith {};
        private _position = [_xs, _ys] call _place;
        if (_ctrl || {_tool in ["DRAW", "PATH"]}) exitWith {
            call _hold;
            _map setVariable ["LODESTAR_style", [["ink"] call LODESTAR_fnc_pref, ["line", "route"] select (_tool == "PATH"), "", 0]];
            _map setVariable ["LODESTAR_drag", ["DRAW", [_position], ([_map] call LODESTAR_fnc_getMapView) select 1]];
        };
        if (_tool != "SELECT") exitWith {};
        private _record = [_map, _position, ["MARKER"]] call LODESTAR_fnc_recordAt;
        if (_record isNotEqualTo []) then {
            call _hold;
            _map setVariable ["LODESTAR_drag", ["MOVE", _record select REC_ID, _position]];
        };
    };
    case "MouseMoving": {
        _arguments params ["", "_xs", "_ys"];
        _map setVariable ["LODESTAR_mouse", [_xs, _ys]];
        private _drag = _map getVariable ["LODESTAR_drag", []];
        if (_drag isEqualTo []) exitWith {};
        private _position = [_xs, _ys] call _place;
        if (_drag select 0 == "DRAW") exitWith {
            _drag params ["", "_points", "_metres"];
            if (count _points >= 600 || {_position distance2D (_points select -1) < _metres * 0.005}) exitWith {};
            _points pushBack _position;
            _map setVariable ["LODESTAR_sketch", (_map getVariable ["LODESTAR_clicked", []]) + _points];
        };
        // A marker follows the mouse once it has really moved.
        private _record = LODESTAR_records getOrDefault [_drag select 1, []];
        if (_record isEqualTo [] || {_map getVariable ["LODESTAR_mark", []] isEqualTo [] && {_position distance2D (_drag select 2) < (([_map] call LODESTAR_fnc_getMapView) select 1) * 0.015}}) exitWith {};
        (_record select REC_DATA) params ["_type", "", "_colour", "", ["_direction", 0]];
        _map setVariable ["LODESTAR_style", [_colour, "line", _type, _direction]];
        _map setVariable ["LODESTAR_mark", _position];
    };
    case "MouseButtonUp": {
        if (_arguments select 1 != 0) exitWith {};
        private _drag = _map getVariable ["LODESTAR_drag", []];
        _map setVariable ["LODESTAR_drag", []];
        if (_drag isEqualTo []) exitWith {};
        private _clicked = _map getVariable ["LODESTAR_clicked", []];
        if (_drag select 0 == "DRAW") exitWith {
            _drag params ["", "_points", "_metres"];
            _map setVariable ["LODESTAR_sketch", _clicked];
            if (count _points < 3) exitWith {}; // a plain click
            _map setVariable ["LODESTAR_drew", diag_tickTime];
            _map setVariable ["LODESTAR_sketch", []];
            _map setVariable ["LODESTAR_clicked", []];
            private _path = _tool == "PATH";
            _points = _clicked + ([_points, _metres * ([0.0015, 0.012] select _path), [MAX_POINTS - 40, 12] select _path] call LODESTAR_fnc_simplify);
            ["LINE", [_points, ["ink"] call LODESTAR_fnc_pref, ["line", "route"] select _path]] call LODESTAR_fnc_send;
        };
        private _mark = _map getVariable ["LODESTAR_mark", []];
        _map setVariable ["LODESTAR_mark", []];
        private _record = LODESTAR_records getOrDefault [_drag select 1, []];
        if (_mark isEqualTo [] || {_record isEqualTo []}) exitWith {};
        _map setVariable ["LODESTAR_drew", diag_tickTime];
        private _content = +(_record select REC_DATA);
        _content set [1, _mark];
        ["MARKER_EDIT", [_record select REC_ID] + _content] call LODESTAR_fnc_send;
    };
    case "MouseButtonClick": {
        _arguments params ["", "_button", "_xs", "_ys"];
        if (_button != 0 || {diag_tickTime - (_map getVariable ["LODESTAR_drew", -1]) < 0.3}) exitWith {};
        private _position = [_xs, _ys] call _place;
        switch (_tool) do {
            case "ERASE": {_position call _remove};
            case "MARKER": {[_map, _position] call LODESTAR_fnc_markerForm};
            case "PATH": {
                // Point by point. A double click ends it.
                private _clicked = (_map getVariable ["LODESTAR_clicked", []]) + [_position];
                if (count _clicked > 40) exitWith {};
                _map setVariable ["LODESTAR_clicked", _clicked];
                _map setVariable ["LODESTAR_sketch", _clicked];
            };
        };
    };
    case "MouseButtonDblClick": {
        _arguments params ["", "_button", "_xs", "_ys"];
        if (_button != 0) exitWith {};
        _map setVariable ["LODESTAR_drew", diag_tickTime];
        _map setVariable ["LODESTAR_drag", []];
        if (_tool == "PATH") exitWith {
            private _clicked = _map getVariable ["LODESTAR_clicked", []];
            if (count _clicked < 2) exitWith {};
            _map setVariable ["LODESTAR_clicked", []];
            _map setVariable ["LODESTAR_sketch", []];
            ["LINE", [_clicked, ["ink"] call LODESTAR_fnc_pref, "route"]] call LODESTAR_fnc_send;
        };
        if (_tool in ["DRAW", "ERASE"]) exitWith {};
        call _hold;
        private _position = [_xs, _ys] call _place;
        private _record = [_map, _position, ["MARKER"]] call LODESTAR_fnc_recordAt;
        [_map, _position, _record] call LODESTAR_fnc_markerForm;
    };
    case "Delete": {
        private _mouse = _map getVariable ["LODESTAR_mouse", []];
        if (_mouse isNotEqualTo []) then {(_mouse call _place) call _remove};
    };
};
