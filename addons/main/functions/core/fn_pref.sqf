// Personal choices, kept between missions: [name] call LODESTAR_fnc_pref
params ["_name"];
if (isNil "LODESTAR_prefs") then {
    LODESTAR_prefs = createHashMapFromArray [
        ["hud", true], ["visor", true], ["names", true], ["sound", true], ["range", 250], ["shapes", true], ["holos", true], ["wideMap", false], ["gameInfo", false], ["armaMap", false], ["flight", true], ["cockpit", true], ["layoutFOOT", createHashMap], ["layoutDRIVE", createHashMap], ["layoutFLY", createHashMap], ["layoutFOOTVISR", createHashMap], ["layoutDRIVEVISR", createHashMap], ["layoutFLYVISR", createHashMap], ["linesFOOTVISR", createHashMap], ["linesDRIVEVISR", createHashMap], ["linesFLYVISR", createHashMap], ["visr", "auto"], ["lines", true], ["visorLine", false], ["linesFOOT", createHashMap], ["linesDRIVE", createHashMap], ["linesFLY", createHashMap], ["ink", "gold"], ["markerType", "point"], ["cockpitMetres", 4000], ["callsign", ""]
    ];
    LODESTAR_prefs merge [profileNamespace getVariable ["LODESTAR_prefs", createHashMap], true];
};
LODESTAR_prefs get _name
