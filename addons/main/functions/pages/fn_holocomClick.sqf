#include "..\..\shared.hpp"
// A click on the Holocom map.
params ["_map", "_button", "_xs", "_ys"];
if (_button != 0) exitWith {};
private _display = ctrlParent _map;
private _data = _display getVariable "LODESTAR_data";
private _position = (_map ctrlMapScreenToWorld [_xs, _ys]) select [0, 2];
// The end of a drag or a double click is reported as a click too.
if (diag_tickTime - (_map getVariable ["LODESTAR_drew", -1]) < 0.3) exitWith {};

switch (_data get "mode") do {
    case "UNIT": {
        // The nearest unit, marker, order, contact or line within a small distance of the click.
        private _reach = (([_map] call LODESTAR_fnc_getMapView) select 1) * 0.04;
        private _near = [];
        {_near pushBack [_position distance2D (_x select TRK_VEHICLE), 0, _forEachIndex]} forEach LODESTAR_tracks;
        {
            private _distance = [_x, _position] call LODESTAR_fnc_recordDistance;
            if (_x select REC_KIND == "LINE") then {_distance = _distance + _reach * 0.5}; // units and markers on it go first
            _near pushBack [_distance, 1, _x select REC_ID];
        } forEach values LODESTAR_records;
        _near sort true;
        if (_near isEqualTo [] || {_near select 0 select 0 > _reach}) exitWith {
            _data set ["peek", false];
            _data set ["record", -1];
            [_display] call LODESTAR_fnc_holocomSide;
        };
        (_near select 0) params ["", "_isRecord", "_index"];
        _data set ["peek", true];
        if (_isRecord == 1) then {
            _data set ["record", _index];
        } else {
            _data set ["record", -1];
            private _group = LODESTAR_tracks select _index select TRK_GROUP;
            _data set ["selected", _group];
            _map setVariable ["LODESTAR_selected", _group];
        };
        [_display] call LODESTAR_fnc_holocomSide;
        call LODESTAR_fnc_refreshDevice;
    };
    case "PING": {
        ["PING", [_position]] call LODESTAR_fnc_send;
        [_display, "PING"] call LODESTAR_fnc_holocomTool;
    };
    case "DRAW": {
        private _sketch = _map getVariable ["LODESTAR_sketch", []];
        if (count _sketch < 40) then {_map setVariable ["LODESTAR_sketch", _sketch + [_position]]};
        [_display] call LODESTAR_fnc_holocomSide;
    };
    default {
        _data set ["position", _position];
        _map setVariable ["LODESTAR_mark", _position];
        if (_data get "mode" == "ORDER") then {_map setVariable ["LODESTAR_markFrom", _data get "selected"]};
        [_display] call LODESTAR_fnc_holocomSide;
    };
};
