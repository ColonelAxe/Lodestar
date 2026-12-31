// The server's answer to the player who put a device down or picked one up: [problem, item, "PUT" or "TAKE"]
params ["_problem", ["_item", ""], ["_what", ""]];
if (!hasInterface || {isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != 2}}) exitWith {};
if (_problem != "") exitWith {hint _problem};
if (_what == "PUT") exitWith {player removeItem _item};
if (player canAdd _item) exitWith {player addItem _item};
// The room is gone in the meantime: leave it at your feet.
private _holder = createVehicle ["GroundWeaponHolder", getPosATL player, [], 0, "CAN_COLLIDE"];
_holder addItemCargoGlobal [_item, 1];
