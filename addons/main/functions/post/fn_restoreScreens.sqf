#include "..\..\shared.hpp"
// A prop that no longer belongs to a command post gets its own picture back, on this player's machine.
if (LODESTAR_dressed isEqualTo []) exitWith {};
LODESTAR_dressed = LODESTAR_dressed select {
    _x params ["_object", "_id", "_index", "_key"];
    private _screen = ((LODESTAR_posts param [_id, []]) param [POST_SCREENS, []]) param [_index, [objNull]];
    private _stays = !isNull _object && {_screen select SCR_OBJECT == _object};
    if (!_stays && {!isNull _object}) then {
        (_object getVariable [_key, [-1, "", ""]]) params ["_surface", "_original"];
        if (_surface >= 0) then {_object setObjectTexture [_surface, _original]};
        _object setVariable [_key, nil];
    };
    _stays
};
