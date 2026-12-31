// Zooms the cockpit screen and the Flight page: [-1 closer, 1 farther]
params ["_way"];
private _steps = [500, 1000, 2000, 4000, 8000, 16000];
private _index = _steps find (["cockpitMetres"] call LODESTAR_fnc_pref);
["cockpitMetres", _steps select (0 max (_index + _way) min (count _steps - 1))] call LODESTAR_fnc_setPref;
private _device = uiNamespace getVariable ["LODESTAR_device", displayNull];
if (!isNull _device && {_device getVariable ["LODESTAR_page", ""] == "FLIGHT"}) then {
    private _map = (_device getVariable "LODESTAR_data") get "map";
    [_map, ([_map] call LODESTAR_fnc_getMapView) select 0, ["cockpitMetres"] call LODESTAR_fnc_pref] call LODESTAR_fnc_setMapView;
};
