// The side behind a choice of the kit: 0 the side of the players, 1 BLUFOR, 2 OPFOR, 3 Independent.
params [["_choice", 0, [0]]];
if (_choice > 0) exitWith {[_choice] call LODESTAR_fnc_sideOf};
private _players = call LODESTAR_fnc_players;
if (_players isEqualTo []) then {west} else {side group (_players select 0)}
