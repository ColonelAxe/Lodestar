#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// Puts the picture on one screen, on this player's machine only: [post, screen number, distance].
params ["_post", "_index", "_distance"];
(_post select POST_SCREENS select _index) params ["_object", "_surface", "_label", "_content", "_centre", "_metres", "_source", "", "", ["_fields", []]];
private _name = format ["lodestar_%1_%2", _post select POST_ID, _index];

private _side = _post select POST_SIDE;
private _locked = _side != sideUnknown && {side group player != _side};
if (_locked) then {_content = "LOCKED"};
private _visible = _distance < 5 || {worldToScreen (ASLToAGL getPosWorld _object) isNotEqualTo []};
// The first time you come near and see it, the command post starts up. Until then its screens are on standby.
private _power = if (_locked) then {"ON"} else {[_post] call LODESTAR_fnc_postPower};
if (_power == "WAIT" && {_visible} && {_distance < 25}) then {
    [_post] call LODESTAR_fnc_startPost;
    _power = "BOOT";
};
if (_power != "ON") then {_content = ["BOOT", "STANDBY"] select (_power == "WAIT")};
private _boot = _content == "BOOT";
private _split = !_locked && {_power == "ON"} && {_fields isNotEqualTo []};
if (_split) then {_content = "SPLIT"};

// Which picture belongs on the surface? A camera fills it; everything else is our own display.
([_object, _surface] call LODESTAR_fnc_screenPart) params ["_px", "_py", "_pw", "_ph"];
private _texture = format ['#(rgb,2048,%2,1)ui("LODESTAR_Screen","%1")', _name, [1024, 2048] select (_ph < 0.6)];
private _message = ["Standby", "This screen is locked"] select _locked;
if (_content == "CAMERA") then {
    if (_distance > 40 || {!_visible}) exitWith {_message = "Camera"};
    (_source call LODESTAR_fnc_feed) params ["_feed", "_problem"];
    if (_feed != "") then {_texture = _feed} else {_message = _problem};
};

private _key = "LODESTAR_shown_" + _name;
(_object getVariable [_key, [-1, "", ""]]) params ["_oldSurface", "_original", "_oldTexture"];
if (_oldSurface != _surface) then {
    // Moved to another part: give the old part its own look back.
    if (_oldSurface >= 0) then {_object setObjectTexture [_oldSurface, _original]};
    _original = getObjectTextures _object param [_surface, ""];
    _oldTexture = "";
};
if (_oldTexture != _texture) then {
    _object setObjectTexture [_surface, _texture];
    _object setVariable [_key, [_surface, _original, _texture]];
    LODESTAR_dressed pushBackUnique [_object, _post select POST_ID, _index, _key];
};

private _display = findDisplay _name;
// Out of sight it is left alone, but only after it was set up once.
if (isNull _display || {!_visible && {_display getVariable ["LODESTAR_drawn", false]}}) exitWith {};
if !(_display getVariable ["LODESTAR_drawn", false]) then {[_display, [_px, _py, _pw, _ph]] call LODESTAR_fnc_fitScreen};
_display setVariable ["LODESTAR_drawn", true];
private _showMap = _content == "MAP";
private _map = _display displayCtrl SCREEN_MAP;
_map ctrlShow _showMap;
// Radio nets: everybody sees the radios they carry themselves.
private _showNets = _content in ["RADIO", "VEHICLES"];
private _nets = _display displayCtrl SCREEN_NETS;
_nets ctrlShow _showNets;
if (_showNets) then {
    _nets ctrlSetText ([_content] call LODESTAR_fnc_screenText);
    _nets ctrlSetFontHeight (([0.07, 0.052] select (_content == "VEHICLES")) * _ph);
};
(_display displayCtrl SCREEN_EMBLEM) ctrlShow !(_showMap || _showNets || _split || _boot);
(_display displayCtrl SCREEN_MESSAGE) ctrlShow !(_showMap || _showNets || _split || _boot);
(_display displayCtrl SCREEN_MESSAGE) ctrlSetText _message;
(_display displayCtrl SCREEN_TITLE) ctrlSetText (_post select POST_NAME);
(_display displayCtrl SCREEN_FOOTER) ctrlSetText (if (_showMap) then {format ["Shared map, grid %1", mapGridPosition _centre]} else {["", ["Your radios", "Vehicle status"] select (_content == "VEHICLES")] select _showNets});
(_display displayCtrl SCREEN_NAME) ctrlSetText _label;
// Timers and the threat level, on every working screen of your own side.
private _threat = if (_locked || {_power != "ON"}) then {0} else {[] call LODESTAR_fnc_threat};
private _tint = [] call LODESTAR_fnc_accent;
for "_i" from 0 to 3 do {
    private _edge = _display displayCtrl (SCREEN_EDGE + _i);
    _edge ctrlSetBackgroundColor _tint;
    _edge ctrlShow (_threat > 0);
};
private _status = if (_locked || {_power != "ON"}) then {[]} else {call LODESTAR_fnc_statusLines};
// There is room for the first timer and the threat level.
if (count _status > 1 && {_threat == 0 || {count _status > 2}}) then {_status deleteAt 1};
private _line = _display displayCtrl SCREEN_STATUS;
_line ctrlSetText ((_status apply {_x select 0}) joinString "     ");
_line ctrlSetTextColor (_status param [0, ["", [1,1,1,1]]] select 1);

