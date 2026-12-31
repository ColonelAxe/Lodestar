class CfgFactionClasses {
    class NO_CATEGORY;
    class LODESTAR: NO_CATEGORY {displayName = "Lodestar";};
};

// Attribute classes carry the same name as their property, so scripts read them by that name.
#define WHO_CAN_USE(PROPERTY) \
    class PROPERTY: Combo { \
        property = #PROPERTY; \
        displayName = "Who can use it"; \
        tooltip = "Other sides see a locked screen."; \
        typeName = "NUMBER"; \
        defaultValue = 0; \
        class Values { \
            class Everyone {name = "Everyone"; value = 0;}; \
            class West {name = "BLUFOR"; value = 1;}; \
            class East {name = "OPFOR"; value = 2;}; \
            class Independent {name = "Independent"; value = 3;}; \
            class Civilian {name = "Civilian"; value = 4;}; \
        }; \
    }

class CfgVehicles {
    class Logic;
    class Module_F: Logic {
        class AttributesBase {
            class Edit;
            class Combo;
            class ModuleDescription;
        };
        class ModuleDescription;
    };
    class LODESTAR_ModuleBase: Module_F {
        scope = 1;
        scopeCurator = 1;
        author = "Axion Interactive";
        category = "LODESTAR";
        icon = UI(emblem);
        functionPriority = 1;
        isGlobal = 0;
        isTriggerActivated = 0;
        isDisposable = 0;
        is3DEN = 0;
    };
    class LODESTAR_ModuleCommandPost: LODESTAR_ModuleBase {
        scope = 2;
        scopeCurator = 1; // Zeus has modules of its own, below
        displayName = "Command post";
        function = "LODESTAR_fnc_modulePost";
        class Attributes: AttributesBase {
            class LODESTAR_postName: Edit {
                property = "LODESTAR_postName";
                displayName = "Name";
                tooltip = "Shown on the screens and in the control panel.";
                typeName = "STRING";
                defaultValue = """Command post""";
            };
            WHO_CAN_USE(LODESTAR_postSide);
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Sync this to a laptop and one or more screens. If nothing is synced, it uses the laptops and screens within 10 metres. A 3D command table within 25 metres joins by itself.";
        };
    };
    class LODESTAR_ModuleTable: LODESTAR_ModuleBase {
        scope = 2;
        scopeCurator = 1; // Zeus has modules of its own, below
        displayName = "3D command table";
        function = "LODESTAR_fnc_moduleTable";
        class Attributes: AttributesBase {
            class LODESTAR_tableSize: Edit {
                property = "LODESTAR_tableSize";
                displayName = "Size in metres";
                tooltip = "How wide the projected terrain is.";
                typeName = "NUMBER";
                defaultValue = 1.6;
            };
            class LODESTAR_tableMetres: Edit {
                property = "LODESTAR_tableMetres";
                displayName = "Terrain shown, in metres";
                tooltip = "Players can change this in the control panel.";
                typeName = "NUMBER";
                defaultValue = 2000;
            };
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Place this on top of a table: the terrain appears at the height of this module. Sync it to the table so players can open the controls there.";
        };
    };
    class LODESTAR_ModuleCamera: LODESTAR_ModuleBase {
        scope = 2;
        scopeCurator = 1; // Zeus has modules of its own, below
        displayName = "Fixed camera";
        function = "LODESTAR_fnc_moduleCamera";
        class Attributes: AttributesBase {
            class LODESTAR_cameraName: Edit {
                property = "LODESTAR_cameraName";
                displayName = "Name";
                tooltip = "For example: Main gate.";
                typeName = "STRING";
                defaultValue = """Fixed camera""";
            };
            WHO_CAN_USE(LODESTAR_cameraSide);
            class LODESTAR_cameraPitch: Edit {
                property = "LODESTAR_cameraPitch";
                displayName = "Tilt in degrees";
                tooltip = "Below zero looks down.";
                typeName = "NUMBER";
                defaultValue = -10;
            };
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "The camera looks from the exact position and direction of this module. Raise it to the height you want.";
        };
    };

