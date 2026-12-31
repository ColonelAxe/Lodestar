#include "..\..\shared.hpp"
// Ten times a second, on the machine where the caller is: how they stand, turn and step, for their hologram.
private _people = [];
{
    _x params ["_id", "_who", "_target", "_state"];
    if (_state == "LIVE") then {
        _people pushBack [_id, _who];
        // Between two players both are a hologram at the other.
        if (_target isEqualType objNull) then {_people pushBack [_id, _target]};
    };
} forEach (missionNamespace getVariable ["LODESTAR_calls", []]);
{
    _x params ["_id", "_who"];
    if (isNull _who || {!local _who}) then {continue};
    private _place = getPosASL _who;
    private _direction = getDir _who;
    private _start = _who getVariable ["LODESTAR_callStart", []];
    if (_start param [0, -1] != _id) then {
        _start = [_id, _place, _direction];
        _who setVariable ["LODESTAR_callStart", _start];
    };
    _start params ["", "_base", "_first"];
    // The hologram stays within one step of its spot. Whoever walks on, walks in place there.
    private _off = _place vectorDiff _base;
    _off set [2, 0];
    if (!isNull objectParent _who) then {_off = [0, 0, 0]; _start set [1, _place]};
    private _far = vectorMagnitude _off;
    if (_far > 0.8) then {
        private _keep = _off vectorMultiply (0.8 / _far);
        _start set [1, _place vectorDiff _keep];
        _off = _keep;
    };
    private _pose = [
        animationState _who,
        round ((_direction - _first + 360) % 360),
        round (10 * ((_off select 0) * cos _first - (_off select 1) * sin _first)) / 10,
        round (10 * ((_off select 0) * sin _first + (_off select 1) * cos _first)) / 10
    ];
    // Only changes travel over the network.
    if (_pose isNotEqualTo (_who getVariable ["LODESTAR_pose", []])) then {_who setVariable ["LODESTAR_pose", _pose, true]};
} forEach _people;
