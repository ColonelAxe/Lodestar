#include "..\..\shared.hpp"
// Describes an order, contact, marker or line in words: [title, lines, position]
params ["_record"];
private _content = _record select REC_DATA;
private _title = "";
private _position = [];
private _lines = [format ["From %1 at %2", _record select REC_AUTHOR, _record select REC_TIME]];
switch (_record select REC_KIND) do {
    case "ORDER": {
        _content params ["", "_target", "_task", "_place", "_note", "_state"];
        _title = _task;
        _position = _place;
        _lines append [format ["For %1", _target], format ["Grid %1", mapGridPosition _place], ["Sent", "Accepted", "Done"] select ((["NEW", "ACCEPTED", "DONE"] find _state) max 0), _note];
    };
    case "CONTACT": {
        _content params ["_type", "_place", "_strength", "_note"];
        _title = "Contact";
        _position = _place;
        _lines append [format ["%1 %2", _strength, _type], format ["Grid %1", mapGridPosition _place], _note];
    };
    case "PHOTO": {
        _content params ["_place", "", "", "", "", "_seen", "_note"];
        _title = "Photo";
        _position = _place;
        _lines append [format ["Grid %1", mapGridPosition _place], ["", format ["Shows: %1", (_seen apply {_x select 0}) joinString ", "]] select (_seen isNotEqualTo []), _note];
    };
    case "BLACKBOX": {
        _content params ["_name", "_group", "_samples", "_seen", "_shot", "_time"];
        _title = format ["Black box, %1", _name];
        _position = (_samples select -1) select [1, 2];
        private _length = 0;
        for "_i" from 1 to (count _samples - 1) do {_length = _length + (((_samples select (_i - 1)) select [1, 2]) distance2D ((_samples select _i) select [1, 2]))};
        // Seconds before the end at which they lost health.
        private _hits = [];
        {if (_forEachIndex > 0 && {_x select 4 < (_samples select (_forEachIndex - 1) select 4)}) then {_hits pushBack -(_x select 0)}} forEach _samples;
        _lines = [
            format ["%1, fell at %2", _group, _time],
            format ["Grid %1", mapGridPosition _position],
            format ["Last %1, %2 m walked", [-(_samples select 0 select 0)] call LODESTAR_fnc_clock, round (_length / 10) * 10],
            if (count _hits > 1) then {format ["First hit %1 before the end", [_hits select 0] call LODESTAR_fnc_clock]} else {""},
            if (_shot < 0) then {""} else {format ["Last shot came from the %1", ["north", "north-east", "east", "south-east", "south", "south-west", "west", "north-west"] select (round (_shot / 45) % 8)]},
            if (_seen isEqualTo []) then {"Saw no enemies"} else {
                private _known = [];
                {_known pushBackUnique [_x select 4, _x select 1]} forEach _seen;
                private _kinds = _known apply {_x select 1};
                format ["Saw %1", ((_kinds arrayIntersect _kinds) apply {private _kind = _x; format ["%1 x %2", {_x == _kind} count _kinds, _kind]}) joinString ", "]
            },
            format ["Recovered by %1", _record select REC_AUTHOR]
        ];
    };
    case "MARKER": {
        _content params ["_type", "_place", "", "_label"];
        private _name = _type call LODESTAR_fnc_markerName;
        _title = [_label, _name] select (_label == "");
        _position = _place;
        _lines append [_name, format ["Grid %1", mapGridPosition _place]];
    };
    default {
        _content params ["_points", "", ["_shape", "line"]];
        _title = ["Line", "Arrow", "Area", "Flight path"] select ((SHAPES find _shape) max 0);
        _position = _points select 0;
        private _length = 0;
        for "_i" from 1 to (count _points - 1) do {_length = _length + ((_points select (_i - 1)) distance2D (_points select _i))};
        if (_shape != "area") then {_lines pushBack format ["%1 m long", round (_length / 10) * 10]};
        if (_shape == "route") then {_lines pushBack format ["%1 points", count _points]};
    };
};
[_title, _lines select {_x != ""}, _position]
