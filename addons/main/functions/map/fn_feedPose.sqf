// Where a camera source looks from: [position ASL, direction, up].
params ["_object", "_kind"];

private _position = getPosASLVisual _object;
private _direction = vectorDirVisual _object;
switch (_kind) do {
    case "HELMET": {
        _direction = eyeDirection _object;
        _position = eyePos _object vectorAdd (_direction vectorMultiply 0.25);
    };
    case "FIXED": {
        private _pitch = _object getVariable ["LODESTAR_pitch", 0];
        private _heading = getDir _object;
        _direction = [sin _heading * cos _pitch, cos _heading * cos _pitch, sin _pitch];
    };
    case "DRONE": {
        // The drone's own config names the points its camera sits on and aims through.
        private _config = configOf _object;
        private _lens = getText (_config >> "uavCameraGunnerPos");
        private _aim = getText (_config >> "uavCameraGunnerDir");
        if (_lens == "" || {_aim == ""}) then {
            _lens = getText (_config >> "uavCameraDriverPos");
            _aim = getText (_config >> "uavCameraDriverDir");
        };
        private _from = _object selectionPosition _lens;
        private _to = _object selectionPosition _aim;
        if (_lens != "" && {_from vectorDistance _to > 0.001}) then {
            _position = _object modelToWorldVisualWorld _from;
            _direction = _position vectorFromTo (_object modelToWorldVisualWorld _to);
        } else {
            _position = _object modelToWorldVisualWorld [0, 0, -1];
        };
    };
};
// Keep the horizon level, also when looking straight down.
private _right = _direction vectorCrossProduct [0, 0, 1];
if (vectorMagnitude _right < 0.01) then {_right = (vectorDirVisual _object) vectorCrossProduct [0, 0, 1]};
[_position, _direction, vectorNormalized (_right vectorCrossProduct _direction)]
