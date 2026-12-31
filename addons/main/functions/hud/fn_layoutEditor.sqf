// The visor's layout editor, over the live visor: [display]
params ["_display"];
LODESTAR_layoutPreview = call LODESTAR_fnc_layoutMode;
_display setVariable ["LODESTAR_page", "LAYOUT"];
_display setVariable ["LODESTAR_data", createHashMapFromArray [["selected", ""], ["drag", []], ["bar", [((_display getVariable "LODESTAR_grid") select 4) / 2 - 36, 42]]]];
_display displayAddEventHandler ["Unload", {
    LODESTAR_layoutPreview = "";
    [{call LODESTAR_fnc_hudTick}] call CBA_fnc_execNextFrame;
}];
_display displayAddEventHandler ["MouseButtonDown", {["DOWN", _this] call LODESTAR_fnc_layoutMouse}];
_display displayAddEventHandler ["MouseMoving", {["MOVE", _this] call LODESTAR_fnc_layoutMouse}];
_display displayAddEventHandler ["MouseButtonUp", {["UP", _this] call LODESTAR_fnc_layoutMouse}];
_display displayAddEventHandler ["MouseZChanged", {["WHEEL", _this] call LODESTAR_fnc_layoutMouse}];
_display displayAddEventHandler ["KeyDown", {
    params ["_display", "_key", "_shift", "_ctrl"];
    if (_key == 38 && _shift && _ctrl) exitWith {_display closeDisplay 2; true};
    false
}];
call LODESTAR_fnc_hudTick;
[_display] call LODESTAR_fnc_layoutDraw;
