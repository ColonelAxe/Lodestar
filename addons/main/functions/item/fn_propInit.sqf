// A tablet or wrist terminal standing in the world: everyone gets the actions, late joiners too.
params ["_prop"];
private _sensor = _prop isKindOf "LODESTAR_PropSensor";
// A sensor from the editor or Zeus. One that a player puts down is known before this runs.
if (_sensor && {isServer}) then {
    [{
        params ["_prop"];
        if (isNull _prop) exitWith {};
        private _choice = _prop getVariable ["LODESTAR_sensorSide", 0];
        private _side = if (_choice > 0) then {[_choice] call LODESTAR_fnc_sideOf} else {
            private _players = call LODESTAR_fnc_players;
            if (_players isEqualTo []) then {west} else {side group (_players select 0)}
        };
        [_prop, _side] call LODESTAR_fnc_addSensor;
    }, [_prop], 3] call CBA_fnc_waitAndExecute;
};
if (!hasInterface) exitWith {};
private _name = getText (configOf _prop >> "displayName");
if (!_sensor) then {_prop addAction [format ["<t color='#dfe3e1'>Use %1</t>", _name], {
    LODESTAR_prop = _this select 0;
    LODESTAR_propUsed = true;
    [] call LODESTAR_fnc_openDevice;
}, [], 6, true, true, "", "isNull objectParent _this", 3]};
_prop addAction [format ["Pick up %1", _name], {[_this select 0] call LODESTAR_fnc_pickUp}, [], 1.5, false, true, "", "isNull objectParent _this", 3];
