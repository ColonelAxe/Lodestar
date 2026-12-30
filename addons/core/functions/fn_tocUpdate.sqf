{
    _x params ["_screen","_camera","_feed"];
    _feed params ["_source","_selection","_side","_kind"];
    private _allowed=side group player==_side && {if (_kind=="HELMET") then {side group _source==_side} else {if (_kind=="IP") then {(_source getVariable ["ATLAS_ipCamera",[sideUnknown]]) select 0==_side} else {side _source==_side}}}; if (!_allowed && {!isNull _camera}) then {_camera cameraEffect ["Terminate","Back",_x select 3];_screen setVariable ["ATLAS_tocInvalid",true]}; if (_allowed && {!isNull _camera} && {!isNull _source} && {alive _source}) then {
        ([_source,_kind] call SICS_fnc_feedPose) params ["_position","_direction"];
        _camera camSetPos _position;
        _camera camSetTarget (_position vectorAdd (_direction vectorMultiply 100));
        _camera camCommit 0;
    };
} forEach (missionNamespace getVariable ["ATLAS_tocCameras",[]]);
