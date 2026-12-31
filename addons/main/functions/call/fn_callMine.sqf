#include "..\..\shared.hpp"
// The call this player takes part in as a person, or []. Calls to a command post count for the caller only.
private _calls = missionNamespace getVariable ["LODESTAR_calls", []];
_calls param [_calls findIf {_x select CALL_WHO == player || {(_x select CALL_POST) isEqualTo player}}, []]
