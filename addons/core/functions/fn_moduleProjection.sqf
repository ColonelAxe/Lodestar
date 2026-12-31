// Projection is a shared room display workflow, using the existing server-validated TOC controls.
params [["_logic",objNull],["_objects",[]],["_activated",true],["_type","PROJECTOR"]];
if (!isServer || {isRemoteExecuted} || {is3DEN} || {!_activated} || {isNull _logic}) exitWith {};
// Read the synced props directly as well; the module framework may hand over units only.
_objects=(_objects+synchronizedObjects _logic) select {!isNull _x && {!(_x isKindOf "Logic")} && {!(_x isKindOf "Man")}};
_objects=_objects arrayIntersect _objects;
private _displays=missionNamespace getVariable ["ATLAS_tocDisplays",[]];
private _masters=missionNamespace getVariable ["ATLAS_tocMasters",[]];
// Equipment already owned by another room is never taken over.
private _free={
    params ["_object"];
    isNull (_object getVariable ["ATLAS_tocMaster",objNull]) && {!(_object in _masters) || {_object getVariable ["ATLAS_autoMaster",false]}}
};
private _candidates=["MASTER",_objects] call SICS_fnc_tocEquipment;
private _class=["ATLAS_Projector","ATLAS_TOCWorkstation"] select (_type=="WORKSTATION");
private _master=(_candidates select {_x isKindOf _class}) param [0,_candidates param [0,objNull]];
// Any other synced prop without a screen, such as a desk or radio, can also be the control point.
if (isNull _master) then {_master=(_objects select {!(_x isKindOf "AllVehicles") && {getObjectTextures _x isEqualTo []}}) param [0,objNull]};
if (isNull _master) then {
    _master=((["MASTER",nearestObjects [_logic,[],10]] call SICS_fnc_tocEquipment) select {!(_x in _displays) && {[_x] call _free}}) param [0,objNull];
};
if (isNull _master) exitWith {["No laptop, computer or workstation is synced to the room module or within 10 m of it."] call SICS_fnc_tocReport};
if !([_master] call _free) exitWith {[format ["%1 already belongs to another room.",getText (configOf _master >> "displayName")]] call SICS_fnc_tocReport};
private _screens=_objects select {_x!=_master && {getObjectTextures _x isNotEqualTo []}};
if (_screens isEqualTo []) then {
    private _busy=_displays+(missionNamespace getVariable ["ATLAS_briefScreens",[]]);
    _screens=(["SCREEN",nearestObjects [_master,[],10]] call SICS_fnc_tocEquipment) select {_x!=_master && {[_x] call _free} && {!(_x in _busy) || {_x getVariable ["ATLAS_autoScreen",false]}}};
};
if (count _screens>4) then {
    [format ["%1 screens found; a room uses the first four. Use another room module for the rest.",count _screens]] call SICS_fnc_tocReport;
    _screens=_screens select [0,4];
};
// A laptop placed as an inventory item can be picked up, which would remove the room. Use the matching prop instead.
if (_master isKindOf "WeaponHolder" || {_master isKindOf "WeaponHolderSimulated"} || {(toLowerANSI typeOf _master) find "item_"==0}) then {
    private _position=getPosWorld _master;private _direction=[vectorDir _master,vectorUp _master];
    private _prop=createVehicle ["Land_Laptop_unfolded_F",ASLToATL _position,[],0,"CAN_COLLIDE"];
    if (!isNull _prop) then {
        _prop enableSimulationGlobal false;
        _prop setVectorDirAndUp _direction;_prop setPosWorld _position;
        deleteVehicle _master;_master=_prop;
    };
};
ATLAS_projectionSequence=(missionNamespace getVariable ["ATLAS_projectionSequence",0])+1;
private _prefix="ATLAS_Projection_"+str ATLAS_projectionSequence;
private _names=[_prefix+"_Master"];missionNamespace setVariable [_names select 0,_master];
_logic setVariable ["masterDevice",_names select 0];
{
    private _name=_prefix+"_Screen"+str (_forEachIndex+1);_names pushBack _name;
    missionNamespace setVariable [_name,_x];_logic setVariable ["screen"+str (_forEachIndex+1),_name];
    _logic setVariable ["view"+str (_forEachIndex+1),1];
} forEach _screens;
[_logic,[],true] call SICS_fnc_moduleTOCSetup;
private _slots=+(_master getVariable ["ATLAS_tocSlots",[]]);
{_x set [1,format ["Surface %1 / %2",_x select 0,getText (configOf (_x select 2) >> "displayName")]]} forEach _slots;
_master setVariable ["ATLAS_tocSlots",_slots,true];
{missionNamespace setVariable [_x,nil]} forEach _names;
[format ["Room ready for %1 at %2 with %3 screen(s). Stand within 5 m, look at it and use the scroll menu.",_master getVariable ["SICS_side",west],getText (configOf _master >> "displayName"),count _slots]] call SICS_fnc_tocReport;
