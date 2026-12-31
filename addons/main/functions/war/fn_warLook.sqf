#include "..\..\theme.hpp"
// How a zone looks: [state] gives [word, colour]
params ["_state"];
switch (_state) do {
    case "OURS": {["Ours", [FRIENDLY,1]]};
    case "CONTESTED": {["Contested", [GOLD,1]]};
    case "ENEMY": {["Enemy", [HOSTILE,1]]};
    default {["", [ICE_DIM,1]]};
}
