// The hologram prop that shows this vehicle, from OPTRE or its First Contact add-on. "" when there is none.
// Goes by name: "OPTRE_holo_pelican" shows every vehicle of OPTRE with "pelican" in its name.
params ["_vehicle"];
if (isNil "LODESTAR_holoWords") then {
    LODESTAR_holoClasses = createHashMap;
    LODESTAR_holoWords = [];
    {
        private _class = configName _x;
        private _lower = toLowerANSI _class;
        private _start = ["optre_holo_", "optre_fc_holo_"] findIf {_lower find _x == 0};
        if (_start >= 0) then {
            private _word = ((_lower select [[11, 14] select _start]) splitString "_") param [0, ""];
            if !(_word in ["", "buildings", "elevator", "data", "eridanus", "antenna", "anti", "barricade", "crate", "gravity", "node", "spire", "watchtower"]) then {
                if (LODESTAR_holoWords findIf {_x select 0 == _word} < 0) then {LODESTAR_holoWords pushBack [_word, _class]};
                // These two go by their army number in class names.
                if (_word == "warthog") then {LODESTAR_holoWords append [["m12_", _class], ["m12a1", _class]]};
                if (_word == "scorpion") then {LODESTAR_holoWords pushBack ["m808", _class]};
            };
        };
    } forEach ("true" configClasses (configFile >> "CfgVehicles"));
};
private _class = typeOf _vehicle;
private _known = LODESTAR_holoClasses get _class;
if (!isNil "_known") exitWith {_known};

private _found = "";
private _text = toLowerANSI (_class + " " + getText (configOf _vehicle >> "displayName"));
if ("optre" in _text) then {
    private _index = LODESTAR_holoWords findIf {(_x select 0) in _text};
    if (_index >= 0) then {_found = LODESTAR_holoWords select _index select 1};
};
LODESTAR_holoClasses set [_class, _found];
_found
