// The page a device opens with: the one asked for, Flight in an aircraft, or where you were last. [display, page, page data]
params ["_display", "_page", "_data"];
call LODESTAR_fnc_updateTracks;
if (_page == "" && {objectParent player isKindOf "Air"}) then {_page = "FLIGHT"};
// The wrist terminal is for a quick look, so it always starts with its own page.
if (_page == "" && {_display getVariable "LODESTAR_kind" == "HANDHELD"}) then {_page = "PAD"};
if (_page == "") then {_page = missionNamespace getVariable ["LODESTAR_lastPage", "HOME"]};
[_display, _page, _data] call LODESTAR_fnc_showPage;
