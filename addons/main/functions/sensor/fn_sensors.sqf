#include "..\..\shared.hpp"
// The motion sensors of your side: [[object, name, metres away, felt something in the last minute, what, record], ...]
private _side = side group player;
private _alerts = ["ALERT"] call LODESTAR_fnc_records;
((missionNamespace getVariable ["LODESTAR_sensors", []]) select {!isNull (_x select 0) && {_x select 1 == _side}}) apply {
    _x params ["_object", "", "_name"];
    private _index = _alerts findIf {_x select REC_DATA select 0 == _name};
    [_object, _name, round (player distance2D _object), _index >= 0, if (_index >= 0) then {_alerts select _index select REC_DATA select 2} else {""}, if (_index >= 0) then {_alerts select _index} else {[]}]
}
