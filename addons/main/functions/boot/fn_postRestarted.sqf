#include "..\..\shared.hpp"
// From the server to everyone: this command post starts again. [number, reason, seconds without power]
params [["_id", -1, [0]], ["_reason", "", [""]], ["_off", 0, [0]]];
if (!hasInterface || {isMultiplayer && {isRemoteExecuted} && {remoteExecutedOwner != 2}}) exitWith {};
private _post = (missionNamespace getVariable ["LODESTAR_posts", []]) param [_id, []];
if (_post isEqualTo [] || {_post select POST_NAME == ""}) exitWith {};
private _play = _reason == "MANUAL" || {LODESTAR_bootOn && LODESTAR_bootPosts};
[_post, _off, _play, _reason] call LODESTAR_fnc_startPost;
private _key = [_post, "PANEL"] call LODESTAR_fnc_postKey;
[_key, _off, _play, _reason] call LODESTAR_fnc_bootClock;

private _display = uiNamespace getVariable ["LODESTAR_device", displayNull];
if (!isNull _display && {_display getVariable ["LODESTAR_kind", ""] == "POST"} && {_display getVariable ["LODESTAR_post", -1] == _id}) then {
    [_display, "CONSOLE", createHashMapFromArray [["post", _id]], _key] call LODESTAR_fnc_bootAgain;
};
