// A callsign without extra spaces or signs the game would read as code, at most 24 letters.
params ["_text"];
((((_text splitString "%") joinString "") trim [" ", 0]) select [0, 24]) trim [" ", 0]
