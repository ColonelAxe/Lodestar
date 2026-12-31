// How much a round map shows: [its maps, metres from edge to edge, it is new]
params ["_maps", "_metres", ["_new", false]];
(getPosVisual vehicle player) params ["_east", "_north"];
{
    (_x getVariable "LODESTAR_share") params ["_part", "_up"];
    _x setVariable ["LODESTAR_shift", _up * _metres];
    [_x, [_east, _north + _up * _metres], _metres * _part, _new] call LODESTAR_fnc_setMapView;
} forEach _maps;
