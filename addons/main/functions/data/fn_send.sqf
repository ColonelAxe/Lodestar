// Sends something to the server: [kind, data] call LODESTAR_fnc_send
// In singleplayer and for the host, this machine is the server, so nothing has to travel.
params ["_kind", "_data"];
if (isServer) then {
    [player, _kind, _data] call LODESTAR_fnc_submit;
} else {
    [player, _kind, _data] remoteExecCall ["LODESTAR_fnc_submit", 2];
};
