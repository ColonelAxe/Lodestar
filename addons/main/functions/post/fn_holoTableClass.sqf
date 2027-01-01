// The holo table of a loaded sci-fi mod, for command posts that Lodestar sets up itself. "" when there is none.
// A Star Wars one first when such a mod is loaded, otherwise OPTRE's.
if (isNil "LODESTAR_tableClass") then {
    LODESTAR_tableClass = "";
    if (["STARWARS"] call LODESTAR_fnc_modLoaded) then {
        {
            private _class = configName _x;
            private _text = toLowerANSI (_class + " " + getText (_x >> "displayName"));
            if ("holo" in _text && {"table" in _text} && {getNumber (_x >> "scope") == 2} && {!(_class isKindOf "AllVehicles")} && {[_class] call LODESTAR_fnc_universe == "STARWARS"}) exitWith {LODESTAR_tableClass = _class};
        } forEach ("true" configClasses (configFile >> "CfgVehicles"));
    };
    if (LODESTAR_tableClass == "" && {isClass (configFile >> "CfgVehicles" >> "OPTRE_holotable_sm")}) then {LODESTAR_tableClass = "OPTRE_holotable_sm"};
    diag_log text format ["[Lodestar] Holo table for command posts: '%1'", LODESTAR_tableClass];
};
LODESTAR_tableClass
