#include "..\..\shared.hpp"
// Free drawing on the Holocom map: hold the left button and drag. [event, its arguments]
params ["_event", "_arguments"];
_arguments params ["_map"];
private _display = ctrlParent _map;
private _data = _display getVariable ["LODESTAR_data", createHashMap];
if (_data getOrDefault ["mode", ""] != "DRAW") exitWith {};

switch (_event) do {
    case "MouseButtonDown": {
        _arguments params ["", "_button", "_xs", "_ys"];
        if (_button != 0) exitWith {};
        ([_map] call LODESTAR_fnc_getMapView) params ["_centre", "_metres"];
        _map setVariable ["LODESTAR_stroke", [[(_map ctrlMapScreenToWorld [_xs, _ys]) select [0, 2]], _centre, _metres, _map getVariable ["LODESTAR_sketch", []]]];
    };
    case "MouseMoving": {
        private _stroke = _map getVariable ["LODESTAR_stroke", []];
        if (_stroke isEqualTo []) exitWith {};
        _arguments params ["", "_xs", "_ys"];
        _stroke params ["_points", "_centre", "_metres", "_before"];
        private _position = (_map ctrlMapScreenToWorld [_xs, _ys]) select [0, 2];
        if (count _points >= 600 || {_position distance2D (_points select -1) < _metres * 0.005}) exitWith {};
        _points pushBack _position;
        _map setVariable ["LODESTAR_sketch", _before + _points];
    };
    case "MouseButtonUp": {
        private _stroke = _map getVariable ["LODESTAR_stroke", []];
        _map setVariable ["LODESTAR_stroke", []];
        if (_arguments select 1 != 0 || {_stroke isEqualTo []}) exitWith {};
        _stroke params ["_points", "", "_metres", "_before"];
        if (count _points < 3) exitWith {_map setVariable ["LODESTAR_sketch", _before]}; // a plain click: it adds one point
        // The game reports this as a click too; that one must not add a point.
        _map setVariable ["LODESTAR_drew", diag_tickTime];
        // A flight path keeps only the turns, as points to fly to.
        private _path = _data get "shape" == "route";
        _points = [_points, _metres * ([0.0015, 0.012] select _path), [MAX_POINTS - (count _before min 40), 12] select _path] call LODESTAR_fnc_simplify;
        if (_before isEqualTo []) then {
            // Drawn in one go: shared at once, and ready for the next line.
            ["LINE", [_points, _data get "colour", _data get "shape"]] call LODESTAR_fnc_send;
            _map setVariable ["LODESTAR_sketch", []];
        } else {
            _map setVariable ["LODESTAR_sketch", _before + _points];
        };
        [_display] call LODESTAR_fnc_holocomSide;
    };
};
