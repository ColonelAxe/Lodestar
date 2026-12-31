// Puts a small hologram of a vehicle on a 3D table: [table, vehicle, position (ASL), direction, length in metres].
// Only on this player's machine. Returns false when there is no room or no model.
#define MAX_HOLOS 24
params ["_table", "_vehicle", "_position", "_direction", "_length"];
private _index = LODESTAR_holos findIf {_x select 1 == _vehicle && {_x select 0 == _table}};
if (_index < 0) then {
    if (count LODESTAR_holos >= MAX_HOLOS) exitWith {};
    // A prop made as a hologram if there is one, or else the vehicle's own model in hologram blue.
    private _class = [_vehicle] call LODESTAR_fnc_holoClass;
    private _own = _class == "";
    if (_own) then {_class = typeOf _vehicle};
    private _holo = createSimpleObject [_class, [0, 0, -500], true];
    if (!isNull _holo && {_own}) then {
        {_holo setObjectTexture [_forEachIndex, "#(argb,8,8,3)color(0.2,0.62,0.95,1,co)"]} forEach getObjectTextures _holo;
    };
    (boundingBoxReal _holo) params ["_low", "_high"];
    private _longest = ((_high select 0) - (_low select 0)) max ((_high select 1) - (_low select 1));
    LODESTAR_holos pushBack [_table, _vehicle, _holo, _length / (_longest max 0.1), _low select 2, 0];
    _index = count LODESTAR_holos - 1;
    diag_log text format ["[Lodestar] Hologram of %1 uses %2, %3 m long.", typeOf _vehicle, _class, _longest];
};
if (_index < 0) exitWith {false};
private _entry = LODESTAR_holos select _index;
_entry params ["", "", "_holo", "_scale", "_bottom"];
if (isNull _holo) exitWith {false};
_entry set [5, diag_tickTime];
_holo setPosWorld (_position vectorAdd [0, 0, 0.01 - _bottom * _scale]);
_holo setVectorDirAndUp [[sin _direction, cos _direction, 0], [0, 0, 1]];
_holo setObjectScale _scale; // turning an object resets its size
true
