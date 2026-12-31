#include "..\..\shared.hpp"
// Every photo you can open, newest first, your own unsent ones on top: [[key, title, below, photo, record], ...]
private _own = LODESTAR_photos apply {[_x select 0, format ["Photo, %1", _x select 2], "Not sent", _x select 1, []]};
reverse _own;
private _shared = [];
{
    private _data = _x select REC_DATA;
    private _photo = if (_x select REC_KIND == "PHOTO") then {_data} else {_data param [4, []]};
    if (_photo isNotEqualTo []) then {
        _shared pushBack [format ["R%1", _x select REC_ID], format ["%1, %2", ["Contact", "Photo"] select (_x select REC_KIND == "PHOTO"), _x select REC_TIME], _x select REC_AUTHOR, _photo, _x];
    };
} forEach (["PHOTO", "CONTACT"] call LODESTAR_fnc_records);
reverse _shared;
_own + _shared
