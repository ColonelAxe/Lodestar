#include "..\..\shared.hpp"
// Server only. One thing the kit can do: [what, text, number, side 0 to 3, position, synced things]
// What: 0 notice, 1 chat, 2 order, 3 marker, 4 contact, 5 timer, 6 threat, 7 power cut, 8 hologram call, 9 alarm, 10 appear,
//   11 campaign place, 12 win, 13 lose, 14 code.
if (!isServer) exitWith {};
params [["_what", 0, [0]], ["_text", "", [""]], ["_number", 30, [0]], ["_choice", 0, [0]], ["_position", [0, 0, 0], [[]]], ["_synced", [], [[]]]];
private _side = [_choice] call LODESTAR_fnc_kitSide;
private _players = (call LODESTAR_fnc_players) select {side group _x == _side};
private _place = _position select [0, 2];
switch (_what) do {
    case 0: {if (_players isNotEqualTo []) then {["Command", _text] remoteExecCall ["LODESTAR_fnc_kitNotice", _players]}};
    case 1: {if (_text != "") then {[_side, "MESSAGE", ["ALL", grpNull, _text select [0, MAX_TEXT], [], "", ""]] call LODESTAR_fnc_kitRecord}};
    case 2: {
        private _groups = _synced apply {group _x} select {!isNull _x};
        if (_groups isEqualTo []) then {_groups = _players apply {group _x}};
        private _task = ["Move", "Attack", "Defend", "Recon", "Regroup"] select {(toLowerANSI _x) in toLowerANSI _text};
        {
            private _record = [_side, "ORDER", [_x, groupId _x, _task param [0, "Move"], _place, _text, "NEW"]] call LODESTAR_fnc_kitRecord;
            [_side, _record] call LODESTAR_fnc_moveSquad;
        } forEach (_groups arrayIntersect _groups);
    };
    case 3: {[_side, "MARKER", ["objective", _place, "gold", _text select [0, 40], 0]] call LODESTAR_fnc_kitRecord};
    case 4: {[_side, "CONTACT", ["unknown", _place, _text select [0, 20], "", []]] call LODESTAR_fnc_kitRecord};
    case 5: {
        private _seconds = 5 max round _number min 7200;
        [_side, "TIMER", [[_text select [0, 24], "Timer"] select (_text == ""), _seconds, CBA_missionTime + _seconds, grpNull]] call LODESTAR_fnc_kitRecord;
    };
    case 6: {[_side, _number] call LODESTAR_fnc_setThreat};
    case 7: {
        if (_players isNotEqualTo []) then {["EMP", _number] remoteExecCall ["LODESTAR_fnc_reboot", _players]};
        {if (_x select POST_SIDE in [sideUnknown, _side] && {_x select POST_NAME != ""}) then {[_x select POST_ID, "EMP", _number] call LODESTAR_fnc_rebootPost}} forEach LODESTAR_posts;
    };
    case 8: {
        private _who = _synced select {_x isKindOf "CAManBase" && {alive _x}};
        private _post = LODESTAR_posts findIf {_x select POST_NAME != "" && {_x select POST_SIDE in [sideUnknown, _side]} && {_text == "" || {_x select POST_NAME == _text}}};
        if (_who isNotEqualTo [] && {_post >= 0}) then {[_who select 0, _post] call LODESTAR_fnc_startCall};
    };
    case 9: {
        if (_players isNotEqualTo []) then {["", "", "ALARM"] remoteExecCall ["LODESTAR_fnc_kitNotice", _players]};
    };
    case 10: {
        {
            {
                _x hideObjectGlobal false;
                _x enableSimulationGlobal true;
            } forEach ([[_x] + crew _x, units group _x select {!isPlayer _x}] select (_x isKindOf "CAManBase"));
        } forEach _synced;
    };
    case 11: {
        // "Agia Marina, enemy". Without a word behind it the place is ours.
        private _parts = (_text splitString ",") apply {_x trim [" ", 0]};
        private _state = switch (toLowerANSI (_parts param [1, "ours"])) do {
            case "enemy": {"ENEMY"};
            case "contested": {"CONTESTED"};
            default {"OURS"};
        };
        [_side, _parts param [0, ""], _place, _number, _state] call LODESTAR_fnc_warZone;
    };
    case 12: {"EveryoneWon" call BIS_fnc_endMissionServer};
    case 13: {"EveryoneLost" call BIS_fnc_endMissionServer};
    case 14: {[_position, _synced] call compile _text};
};
