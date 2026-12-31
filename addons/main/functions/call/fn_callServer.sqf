#include "..\..\shared.hpp"
// Server only, every two seconds: ends calls that nobody answers, and those whose caller or command post is out.
if (isNil "LODESTAR_calls" || {LODESTAR_calls isEqualTo []}) exitWith {};
private _fit = {
    params ["_unit"];
    alive _unit && {lifeState _unit != "INCAPACITATED"} && {!(_unit getVariable ["ACE_isUnconscious", false])}
};
private _good = LODESTAR_calls select {
    private _call = _x;
    private _target = _call select CALL_POST;
    private _live = _call select CALL_STATE == "LIVE";
    [_call select CALL_WHO] call _fit
    && {_live || {CBA_missionTime - (_call select CALL_SINCE) < 45}}
    && {
        if (_target isEqualType objNull) then {[_target] call _fit && {side group _target == side group (_call select CALL_WHO)}} else {
            private _post = LODESTAR_posts param [_target, []];
            private _place = ASLToAGL (_call select CALL_PLACE);
            _post isNotEqualTo [] && {_post select POST_NAME != ""}
            && {!_live || {(call LODESTAR_fnc_players) findIf {alive _x && {_x distance _place < 60}} >= 0}}
        }
    }
};
if (count _good != count LODESTAR_calls) then {
    LODESTAR_calls = _good;
    publicVariable "LODESTAR_calls";
};
