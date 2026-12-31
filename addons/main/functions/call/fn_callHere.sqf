#include "..\..\shared.hpp"
// The number of the call at the command post this equipment belongs to, or -1: ["RING" or "LIVE", object]
params ["_state", "_object"];
private _calls = missionNamespace getVariable ["LODESTAR_calls", []];
private _index = _calls findIf {
    _x select CALL_STATE == _state && {(_x select CALL_POST) isEqualType 0}
    && {private _post = LODESTAR_posts select (_x select CALL_POST); _object in (_post select POST_OBJECTS) && {[player, _post] call LODESTAR_fnc_callAt}}
};
if (_index < 0) then {-1} else {_calls select _index select CALL_ID}
