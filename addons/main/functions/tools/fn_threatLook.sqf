#include "..\..\theme.hpp"
// Name and colour of a threat level: [level]
params ["_level"];
[["Normal", [HOLO,1]], ["Raised", [GOLD,1]], ["High", [0.898,0.494,0.216,1]], ["Critical", [0.86,0.275,0.227,1]]] select (0 max _level min 3)
