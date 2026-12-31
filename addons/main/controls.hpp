class RscText;
class RscPicture;
class RscButton;
class RscMapControl;
class RscEdit;
class RscControlsGroup;
class RscStructuredText;
class ScrollBar;

class LODESTAR_Text: RscText {
    idc = -1;
    font = FONT_TEXT;
    shadow = 0;
    sizeEx = 0.04;
    colorText[] = {ICE,1};
    colorBackground[] = {0,0,0,0};
};
class LODESTAR_TextRight: LODESTAR_Text {style = 1;};
class LODESTAR_TextCenter: LODESTAR_Text {style = 2;};
class LODESTAR_TextMulti: LODESTAR_Text {style = 16; lineSpacing = 1;};
// On the walking display, over grass and sky: a dark edge keeps the text readable.
class LODESTAR_HudText: LODESTAR_Text {shadow = 2;};
class LODESTAR_HudTextRight: LODESTAR_TextRight {shadow = 2;};
class LODESTAR_HudTextCenter: LODESTAR_TextCenter {shadow = 2;};
class LODESTAR_HudTextMulti: LODESTAR_TextMulti {shadow = 2;};
class LODESTAR_Fill: LODESTAR_Text {colorBackground[] = {SCREEN,1};};
class LODESTAR_Picture: RscPicture {idc = -1; shadow = 0; colorText[] = {1,1,1,1};};
class LODESTAR_PictureKeep: LODESTAR_Picture {style = 2096;}; // keeps its shape
class LODESTAR_Structured: RscStructuredText {
    idc = -1;
    shadow = 0;
    size = 0.04;
    colorText[] = {ICE,1};
    class Attributes {font = FONT_TEXT; color = "#e9ecea"; align = "left"; shadow = 0;};
};
// Only the clickable part. Its look is drawn underneath by LODESTAR_fnc_panel.
class LODESTAR_Button: RscButton {
    idc = -1;
    font = FONT_TEXT;
    shadow = 0;
    sizeEx = 0.04;
    borderSize = 0;
    offsetX = 0;
    offsetY = 0;
    offsetPressedX = 0;
    offsetPressedY = 0;
    colorShadow[] = {0,0,0,0};
    colorBorder[] = {0,0,0,0};
    colorText[] = {ICE,1};
    colorDisabled[] = {ICE_DIM,0.5};
    colorBackground[] = {0,0,0,0};
    colorBackgroundActive[] = {0,0,0,0}; // fn_buttonOver lights up the surface instead
    colorBackgroundDisabled[] = {0,0,0,0};
    colorFocused[] = {0,0,0,0};
    soundClick[] = {"\x\lodestar\addons\main\sounds\click.wav", 0.6, 1};
};
class LODESTAR_ButtonLeft: LODESTAR_Button {style = 0;};
class LODESTAR_Edit: RscEdit {
    idc = -1;
    font = FONT_TEXT;
    shadow = 0;
    sizeEx = 0.04;
    style = 512; // no frame, ours is drawn underneath
    colorText[] = {ICE,1};
    colorBackground[] = {0,0,0,0};
    colorSelection[] = {HOLO,0.4};
    autocomplete = "";
};
class LODESTAR_Scroll: RscControlsGroup {
    idc = -1;
    class HScrollbar: ScrollBar {height = 0; width = 0;};
    class Controls {};
};
class LODESTAR_Map: RscMapControl {
    idc = -1;
    maxSatelliteAlpha = 0;
    alphaFadeStartScale = 0;
    alphaFadeEndScale = 0;
    scaleMin = 0.001;
    scaleMax = 1;
    scaleDefault = 0.1;
    colorBackground[] = {0.078,0.09,0.09,1};
    colorOutside[] = {0.035,0.04,0.043,1};
    colorSea[] = {0.055,0.082,0.098,1};
    colorForest[] = {0.13,0.18,0.14,0.6};
    colorForestBorder[] = {0,0,0,0};
    colorRocks[] = {0.25,0.25,0.23,0.35};
    colorRocksBorder[] = {0,0,0,0};
    colorCountlines[] = {0.36,0.38,0.35,0.55};
    colorMainCountlines[] = {0.52,0.54,0.49,0.7};
    colorCountlinesWater[] = {0.18,0.25,0.29,0.4};
    colorMainCountlinesWater[] = {0.22,0.31,0.36,0.6};
    colorLevels[] = {ICE_DIM,0.7};
    colorTracks[] = {ICE_DIM,0.35};
    colorTracksFill[] = {ICE_DIM,0.25};
    colorRoads[] = {ICE_DIM,0.7};
    colorRoadsFill[] = {ICE_DIM,0.5};
    colorMainRoads[] = {ICE,0.85};
    colorMainRoadsFill[] = {ICE_DIM,0.8};
    colorRailWay[] = {ICE_DIM,0.7};
    colorPowerLines[] = {ICE_DIM,0.2};
    colorGrid[] = {ICE_DIM,0.6};
    colorGridMap[] = {OUTLINE,0.35};
    colorNames[] = {ICE,0.85};
    colorText[] = {ICE,1};
};
// The look of the game's own map, for players who prefer it.
class LODESTAR_MapArma: RscMapControl {idc = -1; scaleMin = 0.001; scaleMax = 1; scaleDefault = 0.1;};
// For the small round maps, which are strips: no legend and no grid numbers, because every strip would show its own.
class LODESTAR_MapRound: LODESTAR_MapArma {
    showCountourInterval = 0; // spelled like this in the game
    colorGrid[] = {0,0,0,0};
    class Legend {
        x = -10; y = -10; w = 0.001; h = 0.001;
        font = "RobotoCondensed"; sizeEx = 0.001;
        colorBackground[] = {0,0,0,0}; color[] = {0,0,0,0};
    };
};
