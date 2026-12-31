// Finds the props of a mod that can hold a Lodestar picture or 3D terrain: [start of the class name] call LODESTAR_fnc_listProps
// Returns [class, name, parts, pictures, usable parts guess] and writes the same to the log.
params [["_prefix", "OPTRE_", [""]]];
_prefix = toLowerANSI _prefix;
private _words = ["screen", "display", "monitor", "holo", "console", "terminal", "computer", "laptop", "tablet", "server"];
private _length = count _prefix;
private _found = [];
{
    private _class = configName _x;
    if (toLowerANSI (_class select [0, _length]) != _prefix || {getNumber (_x >> "scope") != 2}) then {continue};
    if (_class isKindOf "AllVehicles" || {_class isKindOf "Logic"} || {_class isKindOf "ReammoBox"}) then {continue};
    private _name = getText (_x >> "displayName");
    private _parts = getArray (_x >> "hiddenSelections");
    private _pictures = getArray (_x >> "hiddenSelectionsTextures");
    if (_parts isEqualTo [] || {"_holo_" in toLowerANSI _class}) then {continue}; // no part to put a picture on
    private _text = toLowerANSI (_class + " " + _name + " " + str _parts + " " + str _pictures);
    if (_words findIf {_x in _text} < 0) then {continue};
    _found pushBack [_class, _name, _parts, _pictures];
} forEach ("true" configClasses (configFile >> "CfgVehicles"));
diag_log text format ["[Lodestar] %1 props of '%2' that may hold a screen:", count _found, _prefix];
{diag_log text format ["[Lodestar] prop %1", _x]} forEach _found;
_found
