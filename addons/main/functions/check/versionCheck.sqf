// Old and new parts of Lodestar mixed look like a broken mod. This says so, and what to do about it. Two ways it happens:
//   A saved game keeps the scripts of the version it was made with, next to the new pictures and config.
//   Two copies are ticked in the launcher.
// Runs each time the game world opens, also from a save. Started from config.cpp, so it is never an old one itself.
if (!hasInterface || {is3DEN}) exitWith {};
// Everything is looked up by name: this runs from a display, where the functions of the mission are not in reach.
private _config = getText (configFile >> "CfgPatches" >> "lodestar_main" >> "versionStr");
private _version = missionNamespace getVariable ["LODESTAR_fnc_scriptVersion", {""}];
private _scripts = call _version;
private _copies = getLoadedModsInfo select {
    private _name = toLowerANSI (_x select 0);
    private _folder = toLowerANSI (_x select 1);
    ["lodestar", "synapseos"] findIf {_x in _name || {_x in _folder}} >= 0
};
diag_log text format ["[Lodestar] Version %1, scripts %2, loaded: %3", _config, _scripts, _copies apply {[_x select 0, _x select 1]}];
private _text = switch (true) do {
    case (count _copies > 1): {
        format ["More than one Lodestar is loaded, so old and new parts are mixed: %1. Close Arma and untick all but the newest in the launcher.", (_copies apply {_x select 1}) joinString ", "]
    };
    case (_config != _scripts): {
        format ["This saved game was made with %1 of Lodestar and still uses its scripts. You now have version %2. Start the mission again from the beginning (Restart, not Resume or Continue).", ["version " + _scripts, "an older version"] select (_scripts == ""), _config]
    };
    default {""};
};
if (_text != "") then {
    _text spawn {
        uiSleep 3;
        [_this, "Lodestar"] spawn (missionNamespace getVariable "BIS_fnc_guiMessage");
    };
};
