#include "..\..\shared.hpp"
// Answers the call that rings for you, or at the command post where you are. Returns false when none does.
private _calls = (missionNamespace getVariable ["LODESTAR_calls", []]) select {_x select CALL_STATE == "RING" && {_x select CALL_WHO != player} && {[player, _x select CALL_POST] call LODESTAR_fnc_callThere}};
if (_calls isEqualTo []) exitWith {false};
// One for you alone goes first.
private _call = _calls select ((_calls findIf {(_x select CALL_POST) isEqualTo player}) max 0);
private _target = _call select CALL_POST;
(["ANSWER", _call select CALL_ID] + ([if (_target isEqualType objNull) then {[]} else {LODESTAR_posts select _target}] call LODESTAR_fnc_callSpot)) call LODESTAR_fnc_callAsk;
true
