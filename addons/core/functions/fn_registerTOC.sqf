/* Execute on every machine through an Eden object's init:
   [this,west,"TOC ATLAS"] call SICS_fnc_registerTOC;
   Desks/laptops/screens work; no custom terrain object required. */
params ["_object",["_side",west],["_name","TOC"]];
if (isServer) then {
    _object setVariable ["SICS_toc",true,true];
    _object setVariable ["SICS_side",_side,true];
    _object setVariable ["SICS_name",_name,true];
};
if (!hasInterface || {_object getVariable ["SICS_actionAdded",false]}) exitWith {};
_object setVariable ["SICS_actionAdded",true];
if (!isNil "ace_interact_menu_fnc_createAction") then {
    private _action=["ATLAS_OpenTerminal",format ["Open SynapseOS / %1",_name],"\x\sics\addons\core\ui\atlas_logo_ca.paa",{params ["_target"];[_target] spawn {params ["_terminal"];sleep 0.1;[_terminal,"","HOME"] call SICS_fnc_open}},{
        params ["_target","_player"];
        alive _target && {_player distance _target<5} && {side group _player==_target getVariable ["SICS_side",west]} && {[_player,_target,[]] call ace_common_fnc_canInteractWith}
    },{},[],{boundingCenter _target},5] call ace_interact_menu_fnc_createAction;
    [_object,0,[],_action] call ace_interact_menu_fnc_addActionToObject;
};
_object addAction [format ["Open SynapseOS / %1",_name],{params ["_target"]; [_target,"","HOME"] call SICS_fnc_open},nil,1.5,true,true,"","alive _this && {alive _target} && {_this distance _target < 5} && {side group _this == _target getVariable ['SICS_side',west]}",5];

