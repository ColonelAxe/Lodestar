#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// Twice a second, and after a change: decides what the walking display shows and fills the slow parts.
if (isNull player) exitWith {};
LODESTAR_toasts = LODESTAR_toasts select {_x select 3 > CBA_missionTime};

// Only with a device, on foot or in a vehicle, and never over the map, the device or Zeus.
private _device = uiNamespace getVariable ["LODESTAR_device", displayNull];
private _quick = !isNull _device && {_device getVariable ["LODESTAR_kind", ""] in ["QUICK", "LAYOUT"]}; // these leave the visor in view
private _editing = _quick && {_device getVariable "LODESTAR_kind" == "LAYOUT"};
LODESTAR_visrOn = call LODESTAR_fnc_visr;
private _mode = call LODESTAR_fnc_layoutMode;
private _wanted = _editing || {["hud"] call LODESTAR_fnc_pref}; // off means everything of ours, notices too
private _free = alive player && {!visibleMap} && {isNull curatorCamera} && {isNull _device || _quick}
    && {cameraOn == vehicle player} && {[player] call LODESTAR_fnc_deviceKind != ""};
LODESTAR_hudOn = _free && _wanted;
private _seat = [player] call LODESTAR_fnc_seat;
// Taking the controls with no path chosen: follow the newest one that is shared.
if (_seat != LODESTAR_lastSeat) then {
    LODESTAR_lastSeat = _seat;
    if (_seat == "PILOT" && {objectParent player isKindOf "Air"} && {LODESTAR_route < 0}) then {
        private _paths = call LODESTAR_fnc_routes;
        if (_paths isNotEqualTo []) then {[_paths select -1] call LODESTAR_fnc_setRoute};
    };
};
LODESTAR_flightOn = LODESTAR_hudOn && {_mode == "FLY"} && {_editing || {_seat == "PILOT"}} && {["flight"] call LODESTAR_fnc_pref};
LODESTAR_asideRight = [24, 0] select ((infoPanel "right") param [0, ""] in ["", "EmptyDisplay"]);
private _layout = [_mode, safeZoneW / (safeZoneH / 100 * 0.75)] call LODESTAR_fnc_layout;
private _cockpit = LODESTAR_hudOn && {!_quick || _editing} && {_mode != "FOOT"} && {["cockpit"] call LODESTAR_fnc_pref} && {!(_layout get "cockpit" select 3)};
[_cockpit] call LODESTAR_fnc_cockpitTick;
// On foot our weapon panel takes the place of the game's own. In a vehicle that one also has speed and fuel, so it stays.
private _own = LODESTAR_hudOn && {_mode == "FOOT"} && {!(_layout get "weapon" select 3)};
[_own && {!(["gameInfo"] call LODESTAR_fnc_pref)}] call LODESTAR_fnc_hideGameInfo;
private _showToast = _wanted && {LODESTAR_toasts isNotEqualTo []} && {alive player};

private _display = uiNamespace getVariable ["LODESTAR_hud", displayNull];
// Make room when the game's left panel, such as the GPS, opens.
LODESTAR_aside = [18, 0] select ((infoPanel "left") param [0, ""] in ["", "EmptyDisplay"] && {!visibleGPS});
// The same when the layout changes.
private _state = [LODESTAR_aside, LODESTAR_asideRight, _mode, LODESTAR_layoutVersion, LODESTAR_visrOn, ["lines"] call LODESTAR_fnc_pref];
if (!isNull _display && {_display getVariable ["LODESTAR_state", _state] isNotEqualTo _state}) then {
    ("LODESTAR_hud" call BIS_fnc_rscLayer) cutText ["", "PLAIN"];
    _display = displayNull;
};
if (!LODESTAR_hudOn && {!_showToast}) exitWith {
    if (!isNull _display) then {("LODESTAR_hud" call BIS_fnc_rscLayer) cutText ["", "PLAIN"]};
};
if (isNull _display) then {
    ("LODESTAR_hud" call BIS_fnc_rscLayer) cutRsc ["LODESTAR_Hud", "PLAIN", 0, false];
    _display = uiNamespace getVariable ["LODESTAR_hud", displayNull];
};
if (isNull _display) exitWith {};

