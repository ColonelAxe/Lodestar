// To the server: ["CALL", "ANSWER", "SPOT" or "END", post id, player or call id, place, heading]
params ["_what", "_id", ["_place", [0, 0, 0]], ["_heading", 0]];
[player, _what, _id, _place, _heading] remoteExecCall ["LODESTAR_fnc_callRequest", 2];
