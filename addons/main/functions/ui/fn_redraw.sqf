// Draws the open page again, such as in the colour of a new threat level.
private _display = uiNamespace getVariable ["LODESTAR_device", displayNull];
if (isNull _display || {!(_display getVariable ["LODESTAR_kind", ""] in ["TABLET", "HANDHELD", "POST"])}) exitWith {};
private _page = _display getVariable ["LODESTAR_page", ""];
if (_page in ["", "VIEW", "PHOTOS"]) exitWith {}; // still starting up, or busy with something a new page would lose
[_display, _page, [_display] call LODESTAR_fnc_keepPage, true] call LODESTAR_fnc_showPage;