_display setVariable ["LODESTAR_state", _state];
private _layers = _display getVariable "LODESTAR_layers";
private _parts = _display getVariable "LODESTAR_parts";
{
    // On when this layout doesn't hide it.
    private _switch = switch (_x) do {
        case "speed";
        case "height": {LODESTAR_flightOn};
        case "visor": {[["visor", "visorLine"] select (["lines"] call LODESTAR_fnc_pref)] call LODESTAR_fnc_pref};
        case "landing": {LODESTAR_flightOn};
        case "grenades": {_mode == "FOOT"};
        case "weapon": {_own};
        case "tracker": {!_quick || _editing};
        default {true};
    };
    private _show = LODESTAR_hudOn && _switch && {!(_layout getOrDefault [_x, [0, 0, 1, false]] select 3)};
    if (_show isNotEqualTo (_parts getOrDefault ["show_" + _x, 0])) then {
        _parts set ["show_" + _x, _show];
        private _controls = _layers getOrDefault [_x, []];
        {_x ctrlShow _show} forEach _controls;
    };
} forEach ["visor", "compass", "health", "path", "weapon", "grenades", "speed", "height", "tracker", "radio", "squad", "status", "landing"];

// Newest notice in the panel on the left.
private _toast = LODESTAR_toasts param [count LODESTAR_toasts - 1, []];
if (_layout get "toast" select 3) then {_toast = []};
if (_toast isEqualTo [] && _editing && {!(_layout get "toast" select 3)}) then {_toast = ["Example message", "Messages, orders and contacts show here.", "message"]};
if (_toast isNotEqualTo (_parts getOrDefault ["toast", 0])) then {
    _parts set ["toast", _toast];
    [_display, "toast"] call LODESTAR_fnc_clear;
    if (_toast isNotEqualTo []) then {
        _toast params ["_title", "_text", "_kind"];
        private _colour = switch (_kind) do {
            case "order": {[GOLD,1]};
            case "sensor";
            case "contact": {[HOSTILE,1]};
            case "threat": {[[HOLO,1]] call LODESTAR_fnc_accent};
            default {[HOLO,1]};
        };
        if (["lines"] call LODESTAR_fnc_pref) then {
            {
                _x params ["_file", "_tint"];
                private _plate = [_display, "toast", "LODESTAR_Picture", [7 + LODESTAR_aside, 44, 44, 17]] call LODESTAR_fnc_create;
                _plate ctrlSetText _file;
                _plate ctrlSetTextColor _tint;
            } forEach [[UI(call_fill), [SCREEN,0.72]], [UI(call_line), [_colour, [PALE,1]] select (_kind == "message")]];
        } else {
            [_display, "toast", [7 + LODESTAR_aside, 44, 44, 17], [SCREEN,1], _colour, [0,0,0,0]] call LODESTAR_fnc_panel;
        };
        [_display, "toast", [8.5 + LODESTAR_aside, 45, 40, 3.4], _title, 2.7, _colour, "LEFT", true] call LODESTAR_fnc_text;
        [_display, "toast", [8.5 + LODESTAR_aside, 48.6, 41, 8.4], _text, 2.6, [ICE,1], "MULTI"] call LODESTAR_fnc_text;
        if (_kind == "message") then {
            [_display, "toast", [8.5 + LODESTAR_aside, 57, 40, 3.2], format ["Press %1 to reply", ["LODESTAR_chat"] call LODESTAR_fnc_keyText], 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text;
        };
        if (_kind == "order") then {
            [_display, "toast", [8.5 + LODESTAR_aside, 57, 40, 3.2], format ["Press %1 to accept", ["LODESTAR_accept"] call LODESTAR_fnc_keyText], 2.4, [ICE_DIM,1]] call LODESTAR_fnc_text;
        };
    };
};

// Orders for our group, as markers in the world.
LODESTAR_goals = (["ORDER"] call LODESTAR_fnc_records select {
    _x select REC_DATA select 0 == group player && {_x select REC_DATA select ORDER_STATE != "DONE"}
}) apply {
    private _place = +(_x select REC_DATA select 3);
    _place set [2, 2];
    [_place, _x select REC_DATA select 2, [1,1,1,1]]
};
if (!LODESTAR_hudOn) exitWith {};

// Who the tracker shows: one mark for each vehicle, and none for the people in yours. fn_drawMap draws them.
private _range = ["range"] call LODESTAR_fnc_pref;
LODESTAR_blips = [];
if (_parts getOrDefault ["show_tracker", false]) then {
    private _side = side group player;
    private _friends = (allUnits select {vehicle _x != vehicle player && {isNull objectParent _x || {_x == effectiveCommander objectParent _x}} && {side group _x == _side} && {_x distance2D player < _range} && {alive _x}}) apply {[_x, [FRIENDLY,1], "arrow"]};
    private _contacts = (["CONTACT"] call LODESTAR_fnc_records select {(_x select REC_DATA select 1) distance2D player < _range * 3}) apply {[_x select REC_DATA select 1, [HOSTILE,1], "diamond"]};
    private _goals = LODESTAR_goals apply {[_x select 0, [GOLD,1], "diamond"]};
    LODESTAR_blips = (_goals + _contacts + _friends) select [0, 24];
    if (_parts get "trackerRange" != _range) then {
        _parts set ["trackerRange", _range];
        [_parts get "trackerMaps", 2 * _range / 0.84] call LODESTAR_fnc_roundView;
    };
};
(_parts get "grid") ctrlSetText format ["Grid %1", mapGridPosition player];
(_parts get "range") ctrlSetText format ["%1 m around you", _range];

// Your own health.
if (_parts getOrDefault ["show_health", false]) then {
    ([player] call LODESTAR_fnc_health) params ["_health", "_down"];
    private _colour = switch (true) do {
        case (_health > 0.7): {[[HOLO,1], [PALE,1]] select (["lines"] call LODESTAR_fnc_pref)};
        case (_health > 0.35): {[GOLD,1]};
        default {[HOSTILE,1]};
    };
    if ("healthBar" in _parts) then {[_display, _health, _colour] call LODESTAR_fnc_healthBar};
    private _lit = if (_down) then {1} else {ceil (20 * _health - 0.01)};
    {_x ctrlSetTextColor ([[SCREEN,0.55], _colour] select (_forEachIndex < _lit))} forEach (_parts get "healthMarks");
    private _bleeding = isBleeding player || {player getVariable ["ace_medical_woundBleeding", 0] > 0};
    private _text = _parts get "healthText";
    _text ctrlSetText (switch (true) do {
        case (_down): {"Down"};
        case (_bleeding): {"Bleeding"};
        case (player getVariable ["ace_medical_inPain", false]): {"In pain"};
        default {""};
    });
    _text ctrlSetTextColor ([[GOLD,1], [HOSTILE,1]] select (_down || _bleeding));
};
if (_own || {_parts getOrDefault ["show_grenades", false]}) then {call LODESTAR_fnc_hudWeapon};
private _way = call LODESTAR_fnc_navText;
if (_way == "") then {_way = call LODESTAR_fnc_goalText};
if (_way == "" && _editing) then {_way = "The way to your order or flight path"};
(_parts get "next") ctrlSetText _way;

// Timers and threat level.
private _status = call LODESTAR_fnc_statusLines;
if (_status isEqualTo [] && _editing) then {_status = [["0:30  Example timer", [ICE,1]], ["Threat: raised", [GOLD,1]]]};
{
    (_status param [_forEachIndex, ["", [ICE,1]]]) params ["_text", "_colour"];
    _x ctrlSetText _text;
    _x ctrlSetTextColor _colour;
} forEach (_parts get "status");

// The landing zone, for pilots.
if (_parts getOrDefault ["show_landing", false]) then {
    private _lines = call LODESTAR_fnc_landingLines;
    if (_lines isEqualTo [] && _editing) then {_lines = [["Landing zone: clear", [GOOD,1]], ["1.2 km, 340°", [ICE,1]], ["Wind 5 m/s from the left", [ICE,1]]]};
    {
        (_lines param [_forEachIndex, ["", [ICE,1]]]) params ["_text", "_colour"];
        _x ctrlSetText _text;
        _x ctrlSetTextColor _colour;
    } forEach (_parts get "landing");
};

// What each radio is set to.
if (_parts getOrDefault ["show_radio", false]) then {
    private _lines = (call LODESTAR_fnc_radios) apply {_x call LODESTAR_fnc_radioLine};
    {_x ctrlSetText (_lines param [_forEachIndex, ""])} forEach (_parts get "radio");
};

// Squad list, own name lowest.
if (_parts getOrDefault ["show_squad", false]) then {
    private _squad = [player] + (units group player - [player]);
    {
        _x params ["_nameControl", "_marks", "_stateControl"];
        private _unit = _squad param [_forEachIndex, objNull];
        private _exists = !isNull _unit;
        _nameControl ctrlSetText (if (_exists) then {[_unit] call LODESTAR_fnc_callsign} else {""});
        ([_unit] call LODESTAR_fnc_health) params ["_health", "_down"];
        private _filled = if (_down) then {1} else {ceil (6 * _health - 0.05)};
        (switch (true) do {
            case (!_exists): {["", [ICE,1]]}; 
            case (!alive _unit): {["Dead", [ICE_DIM,0.7]]};
            case (_down): {["Down", [HOSTILE,1]]};
            case (_health < 0.75): {["Wounded", [GOLD,1]]};
            default {["Ready", [HOLO,1]]};
        }) params ["_state", "_colour"];
        _stateControl ctrlSetText _state;
        _stateControl ctrlSetTextColor ([_colour, [ICE,1]] select (_state == "Ready"));
        {
            _x ctrlShow _exists;
            _x ctrlSetTextColor ([[RAISED,0.8], _colour] select (_forEachIndex < _filled));
        } forEach _marks;
    } forEach (_parts get "squad");
};
