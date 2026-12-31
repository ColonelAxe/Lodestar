// Lets controls appear slowly; the game does the fading itself. [controls, seconds, distance to rise (optional)]
// With a rise, what stands lower on the screen comes a little later.
params ["_controls", "_seconds", ["_rise", 0]];
if (_seconds <= 0) exitWith {};
{
    // Maps can't fade, and what is inside a list belongs to that list. What a page keeps faded or hidden stays so.
    if (!(ctrlType _x in [15, 100, 101]) && {ctrlFade _x == 0}) then {
        private _place = ctrlPosition _x;
        private _time = _seconds;
        _x ctrlSetFade 1;
        if (_rise != 0) then {
            _x ctrlSetPosition [_place select 0, (_place select 1) + _rise];
            _time = _seconds * (0.4 + 0.6 * (0 max (((_place select 1) - safeZoneY) / safeZoneH) min 1));
        };
        _x ctrlCommit 0;
        _x ctrlSetFade 0;
        if (_rise != 0) then {_x ctrlSetPosition (_place select [0, 2])};
        _x ctrlCommit _time;
    };
} forEach _controls;
