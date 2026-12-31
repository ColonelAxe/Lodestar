// The key: a landing zone where you look, or none any more.
if (LODESTAR_zone isNotEqualTo []) exitWith {
    [] call LODESTAR_fnc_setLanding;
    call LODESTAR_fnc_hudTick;
};
private _place = (call LODESTAR_fnc_markLook) select 0;
if (_place isEqualTo []) exitWith {hint "Look at the ground where you want to land."};
[_place] call LODESTAR_fnc_setLanding;
playSound "LODESTAR_click";
call LODESTAR_fnc_hudTick;
