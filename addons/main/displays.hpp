// The device: every page is drawn into this by script.
class LODESTAR_Device {
    idd = DEVICE_IDD;
    movingEnable = 0;
    enableSimulation = 1;
    class controlsBackground {};
    class controls {};
};

// Drawn onto the surface of an object. Coordinates run from 0 to 1 across the picture.
// The frame is one picture (ui/wall) with a window for the map; art/build_art.py draws it to these measures.
class LODESTAR_Screen {
    idd = -1;
    movingEnable = 0;
    enableSimulation = 1;
    class controlsBackground {
        class Back: LODESTAR_Fill {x = 0; y = 0; w = 1; h = 1;};
        class Map: LODESTAR_Map {idc = SCREEN_MAP; x = 0.013; y = 0.12; w = 0.974; h = 0.757;};
        // A split screen. Script puts them in place.
        class Picture0: LODESTAR_Picture {idc = FIELD_PICTURE; x = 0; y = 0; w = 0; h = 0;};
        class Picture1: Picture0 {idc = FIELD_PICTURE + 1;};
        class Picture2: Picture0 {idc = FIELD_PICTURE + 2;};
        class Picture3: Picture0 {idc = FIELD_PICTURE + 3;};
        class Map0: LODESTAR_Map {idc = FIELD_MAP; x = 0.013; y = 0.12; w = 0.4; h = 0.3;};
        class Map1: Map0 {idc = FIELD_MAP + 1;};
        class Map2: Map0 {idc = FIELD_MAP + 2;};
        class Map3: Map0 {idc = FIELD_MAP + 3;};
        class Text0: LODESTAR_TextMulti {idc = FIELD_TEXT; x = 0; y = 0; w = 0; h = 0; sizeEx = 0.045;};
        class Text1: Text0 {idc = FIELD_TEXT + 1;};
        class Text2: Text0 {idc = FIELD_TEXT + 2;};
        class Text3: Text0 {idc = FIELD_TEXT + 3;};
        class Tag0: LODESTAR_Text {idc = FIELD_TAG; x = 0; y = 0; w = 0; h = 0; sizeEx = 0.045; colorBackground[] = {SCREEN,0.85};};
        class Tag1: Tag0 {idc = FIELD_TAG + 1;};
        class Tag2: Tag0 {idc = FIELD_TAG + 2;};
        class Tag3: Tag0 {idc = FIELD_TAG + 3;};
    };
    class controls {
        class Frame: LODESTAR_Picture {text = UI(wall); x = 0; y = 0; w = 1; h = 1;};
        class Title: LODESTAR_Text {idc = SCREEN_TITLE; font = FONT_TITLE; x = 0.012; y = 0.005; w = 0.42; h = 0.085; sizeEx = 0.062;};
        class Status: LODESTAR_TextRight {idc = SCREEN_STATUS; font = FONT_TITLE; x = 0.485; y = 0.016; w = 0.5; h = 0.076; sizeEx = 0.062;};
        class Edge0: LODESTAR_Fill {idc = SCREEN_EDGE; show = 0; x = 0; y = 0; w = 1; h = 0.014;};
        class Edge1: Edge0 {idc = SCREEN_EDGE + 1; y = 0.986;};
        class Edge2: Edge0 {idc = SCREEN_EDGE + 2; w = 0.008; h = 1;};
        class Edge3: Edge2 {idc = SCREEN_EDGE + 3; x = 0.992;};
        class Name: LODESTAR_Text {idc = SCREEN_NAME; x = 0.012; y = 0.91; w = 0.5; h = 0.085; sizeEx = 0.055; colorText[] = {ICE_DIM,1};};
        class Footer: LODESTAR_TextRight {idc = SCREEN_FOOTER; x = 0.59; y = 0.91; w = 0.4; h = 0.085; sizeEx = 0.055;};
        class Emblem: LODESTAR_PictureKeep {idc = SCREEN_EMBLEM; text = UI(start_logo); x = 0.35; y = 0.2; w = 0.3; h = 0.42;};
        class Nets: LODESTAR_TextMulti {idc = SCREEN_NETS; x = 0.04; y = 0.15; w = 0.92; h = 0.7; sizeEx = 0.07;};
        class Message: LODESTAR_TextCenter {idc = SCREEN_MESSAGE; x = 0.05; y = 0.68; w = 0.9; h = 0.12; sizeEx = 0.075;};
        // Hidden, except while the command post starts up.
        class BootBack: LODESTAR_Fill {idc = BOOT_BACK; show = 0; x = 0.013; y = 0.12; w = 0.974; h = 0.757;};
        class BootLogo: LODESTAR_PictureKeep {idc = BOOT_LOGO; show = 0; text = UI(start_logo); x = 0.33; y = 0.14; w = 0.34; h = 0.4;};
        class BootTitle: LODESTAR_TextCenter {idc = BOOT_TITLE; show = 0; font = "EtelkaMonospacePro"; x = 0.03; y = 0.55; w = 0.94; h = 0.1; sizeEx = 0.07;};
        class BootSub: BootTitle {idc = BOOT_SUB; y = 0.66; sizeEx = 0.055;};
        class BootBar: LODESTAR_Fill {idc = BOOT_BAR; show = 0; x = 0.05; y = 0.835; w = 0; h = 0.018;};
        class BootLine0: LODESTAR_Text {idc = BOOT_LINE; show = 0; font = "EtelkaMonospacePro"; x = 0.03; y = 0.135; w = 0.6; h = 0.055; sizeEx = 0.042;};
        class BootState0: LODESTAR_TextRight {idc = BOOT_STATE; show = 0; font = "EtelkaMonospacePro"; x = 0.5; y = 0.135; w = 0.47; h = 0.055; sizeEx = 0.042;};
        class BootLine1: BootLine0 {idc = BOOT_LINE + 1; y = 0.191;};
        class BootState1: BootState0 {idc = BOOT_STATE + 1; y = 0.191;};
        class BootLine2: BootLine0 {idc = BOOT_LINE + 2; y = 0.247;};
        class BootState2: BootState0 {idc = BOOT_STATE + 2; y = 0.247;};
        class BootLine3: BootLine0 {idc = BOOT_LINE + 3; y = 0.303;};
        class BootState3: BootState0 {idc = BOOT_STATE + 3; y = 0.303;};
        class BootLine4: BootLine0 {idc = BOOT_LINE + 4; y = 0.359;};
        class BootState4: BootState0 {idc = BOOT_STATE + 4; y = 0.359;};
        class BootLine5: BootLine0 {idc = BOOT_LINE + 5; y = 0.415;};
        class BootState5: BootState0 {idc = BOOT_STATE + 5; y = 0.415;};
        class BootLine6: BootLine0 {idc = BOOT_LINE + 6; y = 0.471;};
        class BootState6: BootState0 {idc = BOOT_STATE + 6; y = 0.471;};
        class BootLine7: BootLine0 {idc = BOOT_LINE + 7; y = 0.527;};
        class BootState7: BootState0 {idc = BOOT_STATE + 7; y = 0.527;};
        class BootLine8: BootLine0 {idc = BOOT_LINE + 8; y = 0.583;};
        class BootState8: BootState0 {idc = BOOT_STATE + 8; y = 0.583;};
        class BootLine9: BootLine0 {idc = BOOT_LINE + 9; y = 0.639;};
        class BootState9: BootState0 {idc = BOOT_STATE + 9; y = 0.639;};
        class BootLine10: BootLine0 {idc = BOOT_LINE + 10; y = 0.695;};
        class BootState10: BootState0 {idc = BOOT_STATE + 10; y = 0.695;};
        class BootLine11: BootLine0 {idc = BOOT_LINE + 11; y = 0.751;};
        class BootState11: BootState0 {idc = BOOT_STATE + 11; y = 0.751;};
    };
};

class RscTitles {
    class LODESTAR_Cockpit {
        idd = -1;
        movingEnable = 0;
        enableSimulation = 1;
        duration = 1e10;
        fadeIn = 0;
        fadeOut = 0;
        onLoad = "_this call LODESTAR_fnc_cockpitCreate";
        class controls {};
    };
    class LODESTAR_Drone {
        idd = -1;
        movingEnable = 0;
        enableSimulation = 1;
        duration = 1e10;
        fadeIn = 0;
        fadeOut = 0;
        onLoad = "_this call LODESTAR_fnc_droneCreate";
        class controls {};
    };
    class LODESTAR_Hud {
        idd = -1;
        movingEnable = 0;
        enableSimulation = 1;
        duration = 1e10;
        fadeIn = 0;
        fadeOut = 0;
        onLoad = "_this call LODESTAR_fnc_hudCreate";
        class controls {};
    };
};
