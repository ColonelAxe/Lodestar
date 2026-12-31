#include "..\..\theme.hpp"
// Replaces what the device shows. Data is a hashmap the page can keep its state in.
params ["_display", "_page", ["_data", createHashMap], ["_back", false]];
// Remember where the player was, for the Back button.
private _history = _display getVariable ["LODESTAR_history", []];
private _old = _display getVariable ["LODESTAR_page", ""];
if (!_back && {!(_old in ["", _page])}) then {
    _history pushBack [_old, [_display] call LODESTAR_fnc_keepPage];
    if (count _history > 20) then {_history deleteAt 0};
};
_display setVariable ["LODESTAR_history", _history];
[_display] call LODESTAR_fnc_clear;
_display setVariable ["LODESTAR_page", _page];
_display setVariable ["LODESTAR_data", _data];
_display setVariable ["LODESTAR_refresh", {}];
(_display getVariable "LODESTAR_grid") params ["", "", "", "", "_w"];
if !(_page in ["PAD", "CONSOLE", "VIEW", "FLIGHT", "QUICK", "ZEUS", "ZEUS_CAMERA"]) then {LODESTAR_lastPage = _page};

if (_page == "QUICK") exitWith {[_display, _data] call LODESTAR_fnc_pageQuick};

// The command post panel opens without a device, so from there Back only goes to pages already seen.
private _canBack = _history isNotEqualTo [] || {!(_page in ["HOME", "PAD", "CONSOLE", "ZEUS", "ZEUS_CAMERA"])};
if (_canBack) then {
    ([_display, "head", [2, 1.6, 5, 4.6], "", {[_this select 1] call LODESTAR_fnc_goBack}, [], "PLAIN", UI(icon_back)] call LODESTAR_fnc_button) ctrlSetTooltip "Back";
};
[_display, "head", [[2, 7.6] select _canBack, 1.4, 40, 5], switch (_page) do {
    case "HOLOCOM": {"Holocom"};
    case "COMMS": {"Comms"};
    case "ZEUS_CAMERA";
    case "CAMERAS": {"Cameras"};
    case "PHOTOS": {"Photos"};
    case "REPORTS": {"Reports"};
    case "SETTINGS": {"Settings"};
    case "RADIO": {"Radio"};
    case "VEHICLES": {"Vehicles"};
    case "DRONES": {"Drones"};
    case "TIMERS": {"Timers"};
    case "SENSORS": {"Sensors"};
    case "CAMPAIGN": {"Campaign"};
    case "FLIGHT": {"Flight"};
    case "ZEUS";
    case "POSTS";
    case "CONSOLE": {"Command post"};
    case "VIEW": {"Move the map"};
    default {"Lodestar"};
}, 3.9, [ICE,1], "LEFT", true] call LODESTAR_fnc_text;
([_display, "head", [_w - 7, 1.6, 5, 4.6], "", {(_this select 1) closeDisplay 2}, [], "PLAIN", UI(icon_close)] call LODESTAR_fnc_button) ctrlSetTooltip "Close";
if (!(_page in ["HOME", "CONSOLE", "VIEW", "ZEUS", "ZEUS_CAMERA"]) && {[player] call LODESTAR_fnc_deviceKind != ""}) then {
    ([_display, "head", [_w - 12.6, 1.6, 5, 4.6], "", {[_this select 1, "HOME"] call LODESTAR_fnc_showPage}, [], "PLAIN", UI(icon_apps)] call LODESTAR_fnc_button) ctrlSetTooltip "All apps";
};

[_display, _data] call (switch (_page) do {
    case "PAD": {LODESTAR_fnc_pagePad};
    case "HOLOCOM": {LODESTAR_fnc_pageHolocom};
    case "COMMS": {LODESTAR_fnc_pageComms};
    case "CAMERAS": {LODESTAR_fnc_pageCameras};
    case "REPORTS": {LODESTAR_fnc_pageReports};
    case "PHOTOS": {LODESTAR_fnc_pagePhotos};
    case "ZEUS": {LODESTAR_fnc_pageZeus};
    case "ZEUS_CAMERA": {LODESTAR_fnc_pageZeusCamera};
    case "SETTINGS": {LODESTAR_fnc_pageSettings};
    case "RADIO": {LODESTAR_fnc_pageRadio};
    case "VEHICLES": {LODESTAR_fnc_pageVehicles};
    case "DRONES": {LODESTAR_fnc_pageDrones};
    case "TIMERS": {LODESTAR_fnc_pageTimers};
    case "SENSORS": {LODESTAR_fnc_pageSensors};
    case "CAMPAIGN": {LODESTAR_fnc_pageCampaign};
    case "FLIGHT": {LODESTAR_fnc_pageFlight};
    case "POSTS": {LODESTAR_fnc_pagePosts};
    case "CONSOLE": {LODESTAR_fnc_pageConsole};
    case "VIEW": {LODESTAR_fnc_pageView};
    default {LODESTAR_fnc_pageHome};
});
call LODESTAR_fnc_refreshDevice;
