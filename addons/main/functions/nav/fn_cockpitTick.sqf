// Opens, fills or closes the cockpit screen: [show]
params ["_show"];
private _display = uiNamespace getVariable ["LODESTAR_cockpit", displayNull];
// Built again when its size or place changes.
private _state = [call LODESTAR_fnc_layoutMode, LODESTAR_layoutVersion, LODESTAR_asideRight, LODESTAR_visrOn];
private _layer = "LODESTAR_cockpit" call BIS_fnc_rscLayer;
if (!_show || {!isNull _display && {_display getVariable ["LODESTAR_state", _state] isNotEqualTo _state}}) then {
    if (!isNull _display) then {_layer cutText ["", "PLAIN"]};
    _display = displayNull;
};
if (!_show) exitWith {};
if (isNull _display) then {
    _layer cutRsc ["LODESTAR_Cockpit", "PLAIN", 0, false];
    _display = uiNamespace getVariable ["LODESTAR_cockpit", displayNull];
};
if (isNull _display) exitWith {};
_display setVariable ["LODESTAR_state", _state];
private _parts = _display getVariable "LODESTAR_parts";
private _metres = ["cockpitMetres"] call LODESTAR_fnc_pref;
if (_display getVariable ["LODESTAR_metres", _metres] != _metres) then {[_parts get "maps", _metres] call LODESTAR_fnc_roundView};
_display setVariable ["LODESTAR_metres", _metres];
(call LODESTAR_fnc_flightData) params ["_speed", "_height", "", "", "_heading"];
(_parts get "name") ctrlSetText format ["%1, map %2 km", call LODESTAR_fnc_routeName, _metres / 1000];
(_parts get "next") ctrlSetText call LODESTAR_fnc_navText;
private _lines = [format ["Grid %1", mapGridPosition player], ([_heading] call LODESTAR_fnc_degrees) + "°", format ["%1 km/h", _speed]];
if (vehicle player isKindOf "Air") then {_lines pushBack format ["%1 m", _height]};
(_parts get "state") ctrlSetText (_lines joinString "  ");
