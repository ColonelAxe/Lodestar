// Twice a second, for each player: things close by that can be hacked get their action.
{
    _x params ["_id", "_object", "_text", "_seconds", "_side", "_device", "_done"];
    if (!_done && {!isNull _object} && {player distance _object < 20} && {_object getVariable ["LODESTAR_hackAction", -1] != _id} && {_side == 0 || {side group player == [_side] call LODESTAR_fnc_sideOf}}) then {
        _object setVariable ["LODESTAR_hackAction", _id];
        private _icon = "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_hack_ca.paa";
        private _when = format ["_this distance _target < 4 && {isNull objectParent _this} && {!(LODESTAR_hacks select %1 select 6)}", _id];
        if (_device) then {_when = _when + " && {[_this] call LODESTAR_fnc_deviceKind != ''}"};
        [
            _object, format ["<t color='#dfe3e1'>%1</t>", _text], _icon, _icon, _when, "_caller distance _target < 4",
            {playSound "LODESTAR_click"},
            // Ticks while it goes on.
            {params ["", "", "", "", "_step"]; if (_step % 6 == 0) then {playSound "LODESTAR_click"}},
            {
                params ["", "_caller", "", "_arguments"];
                playSound "LODESTAR_accept";
                [_caller, _arguments select 0] remoteExecCall ["LODESTAR_fnc_kitRequest", 2];
            },
            {}, [_id], _seconds, 9, true, false
        ] call BIS_fnc_holdActionAdd;
    };
} forEach (missionNamespace getVariable ["LODESTAR_hacks", []]);