if (_boot) then {
    [_display, _post, _index] call LODESTAR_fnc_bootScreen;
    _display setVariable ["LODESTAR_booted", true];
} else {
    if (_display getVariable ["LODESTAR_booted", false]) then {
        _display setVariable ["LODESTAR_booted", false];
        for "_idc" from BOOT_BACK to BOOT_STATE + 11 do {(_display displayCtrl _idc) ctrlShow false};
    };
};

if (_showMap) then {
    private _new = isNil {_map getVariable "LODESTAR_ready"};
    if (_new) then {
        _map setVariable ["LODESTAR_ready", true];
        _map ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
        diag_log text format ["[Lodestar] %1 on %2 opened its map.", _label, typeOf _object];
    };
    [_map, _centre, _metres, _new && {_pw < 1 || {_ph < 1}}] call LODESTAR_fnc_setMapView; // a resized map can't be measured at once
};

// Several fields: each has its own map, picture and text, and a tag that says what it is.
private _count = if (_split) then {1 + count _fields} else {0};
// The first time this also hides the fields, or their maps stay in the corner of a screen that isn't split.
if (_display getVariable ["LODESTAR_split", -1] != _count) then {
    _display setVariable ["LODESTAR_split", _count];
    private _rects = [_count max 1, _px + 0.017 * _pw, _py + 0.127 * _ph, 0.966 * _pw, 0.743 * _ph, 0.008, 0.014 * _ph] call LODESTAR_fnc_fieldRects;
    for "_i" from 0 to 3 do {
        (_rects param [_i, [0, 0, 0, 0]]) params ["_x", "_y", "_w", "_h"];
        {
            _x params ["_first", "_rect"];
            private _control = _display displayCtrl (_first + _i);
            _control ctrlShow false;
            _control ctrlSetPosition _rect;
            _control ctrlCommit 0;
        } forEach [[FIELD_PICTURE, [_x, _y, _w, _h]], [FIELD_MAP, [_x, _y, _w, _h]], [FIELD_TEXT, [_x + 0.01, _y + 0.07 * _ph, _w - 0.02, _h - 0.08 * _ph]], [FIELD_TAG, [_x, _y, _w, 0.055 * _ph]]];
    };
};
if (_split) then {
    private _live = false;
    {
        private _i = _forEachIndex;
        private _what = _x select SCR_CONTENT;
        private _map = _display displayCtrl (FIELD_MAP + _i);
        private _picture = _display displayCtrl (FIELD_PICTURE + _i);
        private _text = _display displayCtrl (FIELD_TEXT + _i);
        private _problem = "";
        private _feed = "";
        if (_what == "CAMERA") then {
            if (_distance > 40) exitWith {_problem = "Come closer for the live picture"};
            ((_x select SCR_SOURCE) call LODESTAR_fnc_feed) params ["_texture", "_why"];
            _feed = _texture;
            _problem = _why;
        };
        _map ctrlShow (_what == "MAP");
        _picture ctrlShow (_feed != "");
        if (_feed != "") then {
            _live = true;
            if (ctrlText _picture != _feed) then {_picture ctrlSetText _feed};
        };
        _text ctrlShow (_what != "MAP" && {_feed == ""});
        _text ctrlSetText (switch (_what) do {
            case "VEHICLES";
            case "RADIO": {[_what] call LODESTAR_fnc_screenText};
            case "CAMERA": {_problem};
            default {"Standby"};
        });
        private _tag = _display displayCtrl (FIELD_TAG + _i);
        _tag ctrlShow true;
        _tag ctrlSetText format ["%1  %2", "ABCD" select [_i, 1], switch (_what) do {
            case "MAP": {format ["Map, grid %1", mapGridPosition (_x select SCR_CENTRE)]};
            case "CAMERA": {_x select SCR_SOURCE select SRC_LABEL};
            case "RADIO": {"Your radios"};
            case "VEHICLES": {"Vehicle status"};
            default {"Standby"};
        }];
        if (_what == "MAP") then {
            private _new = isNil {_map getVariable "LODESTAR_ready"};
            if (_new) then {
                _map setVariable ["LODESTAR_ready", true];
                _map setVariable ["LODESTAR_symbolSize", 26];
                _map ctrlAddEventHandler ["Draw", {_this call LODESTAR_fnc_drawMap}];
            };
            [_map, _x select SCR_CENTRE, _x select SCR_METRES, _map getVariable ["LODESTAR_layout", 0] != _count] call LODESTAR_fnc_setMapView;
            _map setVariable ["LODESTAR_layout", _count];
        };
    } forEach ([_post select POST_SCREENS select _index] + _fields);
    // Live pictures need this screen drawn more often than twice a second.
    if (_live && {_distance < 25}) then {LODESTAR_liveScreens pushBack _name};
};
displayUpdate _display;
