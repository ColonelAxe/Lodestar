// The grid a layer is drawn on. A part of the visor that was moved or resized has its own. [display, layer]
params ["_display", "_layer"];
(_display getVariable ["LODESTAR_moved", createHashMap]) getOrDefault [_layer, _display getVariable "LODESTAR_grid"]
