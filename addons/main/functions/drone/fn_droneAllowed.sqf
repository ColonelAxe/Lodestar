// May this unit control this drone? Returns "" or the reason in plain words. [unit, drone]
params ["_unit", "_drone"];
if (isNull _drone || {!alive _drone} || {!unitIsUAV _drone}) exitWith {"This drone is lost."};
if (!alive _unit || {lifeState _unit == "INCAPACITATED"} || {_unit getVariable ["ACE_isUnconscious", false]}) exitWith {"You can't do that now."};
if (side _drone != side group _unit) exitWith {"This drone belongs to another side."};
private _who = missionNamespace getVariable ["LODESTAR_droneControl", 2];
if (_who == 0) exitWith {"The server doesn't allow controlling drones."};
if (_who == 1 && {!([_unit] call LODESTAR_fnc_isLeader)}) exitWith {"Only group leaders can control drones here."};
""
