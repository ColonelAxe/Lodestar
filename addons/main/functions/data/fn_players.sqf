// All real players, also in singleplayer.
if (isMultiplayer) then {allPlayers - entities "HeadlessClient_F"} else {[player] select {!isNull _x}}
