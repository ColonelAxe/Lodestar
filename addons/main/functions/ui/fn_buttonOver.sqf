// Colours a button's surface: [button, 1 at rest or 2 under the mouse]
params ["_button", "_which"];
private _look = _button getVariable ["LODESTAR_look", []];
if (_look isEqualTo []) exitWith {};
private _colour = _look select _which;
{
    if (!isNull _x) then {
        if (_forEachIndex < 3) then {_x ctrlSetBackgroundColor _colour} else {_x ctrlSetTextColor _colour};
    };
} forEach (_look select 0);
