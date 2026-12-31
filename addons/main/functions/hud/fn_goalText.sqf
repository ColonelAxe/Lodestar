// The nearest order for your group in one line, seen from where you look: "Hold the hill, 340 m, 60° to the left"
if (LODESTAR_goals isEqualTo []) exitWith {""};
private _near = [LODESTAR_goals, [], {(_x select 0) distance2D player}, "ASCEND"] call BIS_fnc_sortBy select 0;
_near params ["_place", "_words"];
private _distance = _place distance2D player;
private _look = getCameraViewDirection player;
private _turn = ((player getDir _place) - ((_look select 0) atan2 (_look select 1)) + 900) % 360 - 180;
private _side = round (abs _turn / 10) * 10;
format ["%1, %2, %3",
    if (count _words > 28) then {(_words select [0, 26]) + "..."} else {_words},
    if (_distance < 1000) then {format ["%1 m", round (_distance / 10) * 10]} else {format ["%1 km", (_distance / 1000) toFixed 1]},
    switch (true) do {
        case (_side < 10): {"ahead"};
        case (_side > 150): {"behind you"};
        default {format ["%1° to the %2", _side, ["left", "right"] select (_turn > 0)]};
    }]