    // The mission maker kit: sync a start (Hack or When) to one or more Then modules.
    class LODESTAR_ModuleHack: LODESTAR_ModuleBase {
        scope = 2;
        scopeCurator = 1;
        displayName = "When: hacked";
        function = "LODESTAR_fnc_moduleHack";
        class Attributes: AttributesBase {
            class LODESTAR_hackText: Edit {
                property = "LODESTAR_hackText";
                displayName = "Action";
                tooltip = "What the player reads.";
                typeName = "STRING";
                defaultValue = """Hack the terminal""";
            };
            class LODESTAR_hackSeconds: Edit {
                property = "LODESTAR_hackSeconds";
                displayName = "Seconds";
                tooltip = "How long the key is held.";
                typeName = "NUMBER";
                defaultValue = 8;
            };
            class LODESTAR_hackSide: Combo {
                property = "LODESTAR_hackSide";
                displayName = "Who can do it";
                tooltip = "";
                typeName = "NUMBER";
                defaultValue = 0;
                class Values {class V0 {name = "Every player"; value = 0;}; class V1 {name = "BLUFOR"; value = 1;}; class V2 {name = "OPFOR"; value = 2;}; class V3 {name = "Independent"; value = 3;};};
            };
            class LODESTAR_hackDevice: Combo {
                property = "LODESTAR_hackDevice";
                displayName = "Needs a tablet or wrist terminal";
                tooltip = "";
                typeName = "NUMBER";
                defaultValue = 0;
                class Values {class V0 {name = "No"; value = 0;}; class V1 {name = "Yes"; value = 1;};};
            };
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Sync this to a laptop, terminal or any other object, and to one or more Then modules. When a player has hacked it, those happen.";
        };
    };
    class LODESTAR_ModuleWhen: LODESTAR_ModuleBase {
        scope = 2;
        scopeCurator = 1;
        displayName = "When: something happens";
        function = "LODESTAR_fnc_moduleWhen";
        class Attributes: AttributesBase {
            class LODESTAR_when: Combo {
                property = "LODESTAR_when";
                displayName = "What";
                tooltip = "";
                typeName = "NUMBER";
                defaultValue = 0;
                class Values {class V0 {name = "Players come here"; value = 0;}; class V1 {name = "Time has passed"; value = 1;}; class V2 {name = "Synced things are destroyed"; value = 2;}; class V3 {name = "A synced trigger fires"; value = 3;}; class V4 {name = "The threat level gets this high"; value = 4;}; class V5 {name = "A motion sensor feels movement"; value = 5;}; class V6 {name = "A hologram call is answered"; value = 6;}; class V7 {name = "A black box is read"; value = 7;}; class V8 {name = "A campaign place becomes ours"; value = 8;}; class V9 {name = "A timer ends"; value = 9;}; class V10 {name = "An order is done"; value = 10;};};
            };
            class LODESTAR_whenNumber: Edit {
                property = "LODESTAR_whenNumber";
                displayName = "Number";
                tooltip = "Metres for players that come here, seconds for time, 1 to 3 for the threat level.";
                typeName = "NUMBER";
                defaultValue = 50;
            };
            class LODESTAR_whenText: Edit {
                property = "LODESTAR_whenText";
                displayName = "Name";
                tooltip = "Only this place, timer, sensor or group. Empty means any.";
                typeName = "STRING";
                defaultValue = """""";
            };
            class LODESTAR_whenSide: Combo {
                property = "LODESTAR_whenSide";
                displayName = "For";
                tooltip = "";
                typeName = "NUMBER";
                defaultValue = 0;
                class Values {class V0 {name = "The players' side"; value = 0;}; class V1 {name = "BLUFOR"; value = 1;}; class V2 {name = "OPFOR"; value = 2;}; class V3 {name = "Independent"; value = 3;};};
            };
            class LODESTAR_whenRepeat: Combo {
                property = "LODESTAR_whenRepeat";
                displayName = "How often";
                tooltip = "";
                typeName = "NUMBER";
                defaultValue = 0;
                class Values {class V0 {name = "Once"; value = 0;}; class V1 {name = "Every time"; value = 1;};};
            };
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Sync this to one or more Then modules. When it happens, those happen.";
        };
    };
    class LODESTAR_ModuleThen: LODESTAR_ModuleBase {
        scope = 2;
        scopeCurator = 1;
        displayName = "Then: do this";
        function = "LODESTAR_fnc_moduleThen";
        class Attributes: AttributesBase {
            class LODESTAR_then: Combo {
                property = "LODESTAR_then";
                displayName = "What";
                tooltip = "";
                typeName = "NUMBER";
                defaultValue = 0;
                class Values {class V0 {name = "Show a notice"; value = 0;}; class V1 {name = "Send a chat message"; value = 1;}; class V2 {name = "Give an order"; value = 2;}; class V3 {name = "Place a marker here"; value = 3;}; class V4 {name = "Report a contact here"; value = 4;}; class V5 {name = "Start a timer"; value = 5;}; class V6 {name = "Set the threat level"; value = 6;}; class V7 {name = "Cut the power"; value = 7;}; class V8 {name = "A synced person calls the command post"; value = 8;}; class V9 {name = "Sound the alarm"; value = 9;}; class V10 {name = "Synced things appear"; value = 10;}; class V11 {name = "A campaign place changes hands"; value = 11;}; class V12 {name = "Win the mission"; value = 12;}; class V13 {name = "Lose the mission"; value = 13;}; class V14 {name = "Run code"; value = 14;};};
            };
            class LODESTAR_thenText: Edit {
                property = "LODESTAR_thenText";
                displayName = "Text";
                tooltip = "The notice, message, order, marker, timer or place. For Run code: the code.";
                typeName = "STRING";
                defaultValue = """""";
            };
            class LODESTAR_thenNumber: Edit {
                property = "LODESTAR_thenNumber";
                displayName = "Number";
                tooltip = "Seconds for a timer or power cut, 0 to 3 for the threat level, metres for a campaign place.";
                typeName = "NUMBER";
                defaultValue = 30;
            };
            class LODESTAR_thenSide: Combo {
                property = "LODESTAR_thenSide";
                displayName = "For";
                tooltip = "";
                typeName = "NUMBER";
                defaultValue = 0;
                class Values {class V0 {name = "The players' side"; value = 0;}; class V1 {name = "BLUFOR"; value = 1;}; class V2 {name = "OPFOR"; value = 2;}; class V3 {name = "Independent"; value = 3;};};
            };
            class LODESTAR_thenDelay: Edit {
                property = "LODESTAR_thenDelay";
                displayName = "Wait first, in seconds";
                tooltip = "";
                typeName = "NUMBER";
                defaultValue = 0;
            };
            class LODESTAR_thenAll: Combo {
                property = "LODESTAR_thenAll";
                displayName = "Happens when";
                tooltip = "";
                typeName = "NUMBER";
                defaultValue = 0;
                class Values {class V0 {name = "Any synced start happened"; value = 0;}; class V1 {name = "All synced starts happened"; value = 1;};};
            };
            class ModuleDescription: ModuleDescription {};
        };
        class ModuleDescription: ModuleDescription {
            description = "Sync this to Hack or When modules. Orders go to synced groups, or to every group with players. Things that appear are hidden until then.";
        };
    };

