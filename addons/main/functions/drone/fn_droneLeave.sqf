// Lets go of the drone: [open the tablet again, only changing seats]
params [["_open", false], ["_swap", false]];
if (LODESTAR_drone isEqualTo []) exitWith {};
LODESTAR_drone params ["_drone", "_role", "_unit", "", "_view"];
LODESTAR_drone = [];
if (!isNull _drone) then {
    {_drone removeAction _x} forEach LODESTAR_droneActions;
    if (_drone getVariable ["LODESTAR_" + _role, objNull] == player) then {_drone setVariable ["LODESTAR_" + _role, objNull, true]};
};
LODESTAR_droneActions = [];
if (!_swap && {alive player}) then {player switchCamera (["INTERNAL", _view] select (_view == "EXTERNAL"))};
if (!isNull _unit) then {objNull remoteControl _unit};
player remoteControl objNull; // also when the drone is gone
if (_swap) exitWith {};
("LODESTAR_drone" call BIS_fnc_rscLayer) cutText ["", "PLAIN"];
if (_open && {alive player}) then {
    [{
        params ["_drone"];
        if ([player] call LODESTAR_fnc_deviceKind != "" && {isNull (uiNamespace getVariable ["LODESTAR_device", displayNull])}) then {
            ["DRONES", createHashMapFromArray [["drone", _drone]]] call LODESTAR_fnc_openDevice;
        };
    }, [_drone], 0.2] call CBA_fnc_waitAndExecute;
};
