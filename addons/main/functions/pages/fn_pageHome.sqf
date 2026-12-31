#include "..\..\theme.hpp"
#include "..\..\shared.hpp"
params ["_display", "_data"];
(_display getVariable "LODESTAR_grid") params ["", "", "", "_uh", "_w", "_h"];
[_display, "page", [_w - 60, 1.9, 38, 4], format ["Version %1", getText (configFile >> "CfgPatches" >> "lodestar_main" >> "versionStr")], 2.3, [ICE_DIM,1], "RIGHT"] call LODESTAR_fnc_text;

// The device itself: put it down for others, or pick up the one you are using.
if (!isNull LODESTAR_prop) then {
    [_display, "page", [_w - 19.4, 1.6, 11, 4.6], "Pick up", {
        private _prop = LODESTAR_prop;
        (_this select 1) closeDisplay 2;
        [_prop] call LODESTAR_fnc_pickUp;
    }] call LODESTAR_fnc_button;
} else {
    if (isNull objectParent player && {"LODESTAR_Tablet" in items player || {"LODESTAR_Handheld" in items player}}) then {
        [_display, "page", [_w - 19.4, 1.6, 11, 4.6], "Put down", {
            // With both on you: the one you are holding.
            private _wrist = (_this select 1) getVariable "LODESTAR_kind" == "HANDHELD" && {"LODESTAR_Handheld" in items player};
            (_this select 1) closeDisplay 2;
            [["", "LODESTAR_Handheld"] select _wrist] call LODESTAR_fnc_putDown;
        }] call LODESTAR_fnc_button;
    };
};

// Sixteen apps, four by four: a picture, the name, and a line that says what is going on.
private _tw = (_w - 4) / 4;
private _small = _h < 70;
private _th = (_h - 10) / 4;
private _side = [9.4, 6.6] select _small;
{
    _x params ["_page", "_name", "_icon"];
    private _x0 = 2 + (_forEachIndex % 4) * _tw;
    private _y0 = 8.4 + floor (_forEachIndex / 4) * _th;
    private _button = [_display, "page", [_x0 + _tw / 2 - 12, _y0, 24, _th - 0.8], "", {
        params ["_page", "_display"];
        // These two lie over your view instead of in the device.
        if (_page in ["QUICK", "LAYOUT"]) exitWith {
            _display closeDisplay 2;
            [{[_this] call LODESTAR_fnc_openDevice}, _page, 0.1] call CBA_fnc_waitAndExecute;
        };
        [_display, _page] call LODESTAR_fnc_showPage;
    }, _page, "PLAIN"] call LODESTAR_fnc_button;
    _button ctrlSetTooltip _name;
    private _left = _x0 + _tw / 2 - _side / 2;
    private _picture = [_display, "page", "LODESTAR_PictureKeep", [_left, _y0 + 0.6, _side, _side]] call LODESTAR_fnc_create;
    _picture ctrlSetText _icon;
    private _row = _y0 + _side + ([0.8, 0.5] select _small);
    [_display, "page", [_x0, _row, _tw, 3.2], _name, [2.7, 2.4] select _small, [ICE,1], "CENTER", true] call LODESTAR_fnc_text;
    _data set [_page, [_display, "page", [_x0, _row + ([2.8, 2.4] select _small), _tw, 2.6], "", [2.1, 1.9] select _small, [ICE_DIM,1], "CENTER"] call LODESTAR_fnc_text];
    // The red number on the corner of an app that wants your attention.
    if (_page in ["COMMS", "SENSORS"]) then {
        private _dot = [_display, "page", "LODESTAR_PictureKeep", [_left + _side - 2.4, _y0 - 0.2, 3.6, 3.6]] call LODESTAR_fnc_create;
        _dot ctrlSetText UI(badge);
        _dot ctrlSetTextColor [0.82,0.25,0.21,1];
        _data set [_page + "_BADGE", [_dot, [_display, "page", [_left + _side - 2.9, _y0 - 0.2, 4.6, 3.6], "", 2.1, [ICE,1], "CENTER", true] call LODESTAR_fnc_text]];
    };
} forEach [
    ["HOLOCOM", "Holocom", UI(app_holocom)],
    ["COMMS", "Comms", UI(app_comms)],
    ["REPORTS", "Reports", UI(app_reports)],
    ["CAMPAIGN", "Campaign", UI(app_campaign)],
    ["TIMERS", "Timers", UI(app_timers)],
    ["FLIGHT", "Flight", UI(app_flight)],
    ["VEHICLES", "Vehicles", UI(app_vehicles)],
    ["CAMERAS", "Cameras", UI(app_cameras)],
    ["DRONES", "Drones", UI(app_drones)],
    ["PHOTOS", "Photos", UI(app_photos)],
    ["RADIO", "Radio", UI(app_radio)],
    ["SENSORS", "Sensors", UI(app_sensors)],
    ["POSTS", "Posts", UI(app_posts)],
    ["QUICK", "Quick map", UI(app_quick)],
    ["LAYOUT", "HUD layout", UI(app_layout)],
    ["SETTINGS", "Settings", UI(app_settings)]
];

