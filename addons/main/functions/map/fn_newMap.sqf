// A map control in the look this player chose: [display, layer, rect, true for the look of the game's own map, true for a strip of a round map]
params ["_display", "_layer", "_rect", ["_light", ["armaMap"] call LODESTAR_fnc_pref], ["_round", false]];
private _map = [_display, _layer, [["LODESTAR_Map", "LODESTAR_MapArma"] select _light, "LODESTAR_MapRound"] select _round, _rect] call LODESTAR_fnc_create;
_map setVariable ["LODESTAR_light", _light];
_map
