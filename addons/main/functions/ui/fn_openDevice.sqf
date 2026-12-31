#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// [page, page data, true for the wrist terminal while you also carry a tablet] call LODESTAR_fnc_openDevice.
// The command post panel opens without a device.
params [["_page", ""], ["_data", createHashMap], ["_wrist", false]];

private _open = uiNamespace getVariable ["LODESTAR_device", displayNull];
if (!isNull _open) exitWith {_open closeDisplay 2};
private _zeus = _page in ["ZEUS", "ZEUS_CAMERA"]; // Zeus needs no device, and no living body
if (!_zeus && {!alive player || {lifeState player == "INCAPACITATED"} || {player getVariable ["ACE_isUnconscious", false]}}) exitWith {};

private _kind = if (_page == "CONSOLE" || _zeus) then {"TABLET"} else {[player] call LODESTAR_fnc_deviceKind};
if (_wrist && {"LODESTAR_Handheld" in items player}) then {_kind = "HANDHELD"};
if (_kind == "") exitWith {hint "You need a Lodestar tablet or wrist terminal for this."};
if (_page == "QUICK" && {(["DEVICE"] call LODESTAR_fnc_bootTime) select 0 < 0}) exitWith {hint "Lodestar has no power yet."};
if (!createDialog "LODESTAR_Device") exitWith {};
private _display = findDisplay DEVICE_IDD;
uiNamespace setVariable ["LODESTAR_device", _display];

// Size of the usable screen in grid units, and how tall one unit is.
([[120, 76, 0.0105], [96, 60, 0.0105]] select (_kind == "HANDHELD")) params ["_w", "_h", "_unit"];
// The lit part of the screen is _w by _h of the casing's own units. A page keeps its height of _h, and the bar with
// the clock stands above it, so everything is drawn a little smaller to stay inside: _k casing units in one page unit.
private _bar = 3.2;
private _k = _h / (_h + _bar);
private _uh = _k * ((safeZoneH * _unit) min (safeZoneW / ((_w + ([22, 45] select (_kind == "HANDHELD"))) * 0.75)));
private _uw = _uh * 0.75;
_w = _w / _k;
_display setVariable ["LODESTAR_grid", [safeZoneX + safeZoneW / 2 - _w * _uw / 2, safeZoneY + safeZoneH / 2 + (_bar - _h) * _uh / 2, _uw, _uh, _w, _h]];
_display setVariable ["LODESTAR_layers", createHashMap];
_display setVariable ["LODESTAR_kind", switch (true) do {case _zeus: {"ZEUS"}; case (_page == "CONSOLE"): {"POST"}; default {_kind}}];
_display setVariable ["LODESTAR_post", _data getOrDefault ["post", -1]];

if (_page == "LAYOUT") exitWith {
    _uh = safeZoneH / 100;
    _uw = _uh * 0.75;
    _display setVariable ["LODESTAR_kind", "LAYOUT"];
    _display setVariable ["LODESTAR_grid", [safeZoneX, safeZoneY, _uw, _uh, safeZoneW / _uw, 100]];
    [_display] call LODESTAR_fnc_layoutEditor;
};
if (_page == "QUICK") exitWith {
    // Only a map in the corner, over the game: no frame, and you keep seeing where you go.
    _uh = safeZoneH / 100;
    _uw = _uh * 0.75;
    _display setVariable ["LODESTAR_kind", "QUICK"];
    _display setVariable ["LODESTAR_grid", [safeZoneX + safeZoneW - 66 * _uw, safeZoneY + 36 * _uh, _uw, _uh, 58, 54]];
    call LODESTAR_fnc_updateTracks;
    [_display, _page, _data] call LODESTAR_fnc_showPage;
};

([[10, 7], [22, 15]] select (_kind == "HANDHELD")) params ["_edgeX", "_edgeY"]; // how far the picture of the casing passes the lit part
private _frame = [_display, "frame", "LODESTAR_Picture", [-_edgeX / _k, -_bar - _edgeY / _k, _w + 2 * _edgeX / _k, (_h + 2 * _edgeY) / _k]] call LODESTAR_fnc_create;
_frame ctrlSetText ([UI(frame_tablet), UI(frame_handheld)] select (_kind == "HANDHELD"));
// The keys on the casing work: power, home and back. Their places follow art/hardware.py.
([[125.6, 5, 8.6, 12.5], [102.5, 6.8, 11.6, 15.56]] select (_kind == "HANDHELD")) params ["_keyX", "_keyW", "_keyH", "_pitch"];
{
    _x params ["_name", "_code"];
    private _key = [_display, "frame", "LODESTAR_Button", [(_keyX - _keyW / 2) / _k, (_h - _bar) / 2 + ((_forEachIndex - 1) * _pitch - _keyH / 2) / _k, _keyW / _k, _keyH / _k]] call LODESTAR_fnc_create;
    _key ctrlSetTooltip _name;
    _key setVariable ["LODESTAR_do", _code];
    _key ctrlAddEventHandler ["ButtonClick", {
        params ["_key"];
        // Wait a frame, as in fn_button.
        [{
            params ["_code", "_display"];
            if (!isNull _display) then {[_display] call _code};
        }, [_key getVariable "LODESTAR_do", ctrlParent _key]] call CBA_fnc_execNextFrame;
    }];
} forEach [
    ["Close", {(_this select 0) closeDisplay 2}],
    [["All apps", "Start page"] select (_kind == "HANDHELD"), {
        params ["_display"];
        private _home = ["HOME", "PAD"] select (_display getVariable "LODESTAR_kind" == "HANDHELD");
        // Nothing to go to while it starts up, or on a panel that is not your own device.
        if (_display getVariable ["LODESTAR_page", ""] in ["", _home] || {(_display getVariable "LODESTAR_kind") in ["POST", "ZEUS"]}) exitWith {};
        [_display, _home] call LODESTAR_fnc_showPage;
    }],
    ["Back", {
        params ["_display"];
        private _page = _display getVariable ["LODESTAR_page", ""];
        if (_page == "" || {_display getVariable ["LODESTAR_history", []] isEqualTo [] && {_page in ["HOME", "PAD", "CONSOLE", "ZEUS", "ZEUS_CAMERA"]}}) exitWith {};
        [_display] call LODESTAR_fnc_goBack;
    }]
];
// The bar at the top: the time, who you are, and where. LODESTAR_fnc_statusBar fills it in.
private _tint = [_display, "frame", "LODESTAR_Fill", [0, -_bar, _w, _bar - 0.4]] call LODESTAR_fnc_create;
private _texts = [["LEFT", true, [ICE,1]], ["CENTER", true, [ICE,1]], ["RIGHT", false, [ICE_DIM,1]]] apply {
    _x params ["_align", "_bold", "_colour"];
    [_display, "frame", [2, -_bar + 0.2, _w - 4, _bar - 0.6], "", 2.1, _colour, _align, _bold] call LODESTAR_fnc_text
};
_display setVariable ["LODESTAR_status", [_tint] + _texts];
[_display] call LODESTAR_fnc_statusBar;
(_display getVariable "LODESTAR_layers") deleteAt "frame"; // the frame and its keys stay when a page is cleared

// The first time in a mission, and after a restart, the device or the command post panel starts up.
private _key = if (_page == "CONSOLE") then {[LODESTAR_posts select (_data get "post"), "PANEL"] call LODESTAR_fnc_postKey} else {"DEVICE"};
if (!_zeus && {[_key] call LODESTAR_fnc_bootNeeded}) exitWith {[_display, _page, _data, _key] call LODESTAR_fnc_bootStart};
[_display, _page, _data] call LODESTAR_fnc_firstPage;
