// Whether this has to start up first: "DEVICE", or the panel of a command post.
// Starts the clock the first time in a mission, and for the device after a respawn if that is chosen.
params [["_key", "DEVICE"]];
private _device = _key == "DEVICE";
if (!(_key in LODESTAR_bootClocks) || {_device && {LODESTAR_bootRespawn} && {LODESTAR_bootUnit isNotEqualTo player}}) then {
    [_key] call ([LODESTAR_fnc_bootDone, LODESTAR_fnc_bootClock] select (LODESTAR_bootOn && {_device || LODESTAR_bootPosts}));
};
if (_device) then {LODESTAR_bootUnit = player};
([_key] call LODESTAR_fnc_bootTime) params ["_time", "_end"];
_time < _end