_display setVariable ["LODESTAR_refresh", {
    params ["", "_data"];
    private _unread = 0;
    {_unread = _unread + _y} forEach LODESTAR_unread;
    private _count = {
        params ["_number", "_one", "_many", "_none"];
        if (_number == 0) exitWith {_none};
        format ["%1 %2", _number, [_many, _one] select (_number == 1)]
    };
    (_data get "HOLOCOM") ctrlSetText ([count LODESTAR_tracks, "friendly group", "friendly groups", "Map and units"] call _count);
    (_data get "COMMS") ctrlSetText ([_unread, "new message", "new messages", "No new messages"] call _count);
    (_data get "COMMS") ctrlSetTextColor ([[ICE_DIM,1], [GOLD,1]] select (_unread > 0));
    (_data get "CAMERAS") ctrlSetText ([count call LODESTAR_fnc_sources, "camera live", "cameras live", "No cameras"] call _count);
    (_data get "DRONES") ctrlSetText ([count call LODESTAR_fnc_drones, "drone to fly", "drones to fly", "None"] call _count);
    (_data get "REPORTS") ctrlSetText ([count (["ORDER", "CONTACT", "PHOTO"] call LODESTAR_fnc_records), "report", "reports", "Orders, contacts"] call _count);
    (_data get "POSTS") ctrlSetText ([{_x select POST_NAME != ""} count (missionNamespace getVariable ["LODESTAR_posts", []]), "command post", "command posts", "None here"] call _count);
    private _radios = call LODESTAR_fnc_radios;
    (_data get "RADIO") ctrlSetText (if (_radios isEqualTo []) then {["No radio", "Multiplayer only"] select (!isNil "TFAR_fnc_radiosList" && {!isMultiplayer})} else {["", _radios select 0 select 1] call LODESTAR_fnc_radioLine});
    (_data get "FLIGHT") ctrlSetText ([count call LODESTAR_fnc_routes, "path", "paths", "No flight path"] call _count);
    (_data get "PHOTOS") ctrlSetText ([count call LODESTAR_fnc_photos, "photo", "photos", ["LODESTAR_photo"] call LODESTAR_fnc_keyText] call _count);
    private _timers = call LODESTAR_fnc_timers select {_x select 0 > 0};
    (_data get "TIMERS") ctrlSetText (if (_timers isEqualTo []) then {"None running"} else {format ["%1  %2", [_timers select 0 select 0] call LODESTAR_fnc_clock, _timers select 0 select 1]});
    (_data get "TIMERS") ctrlSetTextColor ([[GOLD,1], [ICE_DIM,1]] select (_timers isEqualTo []));
    (_data get "VEHICLES") ctrlSetText ([count (call LODESTAR_fnc_fleet select {alive _x}), "vehicle", "vehicles", "None"] call _count);
    private _sensors = call LODESTAR_fnc_sensors;
    private _alerts = {_x select 3} count _sensors;
    (_data get "SENSORS") ctrlSetText (if (_alerts > 0) then {[_alerts, "alert", "alerts", ""] call _count} else {[count _sensors, "sensor", "sensors", "None placed"] call _count});
    (_data get "SENSORS") ctrlSetTextColor ([[ICE_DIM,1], [HOSTILE,1]] select (_alerts > 0));
    {
        _x params ["_page", "_number"];
        (_data get (_page + "_BADGE")) params ["_dot", "_text"];
        {_x ctrlShow (_number > 0)} forEach [_dot, _text];
        _text ctrlSetText str (_number min 99);
    } forEach [["COMMS", _unread], ["SENSORS", _alerts]];
    private _war = [] call LODESTAR_fnc_war;
    (_data get "CAMPAIGN") ctrlSetText (if (_war isEqualTo []) then {"None running"} else {[{_x select 3 == "OURS"} count ([_war] call LODESTAR_fnc_warPlaces), "place held", "places held", _war select WAR_NAME] call _count});
    (_data get "QUICK") ctrlSetText "Over your view";
    (_data get "LAYOUT") ctrlSetText "Move the parts";
    (_data get "SETTINGS") ctrlSetText "Display and sound";
}];
