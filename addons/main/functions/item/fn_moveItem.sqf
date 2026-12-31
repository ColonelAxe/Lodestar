#include "..\..\shared.hpp"
// Server only. Puts a device in the world or takes it away: [unit, "PUT" or "TAKE", item, prop, place ASL, look, up].
if (!isServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_what", "", [""]], ["_item", "", [""]], ["_prop", objNull, [objNull]], ["_place", [0, 0, 0], [[]], 3], ["_look", [0, 1, 0], [[]], 3], ["_up", [0, 0, 1], [[]], 3]];
if (isNull _unit || {!alive _unit}) exitWith {};
if (isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != owner _unit}) exitWith {};
private _class = ["", "LODESTAR_PropTablet", "LODESTAR_PropHandheld", "LODESTAR_PropSensor"] select (1 + (["LODESTAR_Tablet", "LODESTAR_Handheld", "LODESTAR_Sensor"] find _item));
if (_class == "") exitWith {};

if (_what == "PUT") exitWith {
    // Pressed twice quickly, the item could still be on its way out of the first press.
    if (diag_tickTime - (_unit getVariable ["LODESTAR_putAt", -9]) < 1.5) exitWith {};
    if !(_item in items _unit) exitWith {};
    if (!((_place + _look + _up) isEqualTypeAll 0) || {(_place + _look + _up) findIf {!finite _x} >= 0} || {_place distance getPosASL _unit > 5}) exitWith {};
    LODESTAR_props = (missionNamespace getVariable ["LODESTAR_props", []]) select {!isNull _x};
    if (count LODESTAR_props >= MAX_PROPS) exitWith {["There are too many devices standing around already."] remoteExecCall ["LODESTAR_fnc_itemMoved", _unit]};
    _unit setVariable ["LODESTAR_putAt", diag_tickTime];
    _prop = createVehicle [_class, ASLToAGL _place, [], 0, "CAN_COLLIDE"];
    // Its screen looks back at whoever put it down.
    private _flat = [_look select 0, _look select 1, 0];
    if (vectorMagnitude _flat < 0.01) then {_flat = [0, 1, 0]};
    private _right = vectorNormalized (_flat vectorCrossProduct _up);
    _prop setVectorDirAndUp [_up vectorCrossProduct _right, _up];
    _prop setPosASL _place;
    LODESTAR_props pushBack _prop;
    if (_item == "LODESTAR_Sensor") then {[_prop, side group _unit, group _unit] call LODESTAR_fnc_addSensor};
    {_x addCuratorEditableObjects [[_prop], false]} forEach allCurators;
    ["", _item, "PUT"] remoteExecCall ["LODESTAR_fnc_itemMoved", _unit];
};
if (_what == "TAKE") exitWith {
    // Only the first of two people gets it.
    if (isNull _prop || {typeOf _prop != _class} || {_prop getVariable ["LODESTAR_gone", false]} || {_unit distance _prop > 5}) exitWith {};
    _prop setVariable ["LODESTAR_gone", true];
    deleteVehicle _prop;
    ["", _item, "TAKE"] remoteExecCall ["LODESTAR_fnc_itemMoved", _unit];
};
