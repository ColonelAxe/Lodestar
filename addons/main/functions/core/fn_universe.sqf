// Which sci-fi setting a vehicle, unit, prop or piece of clothing belongs to: [class, "CfgVehicles" or "CfgWeapons"]
// Returns "HALO" (OPTRE), "STARWARS" (3AS, its base mod The Great War, and Legion Studios) or "".
// Looks at what the class is built on too, so a unit's own add-on mod with repainted vehicles and armour counts as well.
params ["_class", ["_root", "CfgVehicles"]];
if (_class == "") exitWith {""};
if (isNil "LODESTAR_universes") then {LODESTAR_universes = createHashMap};
private _key = _root + toLowerANSI _class;
private _known = LODESTAR_universes get _key;
if (!isNil "_known") exitWith {_known};

private _found = "";
private _config = configFile >> _root >> _class;
while {_found == "" && {isClass _config}} do {
    private _name = toLowerANSI configName _config;
    if (_name select [0, 5] == "land_") then {_name = _name select [5]};
    private _author = toLowerANSI getText (_config >> "author");
    _found = switch (true) do {
        case (_name select [0, 6] == "optre_"): {"HALO"};
        case (["3as_", "jlts_"] findIf {_name find _x == 0} >= 0): {"STARWARS"};
        // Short, so other mods may use them too: only when Legion Studios or 3AS is there.
        case (["ls_", "lsd_", "lsi_"] findIf {_name find _x == 0} >= 0 && {["STARWARS"] call LODESTAR_fnc_modLoaded}): {"STARWARS"};
        case ("legion studios" in _author || {"3rd army studios" in _author}): {"STARWARS"};
        default {""};
    };
    _config = inheritsFrom _config;
};
LODESTAR_universes set [_key, _found];
_found
