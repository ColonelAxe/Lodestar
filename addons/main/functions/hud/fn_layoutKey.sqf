// Where the arrangement of this layout is kept. Each style of the visor has its own, and so has a visor beside OPTRE's.
params ["_mode"];
(["layout", "lines"] select (["lines"] call LODESTAR_fnc_pref)) + _mode + (["", "VISR"] select LODESTAR_visrOn)
