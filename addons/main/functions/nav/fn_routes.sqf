#include "..\..\shared.hpp"
// Numbers of all flight paths this side has shared, oldest first.
["LINE"] call LODESTAR_fnc_records select {_x select REC_DATA param [2, "line"] == "route"} apply {_x select REC_ID}
