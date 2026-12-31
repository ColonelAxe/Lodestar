#include "..\..\shared.hpp"
// Twice a second, for each player: new calls ring, ended ones disappear.
private _calls = missionNamespace getVariable ["LODESTAR_calls", []];
{
    _x params ["_id", "_who", "_number", "_state"];
    private _person = _number isEqualType objNull;
    private _post = if (_person) then {[]} else {LODESTAR_posts param [_number, []]};
    if (!_person && {_post isEqualTo []}) then {continue};
    private _there = [player, _number] call LODESTAR_fnc_callThere;
    private _called = [_number] call LODESTAR_fnc_callName;
    private _name = [_who] call LODESTAR_fnc_callsign;
    private _old = LODESTAR_callsKnown getOrDefault [_id, ["", false]];
    if (_state == "RING" && {_there}) then {
        // It rings at the command post itself, so you hear it without a device too.
        if (diag_tickTime > LODESTAR_nextRing) then {
            LODESTAR_nextRing = diag_tickTime + 3;
            if (_person) then {playSound "LODESTAR_call"};
            private _near = (_post param [POST_OBJECTS, []]) select {alive _x};
            if (_near isNotEqualTo []) then {(_near select 0) say3D ["LODESTAR_call", 40]};
        };
        if !(_old select 1) then {[format ["Hologram call from %1", _name], format ["Press %1 to answer.", ["LODESTAR_accept"] call LODESTAR_fnc_keyText], "photo"] call LODESTAR_fnc_toast};
    };
    if (_who == player && {_old select 0 != _state}) then {
        [["Calling " + _called, "Connected to " + _called] select (_state == "LIVE"), [["Somebody there has to answer.", "They have to answer first."] select _person, ["They see you as a hologram now.", "You see each other as holograms now."] select _person] select (_state == "LIVE"), ["photo", "accept"] select (_state == "LIVE")] call LODESTAR_fnc_toast;
    };
    LODESTAR_callsKnown set [_id, [_state, _there || {_old select 1}, _who == player, _name]];
} forEach _calls;
{
    private _id = _x;
    if (_calls findIf {_x select CALL_ID == _id} < 0) then {
        (LODESTAR_callsKnown deleteAt _id) params ["_state", "_there", "_mine", "_name"];
        if (_mine || {_there}) then {["Call ended", [format ["%1 is gone.", _name], ["Nobody answered.", "The hologram is off."] select (_state == "LIVE")] select _mine, "photo"] call LODESTAR_fnc_toast};
    };
} forEach keys LODESTAR_callsKnown;
// In a call with a player: where the other one stands for you. Again once you have walked on and stopped.
private _mine = call LODESTAR_fnc_callMine;
if (_mine isNotEqualTo [] && {_mine select CALL_STATE == "LIVE"} && {(_mine select CALL_POST) isEqualType objNull} && {isNull objectParent player} && {diag_tickTime > LODESTAR_nextSpot}) then {
    private _spot = if (_mine select CALL_WHO == player) then {(_mine select CALL_BACK) param [0, []]} else {_mine select CALL_PLACE};
    if (_spot isEqualTo [] || {player distance ASLToAGL _spot > 8 && {abs speed player < 4}}) then {
        LODESTAR_nextSpot = diag_tickTime + 2;
        (["SPOT", _mine select CALL_ID] + ([[]] call LODESTAR_fnc_callSpot)) call LODESTAR_fnc_callAsk;
    };
};
// The same in the action menu, for who doesn't know the key.
private _wanted = if (_mine isEqualTo []) then {[]} else {[_mine select CALL_ID, _mine select CALL_STATE == "RING" && {_mine select CALL_WHO != player}, player]};
if (_wanted isNotEqualTo (LODESTAR_callMenu select [0, 3])) then {
    if (count LODESTAR_callMenu > 3 && {!isNull (LODESTAR_callMenu select 2)}) then {(LODESTAR_callMenu select 2) removeAction (LODESTAR_callMenu select 3)};
    LODESTAR_callMenu = _wanted;
    if (_wanted isNotEqualTo []) then {
        LODESTAR_callMenu = _wanted + [player addAction (if (_wanted select 1) then {
            [format ["<t color='#d9a03e'>Answer %1</t>", [_mine select CALL_WHO] call LODESTAR_fnc_callsign], {call LODESTAR_fnc_callAnswer}, [], 7, true]
        } else {
            ["<t color='#d9a03e'>Hang up the hologram call</t>", {["END", _this select 3] call LODESTAR_fnc_callAsk}, _mine select CALL_ID, 1, false]
        })];
    };
};
private _holos = call LODESTAR_fnc_callHolos;
// Bodies without a call, or too far away to see.
{
    _y params ["_anchor", "_man", "_light", "", "_place"];
    private _id = _x;
    if (_holos findIf {_x select 0 == _id} < 0 || {player distance ASLToAGL _place > 80}) then {
        if (player distance ASLToAGL _place < 40) then {playSound3D ["x\lodestar\addons\main\sounds\call_off.wav", objNull, false, _place, 2, 1, 40, 0, true]};
        {if (!isNull _x) then {deleteVehicle _x}} forEach [_man, _light, _anchor];
        LODESTAR_holoMen deleteAt _id;
    };
} forEach +LODESTAR_holoMen;
