// Whether OPTRE's own visor display (VISR) is on screen. Then our visor leaves out what that one shows.
// OPTRE documents no way to ask, so this looks for a display of its HUD addon with something visible in it.
// "In use" or "Not used" in Settings overrules it.
private _choice = ["visr"] call LODESTAR_fnc_pref;
if (_choice != "auto") exitWith {_choice == "on"};
if (isNil "LODESTAR_visrNames") then {
    // Names under which its displays could be kept: the class, and every word in the code that opens it.
    LODESTAR_visrNames = [];
    {
        private _code = getText (_x >> "onLoad");
        private _from = toLowerANSI ((configSourceAddonList _x + [configName _x]) joinString " ");
        if ("optre" in _from && {"hud" in _from || {"visr" in _from}}) then {
            LODESTAR_visrNames pushBackUnique toLowerANSI configName _x;
            {LODESTAR_visrNames pushBackUnique toLowerANSI _x} forEach (_code splitString "[]() ,;=""'");
        };
    } forEach ("true" configClasses (configFile >> "RscTitles"));
    LODESTAR_visrLoaded = LODESTAR_visrNames isNotEqualTo [] || {("'optre' in toLowerANSI configName _x" configClasses (configFile >> "CfgPatches")) isNotEqualTo []};
    LODESTAR_visrSearch = 0;
    if (LODESTAR_visrLoaded) then {diag_log text format ["[Lodestar] VISR names: %1", LODESTAR_visrNames]};
};
if (!LODESTAR_visrLoaded) exitWith {false};
// Not known yet: once a minute, look through everything that is kept for the interface.
if (diag_tickTime > LODESTAR_visrSearch) then {
    LODESTAR_visrSearch = diag_tickTime + 60;
    {LODESTAR_visrNames pushBackUnique _x} forEach (allVariables uiNamespace select {"visr" in _x || {"optre" in _x && {"hud" in _x}}});
};
private _found = LODESTAR_visrNames findIf {
    private _display = uiNamespace getVariable [_x, 0];
    _display isEqualType displayNull && {!isNull _display} && {allControls _display findIf {ctrlShown _x && {ctrlFade _x < 0.95}} >= 0}
};
if (_found >= 0 && {!(missionNamespace getVariable ["LODESTAR_visrOn", false])}) then {diag_log text format ["[Lodestar] VISR on: %1", LODESTAR_visrNames select _found]};
_found >= 0
