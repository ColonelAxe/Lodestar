// Every frame: move the live cameras, and remove those nobody watches any more.
if (LODESTAR_feeds isEqualTo []) exitWith {};
{
    _x params ["_object", "_kind", "_camera", "_name", "", "_until"];
    private _still = _kind == "PHOTO";
    if (!_still && {isNull _object} || {diag_tickTime > _until}) then {
        _camera cameraEffect ["Terminate", "Back", _name];
        camDestroy _camera;
        LODESTAR_feeds set [_forEachIndex, []];
    } else {
        if (_still) then {continue};
        ([_object, _kind] call LODESTAR_fnc_feedPose) params ["_position", "_direction", "_up"];
        _camera setPosASL _position;
        _camera setVectorDirAndUp [_direction, _up];
    };
} forEach LODESTAR_feeds;
LODESTAR_feeds = LODESTAR_feeds - [[]];
// Split screens with live pictures, about twelve times a second.
if (diag_tickTime > LODESTAR_nextLive) then {
    LODESTAR_nextLive = diag_tickTime + 0.08;
    {
        private _display = findDisplay _x;
        if (!isNull _display) then {displayUpdate _display};
    } forEach LODESTAR_liveScreens;
};
