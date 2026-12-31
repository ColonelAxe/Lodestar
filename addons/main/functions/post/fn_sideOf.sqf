// The side behind a "Who can use it" choice: 0 everyone, 1 BLUFOR, 2 OPFOR, 3 Independent, 4 Civilian.
params [["_choice", 0, [0]]];
[sideUnknown, west, east, independent, civilian] param [_choice, sideUnknown]
