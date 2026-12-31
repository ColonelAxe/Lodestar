// Every frame: maps that follow you stay centred on you.
private _maps = [];
private _cockpit = uiNamespace getVariable ["LODESTAR_cockpit", displayNull];
if (!isNull _cockpit) then {_maps append ((_cockpit getVariable "LODESTAR_parts") get "maps")};
private _hud = uiNamespace getVariable ["LODESTAR_hud", displayNull];
if (!isNull _hud) then {
    private _round = (_hud getVariable "LODESTAR_parts") get "trackerMaps";
    if (ctrlShown (_round select 0)) then {_maps append _round};
};
private _device = uiNamespace getVariable ["LODESTAR_device", displayNull];
if (!isNull _device && {_device getVariable ["LODESTAR_page", ""] in ["FLIGHT", "PAD"]} && {(_device getVariable "LODESTAR_data") getOrDefault ["follow", false]}) then {
    _maps pushBack ((_device getVariable "LODESTAR_data") get "map");
};
if (_maps isEqualTo []) exitWith {};
(getPosVisual vehicle player) params ["_east", "_north"];
{
    // A new map first gets its zoom; see setMapView.
    private _from = _x getVariable ["LODESTAR_from", -1];
    if (_from < 0) then {
        _from = diag_tickTime + 0.3;
        _x setVariable ["LODESTAR_from", _from];
    };
    if (!isNull _x && {diag_tickTime > _from}) then {
        _x ctrlMapAnimAdd [0, ctrlMapScale _x, [_east, _north + (_x getVariable ["LODESTAR_shift", 0])]];
        ctrlMapAnimCommit _x;
    };
} forEach _maps;
