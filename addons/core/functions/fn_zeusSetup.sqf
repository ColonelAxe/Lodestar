// Zeus equivalents of the Eden room and camera modules. The server resolves nearby equipment itself.
params [["_logic",objNull,[objNull]],["_units",[]],["_activated",true]];
if (!isServer || {is3DEN} || {!_activated} || {isNull _logic}) exitWith {};
if (!isText (configOf _logic >> "atlasZeusMode") || {_logic getVariable ["ATLAS_zeusHandled",false]}) exitWith {};
_logic setVariable ["ATLAS_zeusHandled",true];
// Wait for freshly placed equipment to finish its own registration first.
[{
    params ["_logic"];
    if (isNull _logic) exitWith {};
    private _config=configOf _logic;
    private _owner=owner _logic;
    private _index=getNumber (_config >> "atlasZeusSide") max 0 min 3;
    private _side=[east,west,resistance,civilian] select _index;
    private _text="";
    if (getText (_config >> "atlasZeusMode")=="CAMERA") then {
        private _camera=((nearestObjects [_logic,["ATLAS_IPCamera"],5]) select {alive _x}) param [0,objNull];
        if (isNull _camera) exitWith {_text="Place this within 5 m of a SynapseOS IP Camera."};
        private _name=format ["Camera / grid %1",mapGridPosition _camera];
        _text=if ([_camera,_side,_name,0.72,[0,0.21,0.21]] call SICS_fnc_registerIPCamera) then {format ["%1 now streams to %2.",_name,_side]} else {"The camera could not be registered. The mission limit is 32 cameras."};
    } else {
        private _masters=missionNamespace getVariable ["ATLAS_tocMasters",[]];
        private _master=((nearestObjects [_logic,["ATLAS_TOCWorkstation","ATLAS_Projector"],10]) select {alive _x && {!(_x in _masters) || {_x getVariable ["ATLAS_autoMaster",false]}}}) param [0,objNull];
        if (isNull _master) exitWith {_text="Place this within 10 m of an unassigned SynapseOS workstation or projector."};
        private _classes=["ATLAS_TOCMonitor","Land_TripodScreen_01_large_F","Land_TripodScreen_01_dual_v1_F","Land_TripodScreen_01_dual_v2_F","Land_PCSet_01_screen_F","Land_FlatTV_01_F","Land_BriefingRoomScreen_01_F"];
        private _busy=(missionNamespace getVariable ["ATLAS_tocDisplays",[]])+(missionNamespace getVariable ["ATLAS_briefScreens",[]]);
        private _screens=(nearestObjects [_master,_classes,15]) select {
            alive _x && {_x!=_master} && {!(_x in _masters)} && {count getObjectTextures _x>0} &&
                {!(_x isKindOf "ATLAS_TOCWorkstation")} && {!(_x isKindOf "ATLAS_Projector")} && {!(_x isKindOf "ATLAS_IPCamera")} &&
                {!(_x in _busy) || {_x getVariable ["ATLAS_autoScreen",false]}}
        };
        if (_screens isEqualTo []) exitWith {_text="No unassigned screens within 15 m of the workstation."};
        _logic setVariable ["roomSide",_index];_logic setVariable ["textureSelection",0];
        [_logic,[_master]+(_screens select [0,4]),true,["PROJECTOR","WORKSTATION"] select (_master isKindOf "ATLAS_TOCWorkstation")] call SICS_fnc_moduleProjection;
        private _count=count (_master getVariable ["ATLAS_tocSlots",[]]);
        _text=if (_count>0) then {format ["Command post ready for %1: %2 screen(s) linked.",_side,_count]} else {"The room could not be created. Check the server log."};
    };
    diag_log format ["ATLAS Zeus setup (%1): %2",getPosATL _logic,_text];
    ["CURATOR",_text] remoteExecCall ["SICS_fnc_receive",_owner];
    deleteVehicle _logic;
},[_logic],1.2] call CBA_fnc_waitAndExecute;
