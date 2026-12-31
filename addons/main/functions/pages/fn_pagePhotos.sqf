#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
// Photos: yours that wait, and everything your side shared. Data: photo (key of the chosen one), type, strength.
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w", "_h"];
private _left = _w * 0.28;
_data set ["shown", 0];
if !("strength" in _data) then {_data set ["strength", "1 to 4"]};
_data set ["list", [_display, "page", [2, 8, _left, _h - 10], {
    params ["_key", "_display"];
    private _data = _display getVariable "LODESTAR_data";
    _data set ["photo", _key];
    _data deleteAt "type";
    call LODESTAR_fnc_refreshDevice;
}] call LODESTAR_fnc_list];
private _x = _left + 4;
// As wide as the page allows, with room left for the lines and buttons below.
private _height = ((_w - _x - 2) * 9 / 16) min (_h - 25.4);
private _width = _height * 16 / 9;
_data set ["rect", [_x, 8, _width, _height]];
private _border = [_display, "page", "LODESTAR_Fill", [_x - 0.2, 7.8, _width + 0.4, _height + 0.4]] call LODESTAR_fnc_create;
_border ctrlSetBackgroundColor [SCREEN,1];
[_display, "page", "LODESTAR_Fill", [_x, 8, _width, _height]] call LODESTAR_fnc_create;
_data set ["picture", [_display, "page", "LODESTAR_Picture", [_x, 8, _width, _height]] call LODESTAR_fnc_create];
[_display, "page", [_x, 8, _width, _height]] call LODESTAR_fnc_corners;
_data set ["problem", [_display, "page", [_x, 6 + _height / 2, _width, 4], "", 3, [ICE_DIM,1], "CENTER"] call LODESTAR_fnc_text];

