params ["_prop"];
private _class = switch (true) do {
    case (_prop isKindOf "LODESTAR_PropSensor"): {"LODESTAR_Sensor"};
    case (_prop isKindOf "LODESTAR_PropHandheld"): {"LODESTAR_Handheld"};
    default {"LODESTAR_Tablet"};
};
if !(player canAdd _class) exitWith {hint "You have no room for it."};
[player, "TAKE", _class, _prop] remoteExecCall ["LODESTAR_fnc_moveItem", 2];
