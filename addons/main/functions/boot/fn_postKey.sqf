#include "..\..\shared.hpp"
// The name of a command post's clock: [post, "PANEL" or "SCREENS"]. A number can be used again, so the time it was made counts too.
params ["_post", "_part"];
format ["%1_%2_%3", _part, _post select POST_ID, _post select POST_CREATED]
