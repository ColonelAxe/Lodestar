// Twice a second: the actions in the player's menu for the 3D table. A new body after a respawn has none yet.
if (LODESTAR_actionBody != player && {alive player}) then {
    LODESTAR_actionBody = player;
    LODESTAR_actionPick = [player addAction [
        "Command this squad", {["PICK"] call LODESTAR_fnc_tableOrder}, [], 12, true, true, "",
        "LODESTAR_aim param [0, ''] == 'SQUAD' && {_target == player}"
    ], ""];
    {
        _x params ["_label", "_what", "_when", "_order"];
        player addAction [
            format ["<t color='#d9a03e'>%1</t>", _label], {[_this select 3] call LODESTAR_fnc_tableOrder}, _what, _order, _order > 10, true, "",
            format ["_target == player && {!isNull LODESTAR_squad} && {%1}", _when]
        ];
    } forEach [
        ["Attack this enemy", "Attack", "LODESTAR_aim param [0, ''] == 'CONTACT'", 11.5],
        ["Move here", "Move", "LODESTAR_aim param [0, ''] in ['PLACE', 'CONTACT']", 11],
        ["Attack here", "Attack", "LODESTAR_aim param [0, ''] == 'PLACE'", 10],
        ["Defend here", "Defend", "LODESTAR_aim param [0, ''] == 'PLACE'", 9],
        ["Stop where they are", "Stop", "true", 8],
        ["Choose another squad", "CANCEL", "true", 7]
    ];
};
LODESTAR_actionPick params ["_action", "_shown"];
private _name = LODESTAR_aim param [2, ""];
if (LODESTAR_aim param [0, ""] == "SQUAD" && {_name != _shown}) then {
    player setUserActionText [_action, format ["<t color='#d9a03e'>Command %1</t>", _name]];
    LODESTAR_actionPick set [1, _name];
};
