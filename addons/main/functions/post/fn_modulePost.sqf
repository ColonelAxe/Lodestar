// Command post module, server only. Collects the equipment and hands it to createPost.
params [["_logic", objNull, [objNull]], ["_units", [], [[]]], ["_activated", true, [true]]];
if (!isServer || {!_activated} || {isNull _logic}) exitWith {};

private _notes = [];
private _usable = {!isNull _this && {!(_this isKindOf "Logic")} && {!(_this isKindOf "Man")}};

// Props can be missing from the list the module receives, so read the sync lines as well.
private _synced = _units + synchronizedObjects _logic;
_synced = _synced arrayIntersect _synced;
private _objects = _synced select {_x call _usable};

// 3D tables join when synced, or when they stand close by.
private _tables = (allMissionObjects "LODESTAR_ModuleTable") select {
    (_x in _synced || {_x distance _logic < 25}) && {!(_x getVariable ["LODESTAR_taken", false])}
};
{_x setVariable ["LODESTAR_taken", true]} forEach _tables;

if (_objects isEqualTo []) then {
    _objects = nearestObjects [_logic, [], 10] select {
        _x call _usable && {typeOf _x != ""} && {
            "laptop" in toLowerANSI typeOf _x || {([_x, true] call LODESTAR_fnc_findSurfaces) isNotEqualTo []}
        }
    };
    if (_objects isNotEqualTo []) then {
        _notes pushBack "Nothing was synced, so it uses the equipment within 10 metres.";
    };
};

private _side = [_logic getVariable ["LODESTAR_postSide", 0]] call LODESTAR_fnc_sideOf;
[_logic getVariable ["LODESTAR_postName", ""], _side, _objects, _tables, _notes] call LODESTAR_fnc_createPost;
