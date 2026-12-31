#include "..\..\shared.hpp"
// Metres from a place to a marker, contact, open order or line: [record, position]
params ["_record", "_position"];
private _content = _record select REC_DATA;
private _flat = {[_this select 0, _this select 1, 0]};
switch (_record select REC_KIND) do {
    case "MARKER";
    case "CONTACT": {_position distance2D (_content select 1)};
    case "ORDER": {[_position distance2D (_content select 3), 1e9] select (_content select ORDER_STATE == "DONE")};
    case "LINE": {
        // To the closest piece of the line.
        private _closest = 1e9;
        private _points = _content select 0;
        for "_i" from 1 to (count _points - 1) do {
            private _from = (_points select (_i - 1)) call _flat;
            private _piece = ((_points select _i) call _flat) vectorDiff _from;
            private _along = 0 max (((((_position call _flat) vectorDiff _from) vectorDotProduct _piece) / ((_piece vectorDotProduct _piece) max 0.01)) min 1);
            _closest = _closest min (_position distance2D (_from vectorAdd (_piece vectorMultiply _along)));
        };
        _closest
    };
    default {1e9};
}
