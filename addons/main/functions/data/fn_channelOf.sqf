#include "..\..\shared.hpp"
// Which conversation a message belongs to for this player: "ALL", "LEADERS", the other group's name,
// or "@" and the id of the other player.
params ["_record"];
(_record select REC_DATA) params ["_channel", "_target", "", "", "_from"];
if (_channel == "PLAYER") exitWith {"@" + ([_target, _from] select (_target isEqualTo getPlayerUID player))};
if (_channel != "GROUP") exitWith {_channel};
groupId ([_target, _record select REC_GROUP] select (_target == group player))
