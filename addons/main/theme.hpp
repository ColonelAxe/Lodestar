// The whole look lives here. Red, green, blue from 0 to 1.
// Reads like an ordinary tablet app in dark mode: near black glass, flat grey surfaces without outlines, white text.
// Amber is the main action and orders, blue what is chosen and friendly, red hostile, green all clear.
#define SCREEN 0.047,0.055,0.059
// A card on the glass, a field to type in, and a button.
#define RAISED 0.098,0.11,0.122
#define FIELD 0.137,0.153,0.169
#define RAISED_OVER 0.188,0.208,0.227
// Thin lines between rows.
#define OUTLINE 0.196,0.216,0.235
#define HOLO 0.765,0.8,0.808
#define ICE 0.914,0.925,0.918
#define ICE_DIM 0.604,0.643,0.651
// What is chosen, and the text on it. Dark text for on amber.
#define ROW 0.169,0.376,0.561
#define ROW_TEXT 1,1,1
#define DARK_TEXT 0.059,0.071,0.075
#define PALE 0.86,0.88,0.87
#define FRIENDLY 0.49,0.733,0.867
#define HOSTILE 0.902,0.404,0.361
#define GOLD 0.851,0.627,0.243
#define GOOD 0.498,0.714,0.537
// Light that really is projected in the world: hologram calls.
#define PROJECTED 0.51,0.76,0.87
#define FONT_TITLE "RobotoCondensedBold"
#define FONT_TEXT "RobotoCondensed"
#define UI_PATH(FILE) #FILE
#define UI(NAME) UI_PATH(\x\lodestar\addons\main\ui\NAME##_ca.paa)
