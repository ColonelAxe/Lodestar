// What the identity panel shows: [[label, value], ...]. The service number always stays the same for one player.
private _name = name player;
private _digits = {
    // Mixes the letters into five digits. The player's Steam number can't be read from it.
    params ["_text", "_seed"];
    {_seed = (_seed * 31 + _x) % 99991} forEach toArray _text;
    private _number = str _seed;
    ("00000" select [0, 5 - count _number]) + _number
};
private _key = getPlayerUID player + _name;
private _letters = toArray toUpperANSI _name select {_x == 32 || {_x >= 65 && {_x <= 90}}};
private _words = toString _letters splitString " ";
private _initials = switch (count _words) do {
    case 0: {"XX"};
    case 1: {_words select 0 select [0, 2]};
    default {(_words select 0 select [0, 1]) + (_words select -1 select [0, 1])};
};
private _role = (roleDescription player splitString "@") param [0, ""];
if (_role == "") then {_role = getText (configOf player >> "displayName")};
[
    ["NAME", _name],
    ["SERVICE ID", format ["%1-%2-%3", [_key, 7] call _digits, [_key, 4111] call _digits, _initials]],
    ["UNIT", ([groupId group player, getText (configFile >> "CfgFactionClasses" >> faction player >> "displayName")] - [""]) joinString ", "],
    ["ROLE", _role],
    ["RANK", [rank player, "displayName"] call BIS_fnc_rankParams],
    ["CLEARANCE", call LODESTAR_fnc_bootClearance],
    ["STATUS", "ACTIVE"]
] apply {[_x select 0, toUpperANSI (_x select 1)]}
