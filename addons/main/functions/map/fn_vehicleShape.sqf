// Name of the picture that shows this vehicle on the map, seen from above. "" when there is none.
// Goes by class and display name, so it follows other mods without needing them.
params ["_vehicle"];
if (isNil "LODESTAR_shapes") then {LODESTAR_shapes = createHashMap};
private _class = typeOf _vehicle;
private _known = LODESTAR_shapes get _class;
if (!isNil "_known") exitWith {_known};

private _text = toLowerANSI (_class + " " + getText (configOf _vehicle >> "displayName"));
private _halo = "optre" in _text;
private _wars = [_class] call LODESTAR_fnc_universe == "STARWARS";
private _shape = if (_wars) then {[_class] call LODESTAR_fnc_starWarsShape} else {""};
if (!_wars) then {{
    _x params ["_words", "_kinds", "_picture"];
    // The kind keeps a Falcon jet or a Warthog aircraft from other mods apart.
    if (_words findIf {_x in _text} >= 0 && {_halo || {_kinds findIf {_vehicle isKindOf _x} >= 0}}) exitWith {_shape = _picture};
} forEach [
    [["pelican"], ["Air"], "dropship"],
    [["falcon"], ["Helicopter"], "tiltrotor"],
    [["hornet", "sparrowhawk"], ["Helicopter"], "fanlift"],
    [["longsword", "shortsword", "sabre", "broadsword", "yss"], ["Plane"], "starfighter"],
    [["warthog", "m12_", "m12a1", "m12 ", "rchog"], ["Car"], "scout"],
    [["mongoose", "m274"], ["Car"], "quad"],
    [["scorpion", "m808"], ["Tank"], "heavytank"],
    [["banshee"], ["Air"], "glider"],
    [["phantom", "spirit"], ["Helicopter"], "lander"],
    [["ghost", "chopper", "spectre", "revenant"], ["Car", "Tank"], "skimmer"],
    [["wraith", "locust"], ["Tank", "Car"], "hovertank"]
]};
if (_shape == "") then {
    _shape = switch (true) do {
        case (unitIsUAV _vehicle): {"drone"};
        case (_vehicle isKindOf "Helicopter"): {"helicopter"};
        case (_vehicle isKindOf "Air"): {"plane"};
        case (_vehicle isKindOf "Wheeled_APC_F"): {"apc"};
        case (_vehicle isKindOf "Tank"): {"tank"};
        case (_vehicle isKindOf "Ship"): {"boat"};
        case (_vehicle isKindOf "Truck_F"): {"truck"};
        case (_vehicle isKindOf "Quadbike_01_base_F"): {"quad"};
        case (_vehicle isKindOf "Car"): {"car"};
        default {""};
    };
};
LODESTAR_shapes set [_class, _shape];
_shape
