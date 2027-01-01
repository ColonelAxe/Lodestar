// The look of the start-up: the one chosen in the addon settings, or the one that fits the mods that are loaded.
private _look = missionNamespace getVariable ["LODESTAR_bootLook", "AUTO"];
if (_look == "AUTO") then {
    _look = "MARINE";
    // Any Star Wars mod makes it Star Wars, with OPTRE or not. Which army goes by what you wear and your unit.
    if (["STARWARS"] call LODESTAR_fnc_modLoaded) then {
        private _wear = [[uniform player, "CfgWeapons"], [vest player, "CfgWeapons"], [headgear player, "CfgWeapons"], [typeOf player, "CfgVehicles"]] select {_x call LODESTAR_fnc_universe == "STARWARS"};
        private _names = _wear apply {_x select 0};
        if (typeOf player in _names) then {_names append [faction player, getText (configFile >> "CfgFactionClasses" >> faction player >> "displayName")]};
        private _text = toLowerANSI (_names joinString " ");
        private _words = _text splitString " _-/.,()[]'";
        _look = switch (true) do {
            case ("imperial" in _text || {"empire" in _text} || {"stormtrooper" in _text}): {"EMPIRE"};
            case ("rebel" in _text): {"REBEL"};
            case ("cis" in _words || {"droid" in _text} || {"separatist" in _text}): {"CIS"};
            default {"REPUBLIC"};
        };
    };
};
// A unit can put its own name on top.
private _own = trim (missionNamespace getVariable ["LODESTAR_bootName", ""]);
private _key = [_look, _own];
if (_key isNotEqualTo (missionNamespace getVariable ["LODESTAR_bootThemeKey", []])) then {
    private _all = call LODESTAR_fnc_bootThemes;
    private _theme = _all select ((_all findIf {_x get "id" == _look}) max 0);
    if (_own != "") then {
        _theme set ["owner", toUpperANSI (_own select [0, 32])];
        _theme get "pictures" deleteAt "owner";
    };
    LODESTAR_bootThemeNow = _theme;
    LODESTAR_bootThemeKey = _key;
};
LODESTAR_bootThemeNow
