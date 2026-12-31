#include "..\..\shared.hpp"
// Known records of these kinds, oldest first: ["ORDER", "CONTACT"] call LODESTAR_fnc_records
private _kinds = _this;
private _ids = keys LODESTAR_records;
_ids sort true;
_ids apply {LODESTAR_records get _x} select {_x select REC_KIND in _kinds}
