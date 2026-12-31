// Twice a second: a device that stands in the world closes when you walk away or someone takes it.
if !(missionNamespace getVariable ["LODESTAR_propUsed", false]) exitWith {};
private _device = uiNamespace getVariable ["LODESTAR_device", displayNull];
private _far = isNull LODESTAR_prop || {player distance LODESTAR_prop > 4};
if (_far && {!isNull _device}) then {_device closeDisplay 2};
if (_far || {isNull _device}) then {LODESTAR_propUsed = false; LODESTAR_prop = objNull};
