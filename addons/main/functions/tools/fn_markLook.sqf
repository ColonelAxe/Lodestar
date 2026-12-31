// What you look at, also through a gun sight or a drone: [place ASL or [], thing or objNull]
private _from = AGLToASL positionCameraToWorld [0, 0, 0];
private _look = _from vectorFromTo AGLToASL positionCameraToWorld [0, 0, 1];
private _own = [player, vehicle player, cameraOn];
private _hits = lineIntersectsSurfaces [_from, _from vectorAdd (_look vectorMultiply 5000), vehicle player, cameraOn, true, 1, "FIRE", "GEOM"];
private _place = [];
private _thing = objNull;
if (_hits isNotEqualTo []) then {
    (_hits select 0) params ["_spot", "", "_on", "_parent"];
    _place = _spot;
    _thing = [_parent, _on] select (isNull _parent);
    if (!(_thing isKindOf "AllVehicles") || {_thing in _own}) then {_thing = objNull};
};
// A person far away is only a few pixels wide, so just beside them is good enough.
if (isNull _thing) then {
    private _reach = if (_place isEqualTo []) then {4000} else {((_from vectorDistance _place) + 40) min 3000};
    private _best = 1e9;
    {
        private _middle = _x modelToWorldVisualWorld [0, 0, 1];
        private _far = (_from vectorDistance _middle) max 1;
        private _along = _look vectorDotProduct (_from vectorFromTo _middle);
        private _beside = _far * sqrt (0 max (1 - _along * _along));
        if (_along > 0 && {alive _x} && {!(_x in _own)} && {_beside < 1.5 + _far * 0.008} && {_beside < _best} && {[vehicle player, "FIRE", _x] checkVisibility [_from, _middle] > 0.2}) then {
            _best = _beside;
            _thing = _x;
        };
    } forEach ((ASLToAGL _from) nearEntities [["CAManBase", "LandVehicle", "Air", "Ship"], _reach]);
};
if (!isNull _thing) then {_place = getPosASLVisual _thing};
[_place, _thing]
