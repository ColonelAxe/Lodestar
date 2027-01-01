// Whether a mod of this setting is loaded: ["HALO"] (OPTRE) or ["STARWARS"] (3AS, The Great War, Legion Studios) call LODESTAR_fnc_modLoaded
// Star Wars units usually run OPTRE too, so with both loaded everything that has to choose goes for Star Wars.
params ["_universe"];
if (isNil "LODESTAR_modsLoaded") then {
    private _halo = false;
    private _wars = "";
    {
        // By name and by Workshop number: 3AS, The Great War, Legion Studios Core and its test version.
        private _mod = toLowerANSI str _x;
        private _words = (_mod splitString " _-") joinString " ";
        if ("legion studios" in _words || {["2058554822", "1940589429", "2162749089", "2127086295"] findIf {_x in _mod} >= 0}) then {_wars = _x select 0};
    } forEach getLoadedModsInfo;
    {
        private _name = toLowerANSI configName _x;
        if (_name find "optre_" == 0) then {_halo = true};
        // For packs that hold these mods under another name. "ls_" alone is too common, so that one needs its author.
        if (_wars == "" && {["3as_", "jlts_"] findIf {_name find _x == 0} >= 0 || {["ls_", "lsd_", "lsi_"] findIf {_name find _x == 0} >= 0 && {"legion" in toLowerANSI getText (_x >> "author")}}}) then {_wars = configName _x};
    } forEach ("true" configClasses (configFile >> "CfgPatches"));
    LODESTAR_modsLoaded = [_halo, _wars != ""];
    diag_log text format ["[Lodestar] OPTRE loaded: %1, Star Wars mods loaded: %2 %3", _halo, _wars != "", _wars];
};
LODESTAR_modsLoaded select (_universe == "STARWARS")
