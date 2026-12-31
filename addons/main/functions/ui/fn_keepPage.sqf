// What the open page has to remember, to look the same when it is opened again: [display]
params ["_display"];
private _page = _display getVariable ["LODESTAR_page", ""];
private _had = _display getVariable ["LODESTAR_data", createHashMap];
private _keep = createHashMap;
{if (_x in _had) then {_keep set [_x, _had get _x]}} forEach ["selected", "channel", "post", "tab", "camera", "vision", "field", "follow", "photo", "chosen", "words", "ours"];
if (_page in ["HOLOCOM", "PAD"]) then {_keep set ["view", [_had get "map"] call LODESTAR_fnc_getMapView]};
if (_page == "COMMS") then {_keep set ["draft", ctrlText (_had get "edit")]};
if (_page == "TIMERS") then {_keep set ["words", ctrlText (_had get "edit")]};
_keep
