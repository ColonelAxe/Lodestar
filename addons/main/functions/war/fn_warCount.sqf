// A number with its word: [2, "mission"] gives "2 missions"
params ["_number", "_word"];
format ["%1 %2%3", _number, _word, ["s", ""] select (_number == 1)]
