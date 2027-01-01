// Server only, for the demo and the prop check: puts down one of each well-known OPTRE and Star Wars vehicle, to see
// their symbols on the map. [corner of the parking, step between vehicles] call LODESTAR_fnc_showVehicles
params ["_corner", "_step"];
private _classes = [];
if (["HALO"] call LODESTAR_fnc_modLoaded || {["STARWARS"] call LODESTAR_fnc_modLoaded}) then {
    _classes = "getNumber (_x >> 'scope') == 2 && {getNumber (_x >> 'side') in [0, 1, 2]}" configClasses (configFile >> "CfgVehicles") apply {configName _x};
    _classes = _classes select {_x isKindOf "AllVehicles" && {!(_x isKindOf "Man")} && {!(_x isKindOf "StaticWeapon")} && {[_x] call LODESTAR_fnc_universe != ""}};
};
private _picked = [];
// Star Wars: the first of each symbol. The very large ones stay away.
private _shapes = ["lander", ""];
{
    private _shape = [_x] call LODESTAR_fnc_starWarsShape;
    if !(_shape in _shapes) then {
        _shapes pushBack _shape;
        _picked pushBack [_x, format ["%1 %2", ["Talon", "Hammer"] select (_x isKindOf "LandVehicle"), count _shapes - 2]];
        diag_log text format ["[Lodestar] vehicle %1 has symbol %2", _x, _shape];
    };
} forEach (_classes select {[_x] call LODESTAR_fnc_universe == "STARWARS"});
// OPTRE's own, when there is nothing from Star Wars to show.
if (_picked isEqualTo []) then {
    private _halo = _classes select {[_x] call LODESTAR_fnc_universe == "HALO" && {getNumber (configFile >> "CfgVehicles" >> _x >> "side") == 1}};
    {
        _x params ["_words", "_name"];
        private _index = _halo findIf {
            private _text = toLowerANSI (_x + " " + getText (configFile >> "CfgVehicles" >> _x >> "displayName"));
            _words findIf {_x in _text} >= 0
        };
        if (_index >= 0) then {_picked pushBack [_halo select _index, _name]};
    } forEach [[["pelican"], "Kestrel 1"], [["falcon"], "Kestrel 2"], [["hornet"], "Kestrel 3"], [["warthog", "m12 "], "Anvil 3"], [["scorpion", "m808"], "Anvil 4"], [["mongoose", "m274"], "Anvil 5"], [["longsword"], "Kestrel 4"]];
};
{
    _x params ["_class", "_name"];
    private _spot = _corner vectorAdd [(_forEachIndex % 7) * _step, -70 * floor (_forEachIndex / 7), 0];
    private _vehicle = createVehicle [_class, _spot, [], 20, "NONE"];
    createVehicleCrew _vehicle;
    private _group = createGroup [west, true];
    crew _vehicle joinSilent _group;
    _group setGroupIdGlobal [_name];
} forEach (_picked select [0, 28]);
_picked select [0, 28]
