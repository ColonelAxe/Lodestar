#include "..\..\theme.hpp"
// Twice a second: is the drone you control still yours, and what does the strip at the bottom say?
if (LODESTAR_drone isEqualTo []) exitWith {};
LODESTAR_drone params ["_drone", "_role", "_unit", "_damage"];
private _why = switch (true) do {
    case (!alive player): {"-"};
    case (!alive _drone || {!alive _unit}): {"The drone is lost."};
    case (([player, _drone] call LODESTAR_fnc_droneAllowed) != ""): {[player, _drone] call LODESTAR_fnc_droneAllowed};
    // Two players at the same moment: the second one lets go.
    case (_drone getVariable ["LODESTAR_" + _role, player] != player): {"Someone else has taken this drone."};
    default {""};
};
if (_why != "") exitWith {
    [false] call LODESTAR_fnc_droneLeave;
    if (_why != "-") then {["Drone", _why, "contact"] call LODESTAR_fnc_toast};
};
private _strip = uiNamespace getVariable ["LODESTAR_droneStrip", displayNull];
if (isNull _strip) exitWith {};
(_strip getVariable ["LODESTAR_words", []]) params [["_first", controlNull], ["_second", controlNull]];
private _tool = ["camera", "guns"] select ([_drone] call LODESTAR_fnc_droneArmed);
private _parts = [format [["Aiming the %2 of %1", "Flying %1"] select (_role == "DRIVER"), groupId group _drone, _tool]];
if (_drone isKindOf "Air") then {_parts pushBack format ["%1 m high", round ((getPosATL _drone select 2) max 0)]};
_parts append [format ["%1 km/h", round abs speed _drone], format ["fuel %1%2", round (100 * fuel _drone), "%"]];
_first ctrlSetText (_parts joinString "     ");
// Your own body is somewhere else.
if (damage player > _damage + 0.02) exitWith {
    LODESTAR_drone set [3, damage player];
    _strip setVariable ["LODESTAR_hit", diag_tickTime];
    _second ctrlSetText format ["You are being hit! %1 to let go", ["LODESTAR_open"] call LODESTAR_fnc_keyText];
    _second ctrlSetTextColor [HOSTILE,1];
    playSound "LODESTAR_contact";
};
if (diag_tickTime - (_strip getVariable ["LODESTAR_hit", -99]) < 5) exitWith {};
_second ctrlSetText format ["%1: %2     %3: let go", ["LODESTAR_droneSeat"] call LODESTAR_fnc_keyText, ["fly it", "its " + _tool] select (_role == "DRIVER"), ["LODESTAR_open"] call LODESTAR_fnc_keyText];
_second ctrlSetTextColor [ICE,1];
