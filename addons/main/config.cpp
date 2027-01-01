#include "theme.hpp"
#include "shared.hpp"

class CfgPatches {
    class lodestar_main {
        name = "Lodestar";
        author = "Axion Interactive";
        versionStr = "1.0.0-test.36";
        units[] = {"LODESTAR_ModuleCommandPost", "LODESTAR_ModuleTable", "LODESTAR_ModuleCamera", "LODESTAR_ModuleHack", "LODESTAR_ModuleWhen", "LODESTAR_ModuleThen", "LODESTAR_ZeusPost", "LODESTAR_ZeusCamera", "LODESTAR_PropTablet", "LODESTAR_PropHandheld", "LODESTAR_PropSensor", "LODESTAR_PropRecorder"};
        weapons[] = {"LODESTAR_Tablet", "LODESTAR_Handheld", "LODESTAR_Sensor"};
        requiredVersion = 2.18;
        requiredAddons[] = {"cba_common", "cba_events", "cba_xeh", "cba_settings", "cba_keybinding", "A3_UI_F", "A3_Modules_F", "A3_Weapons_F", "A3_Structures_F"};
    };
};

// Also runs when a saved game is loaded, which brings its old scripts along. The file itself is always the new one.
class Extended_DisplayLoad_EventHandlers {
    class RscDisplayMission {
        lodestar_main = "call compile preprocessFileLineNumbers '\x\lodestar\addons\main\functions\check\versionCheck.sqf'";
    };
};
class Extended_PreInit_EventHandlers {
    class lodestar_main {init = "call LODESTAR_fnc_preInit";};
};
class Extended_PostInit_EventHandlers {
    class lodestar_main {init = "call LODESTAR_fnc_postInit";};
};

