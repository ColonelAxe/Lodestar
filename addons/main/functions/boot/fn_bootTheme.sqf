// The look chosen in the addon settings, or the first one.
private _all = call LODESTAR_fnc_bootThemes;
_all select ((_all findIf {_x get "id" == (missionNamespace getVariable ["LODESTAR_bootLook", ""])}) max 0)
