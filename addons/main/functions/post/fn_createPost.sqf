#include "..\..\shared.hpp"
// Server only: [name, side or sideUnknown for everyone, objects, 3D tables] call LODESTAR_fnc_createPost
// A 3D table is any object that marks the spot, for example an invisible helipad on a table.
// Always creates a post, even an unusable one, so players get told what is wrong.
params [
    ["_name", "", [""]],
    ["_side", sideUnknown, [sideUnknown]],
    ["_objects", [], [[]]],
    ["_tables", [], [[]]],
    ["_notes", [], [[]]]
];
if (!isServer || {isRemoteExecuted}) exitWith {-1};
if (isNil "LODESTAR_posts") then {LODESTAR_posts = []};
if ({_x select POST_NAME != ""} count LODESTAR_posts >= MAX_POSTS) exitWith {
    diag_log text format ["[Lodestar] Command post '%1' skipped: a mission can have %2.", _name, MAX_POSTS];
    -1
};
if (_name == "") then {_name = "Command post"};

private _taken = [];
{_taken append (_x select POST_OBJECTS)} forEach LODESTAR_posts;
private _label = {getText (configOf _this >> "displayName")};

private _equipment = [];
{
    if (_x in _taken) then {
        _notes pushBack format ["%1 already belongs to another command post.", _x call _label];
        continue;
    };
    if (isSimpleObject _x) then {
        _notes pushBack format ["%1 is a simple object. Turn that off in its attributes.", _x call _label];
        continue;
    };
    _equipment pushBackUnique ([_x] call LODESTAR_fnc_replaceItem);
} forEach _objects;

// Holo tables of other mods show the 3D terrain. The rest of the equipment gets flat pictures.
private _holoTables = _equipment select {[_x] call LODESTAR_fnc_isHoloTable};
// A table module synced to a holo table already takes care of it.
_tables = _tables + (_holoTables select {
    private _table = _x;
    _tables findIf {_table in synchronizedObjects _x} < 0
});

// The first screen of every object goes first, so one prop with many screens can't push out the others.
private _found = [];
{
    private _object = _x;
    private _order = _forEachIndex;
    {_found pushBack [_forEachIndex, _order, _x, _object]} forEach ([_object] call LODESTAR_fnc_findSurfaces);
    diag_log text format ["[Lodestar] %1 is built with parts %2, pictures %3", typeOf _object, getArray (configOf _object >> "hiddenSelections"), getObjectTextures _object];
} forEach (_equipment - _holoTables);
_found = [_found, [], {(_x select 0) * 1000 + (_x select 1)}, "ASCEND"] call BIS_fnc_sortBy;
_found = _found apply {[_x select 3, _x select 2]};
// Nothing looks like a screen: use any part that accepts a picture instead of giving up.
if (_found isEqualTo [] && {_tables isEqualTo []}) then {
    _found = (_equipment select {getObjectTextures _x isNotEqualTo []}) apply {[_x, 0]};
};
private _room = MAX_SCREENS - (count _tables min 4);
if (count _found > _room) then {
    _notes pushBack format ["Only the first %1 screens are used.", _room];
    _found resize _room;
};

private _single = count _found == 1;
private _screens = [];
{
    _x params ["_object", "_surface"];
    private _content = ["MAP", "STANDBY"] select (!_single && {"laptop" in toLowerANSI typeOf _object});
    _screens pushBack [_object, _surface, format ["Screen %1", _forEachIndex + 1], _content, getPosWorld _object select [0, 2], 2000, ["", objNull, "", 0], 0, 0, []];
} forEach _found;

// Tables, and the furniture they are synced to, so players have something to walk up to.
{
    private _metres = MIN_METRES max (_x getVariable ["LODESTAR_tableMetres", 2000]);
    // A module marks the exact spot. On a holo table, start at the top of the model and stay inside its edges.
    private _size = _x getVariable ["LODESTAR_tableSize", 1.6];
    private _lift = 0;
    if (_x in _holoTables) then {
        (0 boundingBoxReal _x) params ["_low", "_high"];
        _size = 0.8 * (((_high select 0) - (_low select 0)) min ((_high select 1) - (_low select 1)));
        // Heights count from the object's own origin.
        _lift = ((_x modelToWorldWorld [0, 0, _high select 2]) select 2) - (getPosASL _x select 2);
    };
    _size = 0.4 max _size min 6;
    _screens pushBack [_x, TABLE_SURFACE, ["3D table", format ["3D table %1", _forEachIndex + 1]] select (count _tables > 1), "MAP", getPosWorld _x select [0, 2], _metres, ["", objNull, "", 0], _size, _lift, [], [0, 0]];
    {
        if (!(_x isKindOf "Logic") && {!(_x isKindOf "Man")} && {!isSimpleObject _x} && {!(_x in _taken)}) then {_equipment pushBackUnique _x};
    } forEach synchronizedObjects _x;
} forEach (_tables select [0, 4]);

if (_equipment isEqualTo []) then {
    _notes pushBack (["Sync the 3D table module to a table, so players can open its controls.", "No usable equipment. Sync the module to a laptop and a screen."] select (_screens isEqualTo []));
} else {
    if (_screens isEqualTo []) then {_notes pushBack "None of the equipment can show a picture. Add a screen."};
};

// A number that a removed post left free, or the next one.
private _id = LODESTAR_posts findIf {_x select POST_NAME == ""};
if (_id < 0) then {_id = count LODESTAR_posts};
LODESTAR_posts set [_id, [_id, _name, _side, _equipment, _screens, _notes, CBA_missionTime]];
publicVariable "LODESTAR_posts";
// A table that was only just made can't be measured yet.
{
    if (_x select SCR_SURFACE == TABLE_SURFACE && {_x select SCR_OBJECT in _holoTables}) then {
        [LODESTAR_fnc_fitTable, [_id, _forEachIndex], 2] call CBA_fnc_waitAndExecute;
    };
} forEach _screens;

diag_log text format ["[Lodestar] Command post '%1': equipment %2, screens %3, notes %4", _name, _equipment apply {typeOf _x}, _screens apply {[typeOf (_x select SCR_OBJECT), _x select SCR_SURFACE]}, _notes];
_id
