#include "..\..\shared.hpp"
#include "..\..\theme.hpp"
// After "Show numbers" in the command post: the number of each screen floats over the real one.
LODESTAR_identify params ["_id", "_until"];
if (diag_tickTime > _until) exitWith {};
{
    private _object = _x select SCR_OBJECT;
    if (!isNull _object) then {
        private _top = (0 boundingBoxReal _object) select 1 select 2;
        private _place = ASLToAGL (_object modelToWorldVisualWorld [0, 0, _top + 0.25]);
        drawIcon3D ["", [GOLD,1], _place, 0, 0, 0, [(_x select SCR_NAME splitString " ") select -1, "3D"] select (_x select SCR_SURFACE == TABLE_SURFACE), 2, 0.11, FONT_TITLE, "center"];
        drawIcon3D ["", [ICE,1], _place, 0, 1.6, 0, _x select SCR_NAME, 2, 0.035, FONT_TITLE, "center"];
    };
} forEach ((LODESTAR_posts param [_id, []]) param [POST_SCREENS, []]);
