// The threat level of your side: 0 normal, 1 raised, 2 high, 3 critical. [side] for another side.
params [["_side", side group player]];
((missionNamespace getVariable ["LODESTAR_threats", createHashMap]) getOrDefault [str _side, [0, ""]]) select 0
