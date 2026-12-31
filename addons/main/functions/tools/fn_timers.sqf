#include "..\..\shared.hpp"
// Running timers, the first to end on top: [[seconds left, label, record number, for your group only], ...]
private _all = (["TIMER"] call LODESTAR_fnc_records) apply {
    (_x select REC_DATA) params ["_label", "", "_end", "_group"];
    [_end - CBA_missionTime, _label, _x select REC_ID, !isNull _group]
};
_all sort true;
_all
