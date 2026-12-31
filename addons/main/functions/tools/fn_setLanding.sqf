// Chooses your landing zone, or ends it with []: [place]. Only you see it.
params [["_place", []]];
if (_place isEqualTo []) exitWith {LODESTAR_zone = []};
_place = [_place select 0, _place select 1, 0];
// Room for your aircraft, and a bit more.
private _vehicle = vehicle player;
private _round = if (_vehicle isKindOf "Air") then {7 max ((sizeOf typeOf _vehicle) / 2 + 3) min 28} else {12};
private _check = [_place, _round] call LODESTAR_fnc_landingCheck;
// Not good enough: is there clear ground close by?
private _better = [];
if (_check select 0 > 0) then {
    {
        private _metres = _x;
        for "_turn" from 0 to 315 step 45 do {
            private _try = _place getPos [_metres, _turn];
            if (([_try, _round] call LODESTAR_fnc_landingCheck) select 0 == 0) exitWith {_better = [_metres, _turn, _try]};
        };
        if (_better isNotEqualTo []) exitWith {};
    } forEach [25, 50, 80];
};
private _ring = [];
for "_turn" from 0 to 345 step 15 do {
    private _point = _place getPos [_round, _turn];
    _ring pushBack [_point select 0, _point select 1, 0.4];
};
LODESTAR_zone = [_place, _round, _check, _better, _ring, diag_tickTime + 3];
