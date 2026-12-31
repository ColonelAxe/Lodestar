// Clears what is open on a device and starts it up in place: [display, page, page data, what]
params ["_display", "_page", "_data", "_key"];
[_display] call LODESTAR_fnc_clear;
_display setVariable ["LODESTAR_refresh", {}];
_display setVariable ["LODESTAR_page", ""];
_display setVariable ["LODESTAR_history", []];
[_display, _page, _data, _key] call LODESTAR_fnc_bootStart;
