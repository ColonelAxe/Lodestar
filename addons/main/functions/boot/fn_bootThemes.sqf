#include "..\..\theme.hpp"
// The looks of the start-up sequence. All names and texts on it are here, so they can be changed in one place.
// A new look is one more hashmap in this list; it then shows up in the addon settings by itself.
// Colours are red, green, blue. logo is a square picture, shown in its own colours.
// Sounds are classes from CfgSounds; "" is silence.
private _looks = [
    createHashMapFromArray [
        ["id", "MARINE"],
        ["label", "UNSC Marines"],
        ["owner", "UNITED NATIONS SPACE COMMAND"],
        ["system", "LODESTAR SYSTEM"],
        ["build", "OS BUILD 4.7.2"],
        ["back", [0.031,0.035,0.039]],
        ["line", [0.247,0.282,0.294]],
        ["bright", [HOLO]],
        ["ink", [ICE]],
        ["dim", [ICE_DIM]],
        ["good", [GOOD]],
        ["warn", [GOLD]],
        ["bad", [HOSTILE]],
        ["panel", [RAISED]],
        ["logo", UI(start_logo)],
        // The other big words, and the same words as pictures in the title lettering: [file, width compared to height].
        // Without a picture the words appear as text.
        ["login", "IDENTITY VERIFICATION"],
        ["post", "COMMAND POST VERIFICATION"],
        ["online", "SYSTEM ONLINE"],
        ["pictures", createHashMapFromArray [
            ["owner", [UI(boot_owner), 16]],
            ["system", [UI(boot_system), 16]],
            ["systemLeft", [UI(boot_system_left), 16]],
            ["login", [UI(boot_login), 16]],
            ["post", [UI(boot_post), 16]],
            ["online", [UI(boot_online), 8]]
        ]],
        ["sounds", ["LODESTAR_boot", "LODESTAR_bootOnline", "LODESTAR_bootGranted"]]
    ]
];

// Star Wars: the same screen with the name of the army, its own light colour, and without the words that belong to Halo.
{
    _x params ["_id", "_label", "_owner", "_picture", "_bright"];
    private _look = +(_looks select 0);
    _look set ["id", _id];
    _look set ["label", _label];
    _look set ["owner", _owner];
    _look set ["bright", _bright];
    private _pictures = +(_look get "pictures");
    _pictures set ["owner", [_picture, 16]];
    _look set ["pictures", _pictures];
    // Lines of the checks that read differently here: [normal text, text in this look].
    _look set ["words", createHashMapFromArray [
        ["Loading VISR interface", "Loading helmet display"],
        ["Establishing SATCOM uplink", "Establishing HoloNet uplink"],
        ["Connecting to FLEETCOM", "Connecting to fleet command"]
    ]];
    _looks pushBack _look;
} forEach [
    ["REPUBLIC", "Star Wars: Republic", "GRAND ARMY OF THE REPUBLIC", UI(boot_republic), [0.55,0.72,0.84]],
    ["EMPIRE", "Star Wars: Empire", "IMPERIAL ARMY", UI(boot_empire), [0.80,0.82,0.84]],
    ["REBEL", "Star Wars: Rebels", "REBEL ALLIANCE", UI(boot_rebel), [0.86,0.62,0.42]],
    ["CIS", "Star Wars: Separatists", "SEPARATIST DROID ARMY", UI(boot_cis), [0.62,0.70,0.82]]
];
_looks