    // For Zeus. These run on the machine of whoever placed them and open a window there.
    class LODESTAR_ZeusPost: LODESTAR_ModuleBase {
        scopeCurator = 2;
        displayName = "Command post";
        function = "LODESTAR_fnc_zeusModule";
        isGlobal = 1;
        class ModuleDescription: ModuleDescription {
            description = "Sets up a command post here, or changes the one that stands here.";
        };
    };
    class LODESTAR_ZeusCamera: LODESTAR_ZeusPost {
        displayName = "Fixed camera";
        class ModuleDescription: ModuleDescription {
            description = "A camera that command posts and tablets can watch.";
        };
    };

    // The devices as things that stand in the world. Mission makers can place them too.
    class NonStrategic;
    class LODESTAR_PropTablet: NonStrategic {
        scope = 2;
        scopeCurator = 2;
        author = "Axion Interactive";
        displayName = "Lodestar Tablet";
        editorCategory = "EdCat_Things";
        model = "\x\lodestar\addons\main\model\tablet.p3d";
        icon = "iconObject_1x1";
        destrType = "DestructNo";
        cost = 0;
        armor = 500;
        class EventHandlers {init = "_this call LODESTAR_fnc_propInit";};
    };
    class LODESTAR_PropHandheld: LODESTAR_PropTablet {
        displayName = "Lodestar Wrist Terminal";
        model = "\x\lodestar\addons\main\model\handheld.p3d";
    };
    // Lies where someone fell once their body is gone. The game makes these, so it is not in the editor.
    class LODESTAR_PropRecorder: LODESTAR_PropTablet {
        scope = 1;
        scopeCurator = 0;
        displayName = "Lodestar Recorder";
        model = "\x\lodestar\addons\main\model\recorder.p3d";
        class EventHandlers {};
    };
    class LODESTAR_PropSensor: LODESTAR_PropTablet {
        displayName = "Lodestar Motion Sensor";
        model = "\x\lodestar\addons\main\model\sensor.p3d";
        class Attributes {
            class LODESTAR_sensorSide {
                property = "LODESTAR_sensorSide";
                control = "Combo";
                displayName = "Warns";
                tooltip = "The side that hears about enemies near this sensor.";
                expression = "_this setVariable ['%s', _value, true];";
                typeName = "NUMBER";
                defaultValue = "0";
                class Values {
                    class Players {name = "The side of the players"; value = 0;};
                    class West {name = "BLUFOR"; value = 1;};
                    class East {name = "OPFOR"; value = 2;};
                    class Independent {name = "Independent"; value = 3;};
                };
            };
        };
    };
};