class CfgFunctions {
    class LODESTAR {
        class Core {
            file = "\x\lodestar\addons\main\functions\core";
            class preInit {};
            class postInit {};
            class tick {};
            class pref {};
            class setPref {};
            class deviceKind {};
            class isLeader {};
            class keyText {};
            class cleanName {};
            class universe {};
            class modLoaded {};
            class callsign {};
            class toast {};
        };
        class Ui {
            file = "\x\lodestar\addons\main\functions\ui";
            class create {};
            class clear {};
            class panel {};
            class button {};
            class buttonOver {};
            class statusBar {};
            class text {};
            class corners {};
            class list {};
            class fillList {};
            class openDevice {};
            class firstPage {};
            class showPage {};
            class keepPage {};
            class redraw {};
            class goBack {};
            class refreshDevice {};
        };
        class Pages {
            file = "\x\lodestar\addons\main\functions\pages";
            class pageHome {};
            class pageHolocom {};
            class holocomSide {};
            class holocomClick {};
            class holocomTool {};
            class holocomDraw {};
            class pageComms {};
            class pageCameras {};
            class pageReports {};
            class pagePosts {};
            class pageConsole {};
            class pageView {};
            class pageRadio {};
            class pageFlight {};
            class pageQuick {};
            class pageSettings {};
            class pagePhotos {};
            class pageTimers {};
            class pageVehicles {};
            class pageSensors {};
            class pageCampaign {};
            class pageZeus {};
            class pageZeusCamera {};
        };
        class Map {
            file = "\x\lodestar\addons\main\functions\map";
            class updateTracks {};
            class setMapView {};
            class getMapView {};
            class drawMap {};
            class newMap {};
            class roundMap {};
            class roundView {};
            class drawPlaces {};
            class recordDistance {};
            class recordAt {};
            class mapEdit {};
            class markerForm {};
            class inks {};
            class drawShape {};
            class simplify {};
            class colour {};
            class colours {};
            class markers {};
            class markerIcon {};
            class markerName {};
            class vehicleShape {};
            class starWarsShape {};
            class recordInfo {};
            class sources {};
            class takePhoto {};
            class photos {};
            class photoTags {};
            class feed {};
            class feedPose {};
            class feedFrame {};
        };
        class Data {
            file = "\x\lodestar\addons\main\functions\data";
            class send {};
            class submit {};
            class tellSide {};
            class receive {};
            class sync {};
            class canSee {};
            class players {};
            class records {};
            class channelOf {};
            class radios {};
            class radioLine {};
            class radioText {};
            class screenText {};
        };
        class Post {
            file = "\x\lodestar\addons\main\functions\post";
            class modulePost {};
            class moduleTable {};
            class moduleCamera {};
            class createPost {};
            class createCamera {};
            class findSurfaces {};
            class isHoloTable {};
            class holoTableClass {};
            class showVehicles {};
            class listProps {};
            class replaceItem {};
            class canUse {};
            class request {};
            class field {};
            class fieldRects {};
            class announce {};
            class zeusModule {};
            class zeus {};
            class zeusDo {};
            class kit {};
            class removePost {};
            class restoreScreens {};
            class sideOf {};
            class updateScreen {};
            class fitScreen {};
            class screenPart {};
            class tableLines {};
            class fitTable {};
        };
        class Boot {
            file = "\x\lodestar\addons\main\functions\boot";
            class addBootCheck {};
            class bootAgain {};
            class bootChecks {};
            class bootClear {};
            class bootClearance {};
            class bootClock {};
            class bootCue {};
            class bootDone {};
            class bootEnd {};
            class bootFrame {};
            class bootIdentity {};
            class bootNeeded {};
            class bootPostFacts {};
            class bootScreen {};
            class bootSkip {};
            class bootStart {};
            class bootState {};
            class bootText {};
            class bootTheme {};
            class bootThemes {};
            class bootTime {};
            class bootTitle {};
            class fadeIn {};
            class postFrame {};
            class postKey {};
            class postPower {};
            class postRestarted {};
            class reboot {};
            class rebootPost {};
            class startPost {};
        };
        class Item {
            file = "\x\lodestar\addons\main\functions\item";
            class propInit {};
            class putDown {};
            class pickUp {};
            class moveItem {};
            class itemMoved {};
            class propTick {};
        };
        class Pad {
            file = "\x\lodestar\addons\main\functions\pad";
            class pagePad {};
            class wornTick {};
            class wornMeasure {};
            class wornFit {};
        };
        class Tools {
            file = "\x\lodestar\addons\main\functions\tools";
            class threat {};
            class threatLook {};
            class setThreat {};
            class threatTick {};
            class accent {};
            class timers {};
            class timerTick {};
            class clock {};
            class statusLines {};
            class outgoing {};
            class operator {};
            class laserMark {};
            class markLook {};
            class fleet {};
            class vehicleState {};
            class vehicleText {};
            class landingCheck {};
            class setLanding {};
            class landingTick {};
            class landingLines {};
            class landingLook {};
            class drawLanding {};
            class nextLanding {};
        };
        class Call {
            file = "\x\lodestar\addons\main\functions\call";
            class callRequest {};
            class startCall {};
            class callServer {};
            class callAsk {};
            class callAt {};
            class callHolos {};
            class callName {};
            class callMove {};
            class callThere {};
            class callMine {};
            class callTick {};
            class callFrame {};
            class callPose {};
            class callSpot {};
            class callAnswer {};
            class callMan {};
            class callHere {};
        };
        class Check {
            file = "\x\lodestar\addons\main\functions\check";
            class scriptVersion {};
        };
        class Drone {
            file = "\x\lodestar\addons\main\functions\drone";
            class drones {};
            class droneAllowed {};
            class droneSeat {};
            class droneUser {};
            class droneTake {};
            class droneLeave {};
            class droneTick {};
            class droneCreate {};
            class droneArmed {};
            class droneAsk {};
            class droneOrder {};
            class pageDrones {};
        };
        class Kit {
            file = "\x\lodestar\addons\main\functions\kit";
            class moduleHack {};
            class moduleWhen {};
            class moduleThen {};
            class kitAddHack {};
            class kitDo {};
            class kitFire {};
            class kitEvent {};
            class kitTick {};
            class kitRequest {};
            class kitActions {};
            class kitNotice {};
            class kitRecord {};
            class kitSide {};
        };
        class War {
            file = "\x\lodestar\addons\main\functions\war";
            class war {};
            class warStart {};
            class warRequest {};
            class warZone {};
            class warLoss {};
            class warTick {};
            class warSave {};
            class warShare {};
            class warNews {};
            class warPlaces {};
            class warLook {};
            class warCount {};
            class drawWar {};
            class drawWarMap {};
        };
        class Tape {
            file = "\x\lodestar\addons\main\functions\tape";
            class tapeTick {};
            class tapeSample {};
            class tapeKilled {};
            class tapeServer {};
            class tapeDrop {};
            class tapeHome {};
            class tapeRead {};
            class tapeRequest {};
            class tapeActions {};
            class tapeAt {};
            class tapeNow {};
            class drawTape {};
            class drawTapeMap {};
        };
        class Squad {
            file = "\x\lodestar\addons\main\functions\squad";
            class tableAim {};
            class tableOrder {};
            class tableActions {};
            class moveSquad {};
            class squadTick {};
        };
        class Sensor {
            file = "\x\lodestar\addons\main\functions\sensor";
            class addSensor {};
            class sensorTick {};
            class sensorAlert {};
            class sensors {};
            class drawSensors {};
        };
        class Nav {
            file = "\x\lodestar\addons\main\functions\nav";
            class seat {};
            class routes {};
            class routeName {};
            class setRoute {};
            class navigate {};
            class navText {};
            class degrees {};
            class flightData {};
            class flightFrame {};
            class followFrame {};
            class cockpitCreate {};
            class cockpitTick {};
            class cockpitZoom {};
        };
        class Hud {
            file = "\x\lodestar\addons\main\functions\hud";
            class hudCreate {};
            class hudTick {};
            class hudFrame {};
            class layoutMode {};
            class layoutKey {};
            class visr {};
            class goalText {};
            class healthBar {};
            class roundMarks {};
            class weaponLines {};
            class ownHud {};
            class layoutParts {};
            class layout {};
            class partGrid {};
            class moveParts {};
            class layoutEditor {};
            class layoutDraw {};
            class layoutMouse {};
            class layoutSet {};
            class hudWeapon {};
            class health {};
            class hideGameInfo {};
            class drawWorld {};
            class drawTable {};
            class drawHolo {};
            class drawNumbers {};
            class holoClass {};
        };
    };
};

