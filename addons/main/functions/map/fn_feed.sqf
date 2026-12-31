#include "..\..\shared.hpp"
// Live picture of a source: [kind, object, label, vision, pose] call LODESTAR_fnc_feed
// Returns [texture, problem]. Ask again at least once a second, or the camera is removed.
params ["_kind", "_object", "", ["_vision", 0], ["_pose", []]];
private _still = _kind == "PHOTO";
if (_still && {_pose isEqualTo []}) exitWith {["", "This photo is gone"]};
if (!_still && {isNull _object || {_kind != "FIXED" && {!alive _object}}}) exitWith {["", "Signal lost"]};
if (!isPiPEnabled) exitWith {["", "Turn on Picture in Picture in your video options"]};

private _index = LODESTAR_feeds findIf {_x select 1 == _kind && {_x select 4 == _vision} && {if (_still) then {_x select 6 isEqualTo _pose} else {_x select 0 == _object}}};
if (_index < 0) then {
    if (count LODESTAR_feeds >= MAX_FEEDS) exitWith {};
    LODESTAR_feedCount = LODESTAR_feedCount + 1;
    private _name = format ["lodestar_feed_%1", LODESTAR_feedCount];
    private _camera = "camera" camCreate ASLToAGL (if (_still) then {_pose select 0} else {getPosASL _object});
    _camera cameraEffect ["Internal", "Back", _name];
    _camera camSetFov (if (_still) then {_pose select 2} else {[0.4, 0.75, 0.75] select (["DRONE", "HELMET", "FIXED"] find _kind)});
    _camera camCommit 0;
    if (_still) then {
        // A photo stands still.
        _pose params ["_from", "_direction"];
        private _right = _direction vectorCrossProduct [0, 0, 1];
        if (vectorMagnitude _right < 0.01) then {_right = [1, 0, 0]};
        _camera setPosASL _from;
        _camera setVectorDirAndUp [_direction, vectorNormalized (_right vectorCrossProduct _direction)];
    };
    _name setPiPEffect [_vision];
    _index = LODESTAR_feeds pushBack [_object, _kind, _camera, _name, _vision, 0, _pose];
};
if (_index < 0) exitWith {["", format ["%1 live pictures at once is the limit", MAX_FEEDS]]};
private _feed = LODESTAR_feeds select _index;
_feed set [5, diag_tickTime + 1.5];
[format ["#(argb,512,512,1)r2t(%1,1.77)", _feed select 3], ""]
