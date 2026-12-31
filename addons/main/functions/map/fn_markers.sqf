#include "..\..\shared.hpp"
// All markers a player can pick, by category: [[category, [[type, name, icon], ...]], ...]
// Ours first, then every marker of the game and of loaded mods, as on the normal map.
if (!isNil "LODESTAR_markerList") exitWith {LODESTAR_markerList};
private _byClass = createHashMap;
{
    private _icon = getText (_x >> "icon");
    if (getNumber (_x >> "scope") > 0 && {_icon != ""} && {toLowerANSI configName _x != "empty"}) then {
        private _name = getText (_x >> "name");
        if (_name == "") then {_name = configName _x};
        (_byClass getOrDefault [getText (_x >> "markerClass"), [], true]) pushBack [configName _x, _name, _icon];
    };
} forEach ("true" configClasses (configFile >> "CfgMarkers"));

private _categories = [];
{
    private _name = getText (configFile >> "CfgMarkerClasses" >> _x >> "displayName");
    if (_name == "") then {_name = ["Other", _x] select (_x != "")};
    _categories pushBack [_name, _y];
} forEach _byClass;
_categories sort true;
LODESTAR_markerList = [["Lodestar", MARKERS apply {[_x, _x call LODESTAR_fnc_markerName, _x call LODESTAR_fnc_markerIcon]}]] + _categories;
LODESTAR_markerList
