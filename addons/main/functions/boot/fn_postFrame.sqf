#include "..\..\shared.hpp"
// Ten times a second, only while the screens of a command post start up.
private _screens = [];
private _busy = false;
{
    private _post = _x;
    if (_post select POST_NAME != "" && {[_post] call LODESTAR_fnc_postPower in ["OFF", "BOOT"]}) then {
        _busy = true;
        {
            private _distance = player distance (_x select SCR_OBJECT);
            if (_x select SCR_SURFACE != TABLE_SURFACE && {alive (_x select SCR_OBJECT)} && {_distance < 30}) then {_screens pushBack [_distance, _forEachIndex, _post]};
        } forEach (_post select POST_SCREENS);
    };
} forEach LODESTAR_posts;
if (!_busy) exitWith {
    [LODESTAR_postHandler] call CBA_fnc_removePerFrameHandler;
    LODESTAR_postHandler = -1;
};
_screens = [_screens, [], {_x select 0}, "ASCEND"] call BIS_fnc_sortBy;
{[_x select 2, _x select 1, _x select 0] call LODESTAR_fnc_updateScreen} forEach (_screens select [0, 6]);
