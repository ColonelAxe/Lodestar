#include "..\..\shared.hpp"
// Server only: [unit, "TAKE", number of the recorder], [unit, "PLAY", record id] or [unit, "STOP", command post].
if (!isServer) exitWith {};
params [["_unit", objNull, [objNull]], ["_what", "", [""]], ["_id", -1, [0]]];
if (isRemoteExecuted && {isMultiplayer} && {isNull _unit || {remoteExecutedOwner != owner _unit}}) exitWith {};
if (!isNull _unit && {!alive _unit}) exitWith {};

if (_what == "TAKE") exitWith {
    private _index = LODESTAR_boxes findIf {_x select BOX_ID == _id};
    if (_index < 0 || {isNull _unit}) exitWith {};
    private _box = LODESTAR_boxes select _index;
    private _object = _box select BOX_OBJECT;
    if (isNull _object || {!isNull (_box select BOX_HOLDER)} || {_unit distance _object > 6}) exitWith {};
    _box set [BOX_HOLDER, _unit];
    _box set [BOX_OBJECT, objNull];
    if (_object isKindOf "LODESTAR_PropRecorder") then {deleteVehicle _object};
    publicVariable "LODESTAR_boxes";
    // Say where it goes, because nothing on the body tells you.
    ([_unit] call LODESTAR_fnc_tapeHome) params [["_name", ""], ["_place", []]];
    private _text = if (_name == "") then {"It is read by your tablet or wrist terminal."} else {
        format ["Bring it to %1, %2 m away at grid %3. Stand next to the table or a screen and it is read by itself.", _name, round (_unit distance _place), mapGridPosition _place]
    };
    [format ["Recorder of %1", _box select BOX_NAME], _text, "order"] remoteExecCall ["LODESTAR_fnc_kitNotice", _unit];
};

if (_what == "PLAY") exitWith {
    private _entry = LODESTAR_store getOrDefault [_id, []];
    if (isNull _unit || {_entry isEqualTo []} || {_entry select 0 != side group _unit} || {_entry select 1 select REC_KIND != "BLACKBOX"}) exitWith {};
    private _post = LODESTAR_posts findIf {_x select POST_NAME != "" && {([_unit, _x] call LODESTAR_fnc_canUse) == ""} && {(_x select POST_SCREENS) findIf {_x select SCR_SURFACE == TABLE_SURFACE} >= 0}};
    if (_post < 0) exitWith {};
    [_unit, "STOP", _post] call LODESTAR_fnc_tapeRequest;
    // The table moves to where it happened, and back afterwards.
    private _data = _entry select 1 select REC_DATA;
    private _places = ((_data select 2) apply {_x select [1, 2]}) + ((_data select 3) apply {_x select [2, 2]});
    private _easts = _places apply {_x select 0};
    private _norths = _places apply {_x select 1};
    private _metres = 200 max (1.35 * ((selectMax _easts - selectMin _easts) max (selectMax _norths - selectMin _norths)));
    private _views = [];
    {
        if (_x select SCR_SURFACE == TABLE_SURFACE) then {
            _views pushBack [_forEachIndex, _x select SCR_CENTRE, _x select SCR_METRES, _x select SCR_CONTENT];
            _x set [SCR_CONTENT, "MAP"];
            _x set [SCR_CENTRE, [(selectMax _easts + selectMin _easts) / 2, (selectMax _norths + selectMin _norths) / 2]];
            _x set [SCR_METRES, _metres];
        };
    } forEach (LODESTAR_posts select _post select POST_SCREENS);
    LODESTAR_replays pushBack [_post, _id, CBA_missionTime, _views];
    publicVariable "LODESTAR_posts";
    publicVariable "LODESTAR_replays";
};

if (_what == "STOP") exitWith {
    private _index = LODESTAR_replays findIf {_x select 0 == _id};
    if (_index < 0) exitWith {};
    private _post = LODESTAR_posts select _id;
    if (!isNull _unit && {([_unit, _post] call LODESTAR_fnc_canUse) != ""}) exitWith {};
    {
        _x params ["_number", "_centre", "_metres", "_content"];
        private _screen = (_post select POST_SCREENS) param [_number, []];
        if (_screen isNotEqualTo []) then {
            _screen set [SCR_CENTRE, _centre];
            _screen set [SCR_METRES, _metres];
            _screen set [SCR_CONTENT, _content];
        };
    } forEach (LODESTAR_replays select _index select 3);
    LODESTAR_replays deleteAt _index;
    publicVariable "LODESTAR_posts";
    publicVariable "LODESTAR_replays";
};
