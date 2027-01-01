#include "..\..\shared.hpp"
// The lines of a start-up, in order: [id, text, code, needs a link]. ["DEVICE"] for the tablet and wrist terminal, ["POST"] for a command post.
// The code gets [reason, post] and returns a state, or [state, short note]. Lines that need a link show CONNECTING first.
// States: OK, ONLINE, FAILED, DEGRADED, UNAVAILABLE, RESTRICTED, OFFLINE, CONNECTING.
// Every line says something true about this mission. Others add or replace lines with LODESTAR_fnc_addBootCheck.
params [["_kind", "DEVICE"]];
if (isNil "LODESTAR_bootLines") then {
    LODESTAR_bootLines = [
        ["system", "Initializing operating system", {"OK"}],
        ["hardware", "Verifying hardware integrity", {
            params ["_reason"];
            ["OK", ["", "after power loss"] select (_reason == "EMP")]
        }],
        ["visor", "Loading VISR interface", {
            if (LODESTAR_visrOn) exitWith {["ONLINE", ["OPTRE", ""] select (["STARWARS"] call LODESTAR_fnc_modLoaded)]};
            ["OFFLINE", "OK"] select (["hud"] call LODESTAR_fnc_pref)
        }],
        ["satcom", "Establishing SATCOM uplink", {["OFFLINE", "ONLINE"] select isMultiplayer}, true],
        ["network", "Synchronizing tactical network", {
            private _count = {side group _x == side group player} count (call LODESTAR_fnc_players);
            ["ONLINE", format [["%1 users", "%1 user"] select (_count == 1), _count]]
        }, true],
        ["fleetcom", "Connecting to FLEETCOM", {
            private _count = {_x select 1 != "" && {_x select 2 in [sideUnknown, side group player]}} count (missionNamespace getVariable ["LODESTAR_posts", []]);
            if (_count == 0) exitWith {["UNAVAILABLE", "no post"]};
            ["ONLINE", format [["%1 posts", "%1 post"] select (_count == 1), _count]]
        }, true],
        ["isr", "Initializing ISR subsystem", {
            private _count = count (call LODESTAR_fnc_sources);
            if (_count == 0) exitWith {["UNAVAILABLE", "no cameras"]};
            ["ONLINE", format [["%1 feeds", "%1 feed"] select (_count == 1), _count]]
        }],
        ["telemetry", "Loading battlefield telemetry", {
            private _count = count LODESTAR_tracks;
            ["OK", format [["%1 tracks", "%1 track"] select (_count == 1), _count]]
        }],
        ["radio", "Establishing communication link", {
            if (isNil "TFAR_fnc_radiosList" && {isNil "acre_api_fnc_getCurrentRadioList"}) exitWith {["UNAVAILABLE", "no radio net"]};
            if (call LODESTAR_fnc_radios isEqualTo []) exitWith {["OFFLINE", "no radio"]};
            "ONLINE"
        }, true],
        ["security", "Verifying security credentials", {"OK"}]
    ];
};
if (isNil "LODESTAR_bootPostLines") then {
    private _same = {+(LODESTAR_bootLines select (LODESTAR_bootLines findIf {_x select 0 == _this}))};
    LODESTAR_bootPostLines = [
        ["system", "Starting command system", {"OK"}],
        ["displays", "Detecting displays", {
            params ["", "_post"];
            private _all = (_post select POST_SCREENS) select {_x select SCR_SURFACE != TABLE_SURFACE};
            private _good = {alive (_x select SCR_OBJECT)} count _all;
            if (_all isEqualTo []) exitWith {["UNAVAILABLE", "no screens"]};
            if (_good < count _all) exitWith {["DEGRADED", format ["%1 of %2", _good, count _all]]};
            ["OK", format [["%1 screens", "%1 screen"] select (_good == 1), _good]]
        }],
        ["table", "Warming up 3D table", {
            params ["", "_post"];
            if ((_post select POST_SCREENS) findIf {_x select SCR_SURFACE == TABLE_SURFACE} < 0) exitWith {["UNAVAILABLE", "no table"]};
            "ONLINE"
        }],
        "satcom" call _same,
        "network" call _same,
        ["fleetcom", "Connecting to FLEETCOM", {
            params ["", "_post"];
            private _count = {_x select POST_NAME != "" && {_x select POST_ID != _post select POST_ID} && {_x select POST_SIDE in [sideUnknown, side group player]}} count LODESTAR_posts;
            if (_count == 0) exitWith {["UNAVAILABLE", "no other post"]};
            ["ONLINE", format [["%1 other posts", "%1 other post"] select (_count == 1), _count]]
        }, true],
        "isr" call _same,
        "telemetry" call _same,
        ["reports", "Loading orders and reports", {
            private _count = {(_x select REC_KIND) in ["ORDER", "CONTACT"]} count values LODESTAR_records;
            ["OK", format ["%1 on file", _count]]
        }],
        "radio" call _same,
        "security" call _same
    ];
};
[LODESTAR_bootLines, LODESTAR_bootPostLines] select (_kind == "POST")
