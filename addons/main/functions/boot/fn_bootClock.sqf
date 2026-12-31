// Starts a clock: [what, seconds without power, play the sequence, reason] call LODESTAR_fnc_bootClock
// What: "DEVICE" for the tablet or wrist terminal, or a name from LODESTAR_fnc_postKey.
params ["_key", ["_off", 0], ["_play", true], ["_reason", "START"]];
_off = 0 max _off min 600;
LODESTAR_bootClocks set [_key, [diag_tickTime + _off, _off, _play, _reason, createHashMap]];
