// Kit, server only: something to wait for.
params [["_logic", objNull, [objNull]]];
if (!isServer || {isNull _logic}) exitWith {};
if (isNil "LODESTAR_whens") then {LODESTAR_whens = []};
// A sync line to a trigger may be known on one end only.
_logic setVariable ["LODESTAR_triggers", (allMissionObjects "EmptyDetector") select {_logic in synchronizedObjects _x || {_x in synchronizedObjects _logic}}];
LODESTAR_whens pushBackUnique _logic;
