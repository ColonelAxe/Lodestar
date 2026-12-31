// Setup result for the mission maker: always logged, and shown once to the host or single-player tester.
params [["_text","",[""]]];
if (is3DEN || {isRemoteExecuted}) exitWith {};
diag_log ("ATLAS setup: "+_text);
if (!hasInterface) exitWith {};
[{time>1 && {!isNull findDisplay 46}},{systemChat ("SynapseOS: "+(_this select 0))},[_text]] call CBA_fnc_waitUntilAndExecute;
