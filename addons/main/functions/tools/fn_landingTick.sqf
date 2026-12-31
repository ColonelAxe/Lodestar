// Twice a second: looks at the landing zone again, because vehicles move, and ends it once you have landed there.
if (LODESTAR_zone isEqualTo []) exitWith {};
LODESTAR_zone params ["_place", "_round", "", "", "", "_next"];
private _vehicle = vehicle player;
if (diag_tickTime < _next || {!(_vehicle isKindOf "Air")}) exitWith {};
LODESTAR_zone set [5, diag_tickTime + 3];
private _far = _vehicle distance2D _place;
if (_far < _round * 2 && {isTouchingGround _vehicle} && {vectorMagnitude velocity _vehicle < 1}) exitWith {[] call LODESTAR_fnc_setLanding};
if (_far < 2000) then {LODESTAR_zone set [2, [_place, _round] call LODESTAR_fnc_landingCheck]};
