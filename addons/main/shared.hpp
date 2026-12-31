// Values the config and the scripts must agree on.
#define DEVICE_IDD 88100
#define SCREEN_MAP 3
#define SCREEN_TITLE 1
#define SCREEN_FOOTER 2
#define SCREEN_EMBLEM 4
#define SCREEN_MESSAGE 5
#define SCREEN_NAME 6
#define SCREEN_NETS 7
#define SCREEN_STATUS 8
// Four edges in the colour of the threat level: plus 0 to 3.
#define SCREEN_EDGE 10
// Per field of a split screen, plus 0 to 3.
#define FIELD_PICTURE 20
#define FIELD_MAP 30
#define FIELD_TEXT 40
#define FIELD_TAG 50
// The start-up on a real screen. Lines and states: plus 0 to 11.
#define BOOT_BACK 60
#define BOOT_LOGO 61
#define BOOT_TITLE 62
#define BOOT_SUB 63
#define BOOT_BAR 64
#define BOOT_LINE 70
#define BOOT_STATE 90

// A post: [id, name, side, objects, screens, notes, created]. sideUnknown means everyone.
#define POST_ID 0
#define POST_NAME 1
#define POST_SIDE 2
#define POST_OBJECTS 3
#define POST_SCREENS 4
#define POST_NOTES 5
#define POST_CREATED 6

// A screen: [object, surface, name, content, map centre, map height in metres, source, table size, table lift].
// The 3D table is a screen without a surface.
#define SCR_OBJECT 0
#define SCR_SURFACE 1
#define SCR_NAME 2
#define SCR_CONTENT 3
#define SCR_CENTRE 4
#define SCR_METRES 5
#define SCR_SOURCE 6
#define SCR_SIZE 7
#define SCR_LIFT 8
// More fields on the same screen: [] or 1 or 3 more, each laid out like the first seven values of a screen.
#define SCR_FIELDS 9
// Middle of a holo table's top, from the middle of the model.
#define SCR_OFFSET 10
#define TABLE_SURFACE -1

// A camera source: [kind, object, label, vision, pose]. Only a PHOTO has a pose: [position ASL, direction, field of view].
// Vision: 0 normal, 1 night, 2 thermal.
#define SRC_KIND 0
#define SRC_OBJECT 1
#define SRC_LABEL 2
#define SRC_VISION 3

// A tracked group: [name, group, vehicle, symbol, status, ready, total, shape]. Shape: picture of its vehicle, or "".
#define TRK_NAME 0
#define TRK_GROUP 1
#define TRK_VEHICLE 2
#define TRK_SYMBOL 3
#define TRK_STATUS 4
#define TRK_READY 5
#define TRK_TOTAL 6
#define TRK_SHAPE 7

// A record: [id, kind, time, author name, author group, data].
#define REC_ID 0
#define REC_KIND 1
#define REC_TIME 2
#define REC_AUTHOR 3
#define REC_GROUP 4
#define REC_DATA 5
// MESSAGE data: [channel, target, text, position or [], sender id, target name]. Channel: ALL, LEADERS,
//   GROUP (target is a group) or PLAYER (target is a player id).
// ORDER data: [target group, target name, task, position, note, state]
// CONTACT data: [type, position, strength, note]
// PING data: [position]
// LINE data: [points, colour, shape]. Shape: line, arrow, area or route (a flight path with numbered points).
// MARKER data: [type, position, colour, label, direction]. Type and colour: ours, or a class of the game.
// TIMER data: [label, seconds, end, group or grpNull for everyone]. On its way to players the end is the seconds left.
// ALERT data: [sensor name, position, what]. Not stored: it fades by itself, like a PING.
// PHOTO data: [place, camera position ASL, direction, field of view, vision, seen, note]. Seen: [[name, across, down, metres], ...],
//   across and down from 0 to 1. A CONTACT can carry one as its fifth value.
// BLACKBOX data: [name, group name, samples, seen, direction of the last shot or -1, time of death]. Seconds count up to 0, the end.
//   Samples: [[second, x, y, direction, health 0 to 10], ...]. Seen: [[second, type, x, y, which enemy], ...].
// A hologram call: [id, caller, post id, "RING" or "LIVE", place ASL, heading, when it started]
#define CALL_ID 0
#define CALL_WHO 1
#define CALL_POST 2
#define CALL_STATE 3
#define CALL_PLACE 4
#define CALL_HEADING 5
#define CALL_SINCE 6
#define CALL_BACK 7
#define CALL_DISTANCE 25
#define ORDER_STATE 5
#define COLOURS ["gold", "blue", "red", "green", "white"]
#define SHAPES ["line", "arrow", "area", "route"]
#define MARKERS ["point", "objective", "rally", "danger", "mines", "medical", "supply", "landing", "observe"]
#define MARKER_NAMES ["Point", "Objective", "Rally", "Danger", "Mines", "Medical", "Supply", "Landing", "Lookout"]

// A campaign, kept on the server between missions: [id, name, side 1 to 4, started, ground, missions, fallen, next, running].
//   Ground: [[world, zones], ...]. Zone: [name, [x, y], radius, state, taken in mission]. State: OURS, CONTESTED or ENEMY.
//   Missions: [[number, title, world, date, minutes, own losses, enemy losses, changes], ...]. Changes: [[zone, state], ...].
//   Fallen: [[name, mission number, place], ...]. Next: [text, world, [x, y]].
#define WAR_ID 0
#define WAR_NAME 1
#define WAR_SIDE 2
#define WAR_STARTED 3
#define WAR_GROUND 4
#define WAR_OPS 5
#define WAR_FALLEN 6
#define WAR_NEXT 7
#define WAR_ON 8
#define OP_MINUTES 4
#define OP_LOSSES 5
#define OP_KILLS 6
#define OP_CHANGES 7
#define MAX_ZONES 60
#define MAX_OPS 40
#define MAX_FALLEN 80
// A recorder waiting in the world: [number, body or box, name, side, who carries it]
#define BOX_ID 0
#define BOX_OBJECT 1
#define BOX_NAME 2
#define BOX_SIDE 3
#define BOX_HOLDER 4
#define MAX_BOXES 20
#define MAX_TAPES 60
#define MAX_SEEN 12
#define MAX_PROPS 40
#define MAX_CAMERAS 20
#define MAX_POSTS 8
#define MAX_SCREENS 12
#define MAX_FEEDS 6
#define MAX_POINTS 150
#define MAX_TEXT 240
#define USE_DISTANCE 6
#define VIEW_DISTANCE 60
#define MAX_LIVE 12
#define TABLE_DISTANCE 15
#define MIN_METRES 100