_display setVariable ["LODESTAR_refresh", {
    params ["_display", "_data"];
    private _photos = call LODESTAR_fnc_photos;
    private _key = _data getOrDefault ["photo", ""];
    private _index = _photos findIf {_x select 0 == _key};
    if (_index < 0 && {_photos isNotEqualTo []}) then {
        _index = 0;
        _key = _photos select 0 select 0;
        _data set ["photo", _key];
        _data deleteAt "type";
    };
    [_data get "list", _photos apply {[_x select 1, _x select 2, _x select 0, [[HOLO,1], [GOLD,1]] select (_x select 4 isEqualTo [])]}, _key] call LODESTAR_fnc_fillList;
    private _picture = _data get "picture";
    private _problem = _data get "problem";
    if (_index < 0) exitWith {
        _picture ctrlShow false;
        _problem ctrlSetText format ["No photos yet. Take one with %1.", ["LODESTAR_photo"] call LODESTAR_fnc_keyText];
        if (_data get "shown" isNotEqualTo "") then {
            _data set ["shown", ""];
            [_display, "photo"] call LODESTAR_fnc_clear;
        };
    };
    (_photos select _index) params ["", "_title", "_who", "_photo", "_record"];
    _photo params ["_place", "_from", "_direction", "_fov", "_vision", "_seen", "_note"];
    (["PHOTO", objNull, "", _vision, [_from, _direction, _fov]] call LODESTAR_fnc_feed) params ["_texture", "_why"];
    _picture ctrlShow (_texture != "");
    if (_texture != "" && {ctrlText _picture != _texture}) then {_picture ctrlSetText _texture};
    _problem ctrlSetText _why;

    // The rest only when another photo is chosen or a choice changed, so nothing flickers and typed text stays.
    private _shown = [_key, _data getOrDefault ["type", ""], _data get "strength"];
    if (_data get "shown" isEqualTo _shown) exitWith {};
    if ("edit" in _data && {(_data get "shown") isEqualType []} && {(_data get "shown") select 0 == _key}) then {_note = ctrlText (_data get "edit")};
    [_display, "photo"] call LODESTAR_fnc_clear;
    (_display getVariable "LODESTAR_grid") params ["", "", "", "_uh", "_w", "_h"];
    (_data get "rect") params ["_x", "", "_width", "_height"];
    [_display, "photo", _data get "rect", _seen] call LODESTAR_fnc_photoTags;
    private _heading = ((_direction select 0) atan2 (_direction select 1) + 360) % 360;
    private _y = _height + 8.6;
    [_display, "photo", [_x, _y, _width, 3.4], format ["%1. Grid %2, looking %3°", if (_record isEqualTo []) then {_title} else {format ["%1 from %2", _title, _who]}, mapGridPosition _from, [_heading] call LODESTAR_fnc_degrees], 2.6, [ICE,1]] call LODESTAR_fnc_text;
    if (_record isNotEqualTo []) exitWith {
        _data deleteAt "edit";
        _data set ["shown", _shown];
        private _words = if (_record select REC_KIND == "CONTACT") then {
            (_record select REC_DATA) params ["_type", "", "_strength", "_line"];
            ([format ["%1 %2", _strength, _type], _line] select {_x != ""}) joinString ". "
        } else {_note};
        [_display, "photo", [_x, _y + 3.6, _width, 4], _words, 2.8, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
        [_display, "photo", [_x, _h - 7.5, 24, 5], "Show on map", {
            params ["_place", "_display"];
            [_display, "HOLOCOM", createHashMapFromArray [["view", [_place, 800]], ["spot", _place]]] call LODESTAR_fnc_showPage;
        }, _place, "GOLD"] call LODESTAR_fnc_button;
        if ([player] call LODESTAR_fnc_isLeader || {_record select REC_GROUP == group player}) then {
            [_display, "photo", [_x + 25, _h - 7.5, 24, 5], "Remove for everyone", {["REMOVE", [_this select 0]] call LODESTAR_fnc_send}, _record select REC_ID] call LODESTAR_fnc_button;
        };
    };

    // One of your own: add a line, then send it.
    private _types = ["infantry", "vehicle", "armour", "air", "static", "unknown"];
    private _strengths = ["1 to 4", "5 to 12", "13 or more"];
    if !("type" in _data) then {
        private _taken = LODESTAR_photos findIf {_x select 0 == _key};
        _data set ["type", LODESTAR_photos select _taken select 3];
    };
    _data set ["shown", [_key, _data get "type", _data get "strength"]];
    private _type = _data get "type";
    private _strength = _data get "strength";
    [_display, "photo", [_x, _y + 3.8, _width * 0.52, 4.6], [FIELD,1]] call LODESTAR_fnc_panel;
    private _edit = [_display, "photo", "LODESTAR_Edit", [_x + 0.5, _y + 4.1, _width * 0.52 - 1, 4]] call LODESTAR_fnc_create;
    _edit ctrlSetFontHeight (2.6 * _uh);
    _edit ctrlSetText _note;
    _edit ctrlSetTooltip "Add a line, if you want";
    _data set ["edit", _edit];
    private _next = {
        params ["_pick", "_display"];
        (_display getVariable "LODESTAR_data") set _pick;
        call LODESTAR_fnc_refreshDevice;
    };
    private _bw = _width * 0.24;
    [_display, "photo", [_x + _width * 0.52 + 0.6, _y + 3.8, _bw - 0.6, 4.6], ["Infantry", "Vehicle", "Armour", "Aircraft", "Emplaced", "Unknown"] select (_types find _type), _next, ["type", _types select (((_types find _type) + 1) % 6)], "NORMAL", "", 2.3] call LODESTAR_fnc_button;
    [_display, "photo", [_x + _width * 0.52 + _bw + 0.6, _y + 3.8, _bw - 0.6, 4.6], _strength, _next, ["strength", _strengths select (((_strengths find _strength) + 1) % 3)], "NORMAL", "", 2.3] call LODESTAR_fnc_button;
    private _send = {
        params ["_what", "_display"];
        private _data = _display getVariable "LODESTAR_data";
        private _key = _data get "photo";
        private _index = LODESTAR_photos findIf {_x select 0 == _key};
        if (_index < 0) exitWith {};
        private _photo = +(LODESTAR_photos select _index select 1);
        private _line = ctrlText (_data get "edit");
        if (_what == "PHOTO") then {
            _photo set [6, _line];
            ["PHOTO", _photo] call LODESTAR_fnc_send;
        };
        if (_what == "CONTACT") then {["CONTACT", [_data get "type", _photo select 0, _data get "strength", _line, _photo]] call LODESTAR_fnc_send};
        LODESTAR_photos deleteAt _index;
        _data deleteAt "type";
        _data deleteAt "edit";
        call LODESTAR_fnc_refreshDevice;
    };
    private _third = _width / 3;
    private _x0 = _x;
    {
        _x params ["_label", "_what", "_style"];
        [_display, "photo", [_x0 + _forEachIndex * _third, _h - 7.5, _third - 0.8, 5], _label, _send, _what, _style, "", 2.5] call LODESTAR_fnc_button;
    } forEach [["Send photo", "PHOTO", "GOLD"], ["Send as contact", "CONTACT", "NORMAL"], ["Delete", "DELETE", "NORMAL"]];
}];