// Lets these through on servers that only allow listed functions.
class CfgRemoteExec {
    class Functions {
        class LODESTAR_fnc_submit {allowedTargets = 2;};
        class LODESTAR_fnc_tapeRequest {allowedTargets = 2;};
        class LODESTAR_fnc_warRequest {allowedTargets = 2;};
        class LODESTAR_fnc_droneOrder {allowedTargets = 2;};
        class LODESTAR_fnc_kitRequest {allowedTargets = 2;};
        class LODESTAR_fnc_kitNotice {allowedTargets = 0;};
        class LODESTAR_fnc_callRequest {allowedTargets = 2;};
        class LODESTAR_fnc_request {allowedTargets = 2;};
        class LODESTAR_fnc_sync {allowedTargets = 2;};
        class LODESTAR_fnc_moveItem {allowedTargets = 2;};
        class LODESTAR_fnc_zeus {allowedTargets = 2;};
        class LODESTAR_fnc_itemMoved {allowedTargets = 0;};
        class LODESTAR_fnc_receive {allowedTargets = 0;};
        class LODESTAR_fnc_reboot {allowedTargets = 0;};
        class LODESTAR_fnc_postRestarted {allowedTargets = 0;};
    };
};

class CfgSounds {
    sounds[] = {};
    class LODESTAR_message {name = "Lodestar message"; sound[] = {"\x\lodestar\addons\main\sounds\message.wav", 1, 1}; titles[] = {};};
    class LODESTAR_order {name = "Lodestar order"; sound[] = {"\x\lodestar\addons\main\sounds\order.wav", 1, 1}; titles[] = {};};
    class LODESTAR_contact {name = "Lodestar contact"; sound[] = {"\x\lodestar\addons\main\sounds\contact.wav", 1, 1}; titles[] = {};};
    class LODESTAR_accept {name = "Lodestar accept"; sound[] = {"\x\lodestar\addons\main\sounds\accept.wav", 1, 1}; titles[] = {};};
    class LODESTAR_threat {name = "Lodestar threat level"; sound[] = {"\x\lodestar\addons\main\sounds\threat.wav", 1, 1}; titles[] = {};};
    class LODESTAR_timer {name = "Lodestar timer"; sound[] = {"\x\lodestar\addons\main\sounds\timer.wav", 1, 1}; titles[] = {};};
    class LODESTAR_sensor {name = "Lodestar motion sensor"; sound[] = {"\x\lodestar\addons\main\sounds\sensor.wav", 1, 1}; titles[] = {};};
    class LODESTAR_call {name = "Lodestar hologram call"; sound[] = {"\x\lodestar\addons\main\sounds\call.wav", 1, 1}; titles[] = {};};
    class LODESTAR_callOn {name = "Lodestar hologram appears"; sound[] = {"\x\lodestar\addons\main\sounds\call_on.wav", 1, 1}; titles[] = {};};
    class LODESTAR_callOff {name = "Lodestar hologram ends"; sound[] = {"\x\lodestar\addons\main\sounds\call_off.wav", 1, 1}; titles[] = {};};
    class LODESTAR_boot {name = "Lodestar start-up"; sound[] = {"\x\lodestar\addons\main\sounds\boot.wav", 1, 1}; titles[] = {};};
    class LODESTAR_bootOnline {name = "Lodestar online"; sound[] = {"\x\lodestar\addons\main\sounds\boot_online.wav", 1, 1}; titles[] = {};};
    class LODESTAR_bootGranted {name = "Lodestar access granted"; sound[] = {"\x\lodestar\addons\main\sounds\boot_granted.wav", 1, 1}; titles[] = {};};
    class LODESTAR_click {name = "Lodestar click"; sound[] = {"\x\lodestar\addons\main\sounds\click.wav", 1, 1}; titles[] = {};};
};

class CfgMissions {
    class Missions {
        class LODESTAR_Demo {briefingName = "Lodestar Demo"; directory = "x\lodestar\addons\main\missions\Lodestar_Demo.Altis";};
        class LODESTAR_Props {briefingName = "Lodestar Prop check"; directory = "x\lodestar\addons\main\missions\Lodestar_Props.Stratis";};
    };
    class MPMissions {
        class LODESTAR_Demo {briefingName = "Lodestar Demo"; directory = "x\lodestar\addons\main\missions\Lodestar_Demo.Altis";};
        class LODESTAR_Props {briefingName = "Lodestar Prop check"; directory = "x\lodestar\addons\main\missions\Lodestar_Props.Stratis";};
    };
};

#include "items.hpp"
#include "modules.hpp"
#include "controls.hpp"
#include "displays.hpp"
