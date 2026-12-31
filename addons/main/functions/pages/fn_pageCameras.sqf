#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Data: camera (label of the chosen source), vision.
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
if !("vision" in _data) then {_data set ["vision", 0]};
private _left = _w * 0.28;

_data set ["list", [_display, "page", [2, 8, _left, _h - 10], {
    params ["_label", "_display"];
    (_display getVariable "LODESTAR_data") set ["camera", _label];
    call LODESTAR_fnc_refreshDevice;
}] call LODESTAR_fnc_list];

private _x = _left + 4;
private _width = _w - _x - 2;
private _height = _width * 9 / 16;
private _border = [_display, "page", "LODESTAR_Fill", [_x - 0.2, 7.8, _width + 0.4, _height + 0.4]] call LODESTAR_fnc_create;
_border ctrlSetBackgroundColor [SCREEN,1];
private _back = [_display, "page", "LODESTAR_Fill", [_x, 8, _width, _height]] call LODESTAR_fnc_create;
_data set ["picture", [_display, "page", "LODESTAR_Picture", [_x, 8, _width, _height]] call LODESTAR_fnc_create];
[_display, "page", [_x, 8, _width, _height]] call LODESTAR_fnc_corners;
_data set ["problem", [_display, "page", [_x, 6 + _height / 2, _width, 4], "", 3, [ICE_DIM,1], "CENTER"] call LODESTAR_fnc_text];
_data set ["caption", [_display, "page", [_x, _height + 8.6, _width, 4], "", 2.8, [ICE,1]] call LODESTAR_fnc_text];
_data set ["buttons", {
    params ["_display", "_data", "_left", "_top"];
    [_display, "vision"] call LODESTAR_fnc_clear;
    {
        [_display, "vision", [_left + _forEachIndex * 14, _top, 13, 5], _x, {
            params ["_vision", "_display"];
            private _data = _display getVariable "LODESTAR_data";
            _data set ["vision", _vision];
            ([_display, _data] + (_data get "buttonArgs")) call (_data get "buttons");
            call LODESTAR_fnc_refreshDevice;
        }, _forEachIndex, ["NORMAL", "ACTIVE"] select (_data get "vision" == _forEachIndex)] call LODESTAR_fnc_button;
    } forEach ["Normal", "Night", "Thermal"];
}];
_data set ["buttonArgs", [_x, _h - 7.5]];
([_display, _data] + (_data get "buttonArgs")) call (_data get "buttons");

_display setVariable ["LODESTAR_refresh", {
    params ["", "_data"];
    private _sources = call LODESTAR_fnc_sources;
    private _camera = _data getOrDefault ["camera", ""];
    if (_camera == "" && {_sources isNotEqualTo []}) then {
        _camera = _sources select 0 select SRC_LABEL;
        _data set ["camera", _camera];
    };
    [_data get "list", _sources apply {[_x select SRC_LABEL, "", _x select SRC_LABEL]}, _camera] call LODESTAR_fnc_fillList;

    private _index = _sources findIf {_x select SRC_LABEL == _camera};
    private _result = ["", ["No cameras on your side yet", "Signal lost"] select (_camera != "")];
    if (_index >= 0) then {
        private _source = _sources select _index;
        _source set [SRC_VISION, _data get "vision"];
        _result = _source call LODESTAR_fnc_feed;
        (_data get "caption") ctrlSetText format ["%1, grid %2", _camera, mapGridPosition (_source select SRC_OBJECT)];
    } else {
        (_data get "caption") ctrlSetText "";
    };
    _result params ["_texture", "_problem"];
    private _picture = _data get "picture";
    _picture ctrlShow (_texture != "");
    if (ctrlText _picture != _texture && {_texture != ""}) then {_picture ctrlSetText _texture};
    (_data get "problem") ctrlSetText _problem;
}];
