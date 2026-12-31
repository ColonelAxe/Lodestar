// A Lodestar module that Zeus placed. Runs everywhere; only the machine that placed it goes on, and opens a window.
params [["_logic", objNull, [objNull]], "", ["_activated", true, [true]]];
if (isNull _logic || {!_activated} || {!local _logic} || {!hasInterface} || {isNull curatorCamera}) exitWith {};
private _page = ["ZEUS", "ZEUS_CAMERA"] select (_logic isKindOf "LODESTAR_ZeusCamera");
private _place = getPosASL _logic;
deleteVehicle _logic;
private _look = vectorDir curatorCamera;
private _heading = ((_look select 0) atan2 (_look select 1) + 360) % 360;
[{
    params ["_page", "_place", "_heading"];
    private _open = uiNamespace getVariable ["LODESTAR_device", displayNull];
    if (!isNull _open) then {_open closeDisplay 2};
    [_page, createHashMapFromArray [["place", _place], ["heading", round _heading]]] call LODESTAR_fnc_openDevice;
}, [_page, _place, _heading], 0.1] call CBA_fnc_waitAndExecute;
