// Takes the controls of a drone: [drone, "DRIVER" or "GUNNER"]. Your own body stays where it is.
params ["_drone", ["_role", "DRIVER"]];
private _problem = [player, _drone] call LODESTAR_fnc_droneAllowed;
if (_problem != "") exitWith {hint _problem; false};
private _unit = [_drone, _role] call LODESTAR_fnc_droneSeat;
if (isNull _unit) exitWith {hint (["This drone has no gunner's seat.", "This drone has no pilot on board."] select (_role == "DRIVER")); false};
private _user = [_drone, _role] call LODESTAR_fnc_droneUser;
if (!isNull _user && {_user != player}) exitWith {
    hint format ["%1 %2 it now.", [_user] call LODESTAR_fnc_callsign, ["aims", "flies"] select (_role == "DRIVER")];
    false
};
private _view = cameraView;
if (LODESTAR_drone isNotEqualTo []) then {
    // From one seat to the other: first let go of the old one.
    _view = LODESTAR_drone select 4;
    [false, true] call LODESTAR_fnc_droneLeave;
};
private _device = uiNamespace getVariable ["LODESTAR_device", displayNull];
if (!isNull _device) then {_device closeDisplay 2};

LODESTAR_drone = [_drone, _role, _unit, damage player, _view];
_drone setVariable ["LODESTAR_" + _role, player, true];
// The view has to change before the controls do.
_unit switchCamera (["GUNNER", "INTERNAL"] select (_role == "DRIVER"));
player remoteControl _unit;

// The keys do the same. These are for who doesn't know them.
LODESTAR_droneActions = [
    _drone addAction [["<t color='#dfe3e1'>Fly it yourself</t>", "<t color='#dfe3e1'>Go to its guns or camera</t>"] select (_role == "DRIVER"), {
        LODESTAR_drone params [["_drone", objNull], ["_role", ""]];
        if (!isNull _drone) then {[_drone, ["DRIVER", "GUNNER"] select (_role == "DRIVER")] call LODESTAR_fnc_droneTake};
    }, [], 1.5, false, true],
    _drone addAction ["<t color='#d9a03e'>Let go of the drone</t>", {[true] call LODESTAR_fnc_droneLeave}, [], 1.4, false, true]
];
("LODESTAR_drone" call BIS_fnc_rscLayer) cutRsc ["LODESTAR_Drone", "PLAIN", 0, false];
call LODESTAR_fnc_droneTick;
playSound "LODESTAR_accept";
true
