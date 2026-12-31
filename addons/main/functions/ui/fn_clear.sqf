// Removes the controls of one layer, or of all layers.
params ["_display", ["_layer", ""]];
private _layers = _display getVariable "LODESTAR_layers";
{
    {ctrlDelete _x} forEach (_layers getOrDefault [_x, []]);
    _layers deleteAt _x;
} forEach ([[_layer], keys _layers] select (_layer == ""));
