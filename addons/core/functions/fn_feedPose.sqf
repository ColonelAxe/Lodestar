// Shared lens pose for every ISR view: returns [positionAGL, direction].
params ["_source","_kind"];
if (_kind=="HELMET") exitWith {[ASLToAGL eyePos _source,eyeDirection _source]};
if (_kind=="IP") exitWith {
    [_source modelToWorldVisual ((_source getVariable ["ATLAS_ipCamera",[sideUnknown,"",0.72,[0,0,0.12]]]) select 3),vectorDirVisual _source]
};
// UAVs: follow the sensor turret through the camera points named in the vehicle's own config.
private _config=configOf _source;
private _from=getText (_config >> "uavCameraGunnerPos");private _to=getText (_config >> "uavCameraGunnerDir");
if (_from=="" || {_to==""}) then {_from=getText (_config >> "uavCameraDriverPos");_to=getText (_config >> "uavCameraDriverDir")};
private _lens=if (_from=="") then {[0,0,0]} else {_source selectionPosition _from};
private _aim=if (_to=="") then {[0,0,0]} else {_source selectionPosition _to};
if (_lens isEqualTo [0,0,0] || {_aim isEqualTo [0,0,0]} || {_lens distance _aim<0.001}) exitWith {
    // No usable sensor points: keep the external chase view.
    [_source modelToWorldVisual [0,-6,2.5],vectorDirVisual _source]
};
[_source modelToWorldVisual _lens,_source vectorModelToWorldVisual (_lens vectorFromTo _aim)]
