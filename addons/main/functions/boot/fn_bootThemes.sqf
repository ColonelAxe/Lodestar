#include "..\..\theme.hpp"
// The looks of the start-up sequence. All names and texts on it are here, so they can be changed in one place.
// A new look is one more hashmap in this list; it then shows up in the addon settings by itself.
// Colours are red, green, blue. logo is a square picture, shown in its own colours.
// Sounds are classes from CfgSounds; "" is silence.
[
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
]
