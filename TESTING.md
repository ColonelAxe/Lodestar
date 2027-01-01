# Lodestar, version 1.0.37

Load only CBA_A3 and Lodestar first. Turn off every older version (the old SynapseOS and @SynapseOS_Test): they must not run together with Lodestar.
Turn on Picture in Picture under Options, Video, or the cameras stay dark.

## How to add it as a local mod

1. Close Arma and unpack the zip to your own folder, for example `$HOME\Lodestar`. Don't pick the .zip itself in the launcher.
2. Arma 3 Launcher, Mods, Local mod (or More, Add local mod), and choose the folder `@Lodestar_Test`.
3. Tick Lodestar and CBA_A3. Untick and remove any older Lodestar or SynapseOS entry.
4. Play. The Lodestar home page shows the version at the top right.

## Fastest test: the demo

Main menu, Scenarios, Lodestar Demo. Or host a game and pick Lodestar Demo on Altis.
You start with a tablet, next to a command post, a 3D table, a drone, a patrol and a vehicle.

| Key | Does |
|---|---|
| Shift+K | Open your device (Escape closes it) |
| Shift+J | Open the wrist terminal, also when you carry a tablet |
| Ctrl+K | Walking display on or off |
| Alt+K | Accept the newest order. At a command post: answer a hologram call |
| Ctrl+Shift+K | Open chat, or reply to the newest message |
| Ctrl+Alt+K | Range of the visor's map: 100, 250, 500 or 1000 m |
| Ctrl+Shift+M | Quick map: draw and place markers |
| Ctrl+Shift+L | Change the HUD layout |
| Ctrl+Shift+T | Mark the enemy you aim at |
| Ctrl+Shift+G | At a 3D table: choose the squad you point at, then send it where you point |
| Ctrl+Shift+D | While you control a drone: from flying to its guns, and back. Shift+K lets go |
| Ctrl+Shift+H | Pilot: landing zone where you look, again to end it |
| Shift+Alt+K | Cockpit screen on or off |
| Ctrl+Page Up, Ctrl+Page Down | Cockpit screen closer or farther |
| Ctrl+End, Ctrl+Home | Next or previous point of the flight path |

Change them under Options, Controls, Configure Addons.

## New in version 1.0.37: version numbers

Builds are now called version 1.0.37, 1.0.38 and so on, no longer "test 37". The last number is the same count as before, so version 1.0.36 and test 36 are the same build. Nothing else changed.

## New in version 1.0.36: Star Wars map symbols

LAAT/i, LAAT/C, LAS and the Nu and Rho shuttles are redrawn after screenshots from above, and about thirty vehicles now have a symbol of their own. Put some down with Zeus and compare them with Holocom. Any that are still off: a screenshot straight from above with the nose up helps most.

## From tests 34 and 35: Star Wars mods

Works with 3AS and Legion Studios, and with a unit's own mod that is built on them. Lodestar switches to Star Wars by itself when it finds one of them, also with OPTRE loaded. With OPTRE alone everything stays UNSC. Load CBA_A3, OPTRE, 3AS with the mods it asks for and/or Legion Studios Core, start Lodestar Demo fresh and check:

1. Vehicles of those mods stand in rows south-east of the command post. In Holocom each has a symbol of its own: gunship, walkers, speeder bike, hover tank, fighters, shuttle and more. A vehicle Lodestar doesn't know gets the normal symbol for its kind.
2. The start-up shows a Star Wars army. Which one goes by your uniform: Empire, Rebels, Separatists, and Republic for everything else. Choose one yourself, or fill in the name of your unit, under Addon Options, Lodestar, Start-up sequence.
3. The 3D table shows their vehicles as small blue holograms.
4. If one of the mods has a holo table, the demo uses it for the 3D terrain. Otherwise OPTRE's, and without OPTRE two camping tables.
5. Scenarios, Lodestar Prop check: their screens, consoles and holo tables stand in rows with their class names.

The .rpt has lines with "[Lodestar] vehicle" and "[Lodestar] prop". Send it if a symbol is wrong or a screen stays empty.

## From version 1.0.33: OPTRE's smartboard

The title at the top and the line at the bottom are now complete, on the loose smartboard and on the one in OPTRE's bunkers. Try Shared map, Radio nets and a split screen. The .rpt has a line "[Lodestar] ... is built with parts" for every screen: we need it if another prop cuts off the picture.

## From version 1.0.32: command post screens

1. Command post, Radio nets or Standby on any screen: no small map in the top left corner any more.
2. The same on the laptop: the text at the bottom right must read "Your radios" in full. The laptop's model cuts off the right side of a picture, so everything now stays in the part you can see.

## New in version 1.0.31: the wrist terminal sits on the wrist

1. Look at yourself from outside, with the rifle lowered and while aiming. The terminal should lie on the forearm just behind the glove, in line with the arm. For the first few seconds of a mission it measures the arm: stand still.
2. Still a little off? Options, Addon Options, Lodestar, Wrist terminal: along the arm, across it, off the arm, turn and size. Every change shows at once.
3. The round map no longer shows the game's legend and grid numbers. Your grid is still beside it.

## New in version 1.0.30: the demo is on Altis

The command post stands on the west side of the Almyra salt flat: level ground, with no buildings or trees within 250 m. Everything moved along, and the clock starts at 18:00 for softer light. The 3D table shows 2.5 km, so the hills in the north-west are on it.

Look at: does anything stand in a screen or in the 3D table? Is the light good on the screens? Do the patrol, the drones, the targets, the enemies by the sensor and the flight path work as before?

## New in version 1.0.29: the wrist terminal

It replaces the handheld. The item keeps its class name LODESTAR_Handheld, so missions and saved loadouts keep working.

1. In the demo you carry both a tablet and a wrist terminal. Look at yourself from outside (Num Enter): it sits on your left forearm, screen away from the arm, text running to the hand.
2. Walk, run, kneel, lie down and raise your rifle: it stays on the arm.
3. Shift+J opens it: map that follows you, your order, the newest message, your squad and five apps. The squares at the top right open all apps, the house on the casing goes back to the start page.
4. Give yourself an order from the tablet and accept it on the wrist terminal.
5. Wrong place or turn? Options, Addon Options, Lodestar, Wrist terminal: turn, move and size. Every change shows at once. Tell us the numbers that look right. The .rpt has a line "[Lodestar] Wrist terminal fits at".
6. All apps, Put down: it stands on its straps where you look.

Look at: is it on the outside of the arm, does it sink into sleeves or armour, does it get in the way of aiming in first person?

## New in version 1.0.29: Lodestar in the ACE Arsenal

Only with ACE loaded. Open the ACE Arsenal, choose your uniform, vest or backpack on the left, then the Lodestar logo in the row of buttons on the right. It lists the tablet, the wrist terminal and the motion sensor. They are no longer under Misc. Items.

## New in version 1.0.29: the full start-up is back

The first time you open the device in a mission: logo, checks and your identity, about 5 seconds, now with the Lodestar logo where the UNSC logo was. The command post does the same when you come within 25 metres. Space, Enter or Skip ends it. Settings, Map and flight, Restart Lodestar plays it again. Length, identity screen and sounds: Addon Options, Lodestar, Start-up sequence.

## New in version 1.0.28: pages like a tablet app

Start the demo again from Scenarios. Don't use Resume or a saved game.

1. Settings now has switches, and buttons light up when you point at them.
2. Go through the pages on the tablet and on the wrist terminal. Everything should stay inside the lit part of the screen, also at another interface size (Options, Video, Interface size).

Look at: does anything pass the edge of the screen? Is any text cut off? Is the logo sharp?

## New in version 1.0.28: hologram calls to any player

1. With two players: Comms, pick the other player's name, Hologram call. It rings for them; Alt+K or the action menu answers.
2. Each of you now sees the other as a hologram, standing next to you, that turns and steps along. Walk on and stop: it comes along.
3. Hang up: Comms, or the action menu. Speak over your radio. You both need a tablet or wrist terminal and must be on the same side.
4. Alone, in the demo: Raven 1-3 calls the command post after a minute. The whole figure should now be blue light, from head to toe. It carries no helmet, vest or weapon: Arma can't colour those.
5. Comms, My position: the message now has a button "Show grid ... on the map". It opens Holocom on that grid with a ring around it. Try it with Full map on and off.

Always start a mission again after an update. A saved game (Resume, Continue) keeps the old scripts. Lodestar now warns you when that happens, or when two copies are loaded, and the demo no longer makes saved games.
Look at: is the whole figure blue, does it stand still and natural, does it face you?

## New in version 1.0.27: realistic equipment

The look only. Nothing works differently, except that the keys on the casing are real.

1. Open the tablet. The frame is now a rugged tablet: moulded housing, rubber corners, glass let into the front. The three keys on the right work: power closes it, the house goes to all apps, the arrow goes back.
2. Put the tablet down (Home, Put down) and walk around it. Look at the stand, the battery door, the type plate and the port cover. Also put down a motion sensor (Sensors page) and find a recorder.
3. Look at a command post screen, the round map and a message on the walking display.

Look at: is anything black, inside out, too shiny or too dull? Do the surfaces look right in full sun and at night? Does any text run out of its button?

## New in version 1.0.26: fly drones and use their guns

1. Home, Drones. The demo has three: Wisp 3 (high in the air, missiles), Wisp 4 (armed ground drone east of the command post) and Wisp 5 (small quadcopter, camera only).
2. Pick Wisp 4, press Use its guns. You look through its sight: aim with the mouse, shoot with your normal keys. Three targets stand about 55 m in front of it.
3. Ctrl+Shift+D: now you drive it. Again: back to the guns. Shift+K: back in your own body, with the tablet open.
4. Pick Wisp 5, press Fly it, and fly it with your helicopter keys.
5. Click the map and press Send here: the drone goes there by itself. Height and Come to me work too. A plane circles around the place.
6. With two players: one flies, the other has the guns. The page shows who.

Your own body stays where it is and can be shot; the strip at the bottom warns you. You don't need the game's own UAV terminal.
Setting: Take control of drones (nobody, group leaders, everyone with a device).
Look at: does the view change, do the guns fire, do you always get your own body back?

## New in version 1.0.25: where the recorder goes

Take a recorder from the body: a notice and the visor name the nearest command post, how far it is and the grid. Once it is read, the notice says where to play it.

## New in version 1.0.24: the mission maker kit

1. Demo: a data terminal stands about 13 m south-east of the command post. Walk up and hold the action "Hack the enemy terminal" for six seconds.
2. You get a notice, a marker "Enemy depot" on Holocom and a timer "Reinforcements" of one minute.
3. Editor: Modules, Lodestar has When: hacked, When: something happens and Then: do this. Sync a laptop to When: hacked and that to a Then with a notice. Play and hack it.
4. Try Synced things appear: a group you sync is gone at the start and stands there after the hack.

MISSIONS.md lists every start and everything that can happen, with an example.
Look at: is the action easy to find, are the modules clear without reading the guide?

## New in version 1.0.23: a campaign that remembers

1. Home, Campaign: give it a name and press Start campaign. (Home now has 15 tiles; Quick map and HUD layout are new there. Command post is called Posts.)
2. Places: pick a town and press Enemy. A red ring shows it on Holocom and on the holo table.
3. Type what comes next and press Make this what's next. Everyone gets a notice.
4. Stand in that town for a minute without enemies: it becomes ours.
5. Missions shows losses, enemies down and places that changed hands. Fallen lists players by name.
6. Wait a minute, stop the mission and start it again, or another one on the same map: it is all still there, and a notice says what's next.

It is kept in the Arma profile of whoever hosts, or of the dedicated server. Leave this mission out undoes everything of the current mission. End this campaign stops it; it can be continued later.
Mission makers: `[west, "Hill 12", [2300, 2300], 100, "ENEMY"] call LODESTAR_fnc_warZone` on the server. States: OURS, CONTESTED, ENEMY or "" to remove.

## New in version 1.0.22: the black box

1. Start the demo and wait about two minutes. A soldier of Raven 1-4 watches the two enemies, walks back and falls about 40 m south-west of the command post. An orange diamond on Holocom shows where.
2. Walk to the body and choose Take the recorder. If the body is gone, an orange box lies there.
3. Bring it to the command post. It is read by itself: a notice says Black box of ...
4. Reports, Black box: how long, first hit, where the last shot came from, what they saw. Play on the holo table (stand at the command post) or Play on the map.
5. On the table a gold line shows the route, red markers appear when an enemy was seen, and it ends with "fell here". It plays again until you press Stop.

Settings: Black box recorders (off, players, players and AI), length (1 to 5 minutes), recorders on the map.
Look at: does the action appear on the body, does the orange box look right, is the route easy to follow on your table?

## New in version 1.0.21: squads from the 3D table

1. In the demo, stand at the holo table and look at Raven 1-3 on it. A gold ring appears around it.
2. Press Ctrl+Shift+G, or choose Command Raven 1-3 in the action menu.
3. Look at a hill on the table: a gold ring and "Move to" with grid and distance. Press Ctrl+Shift+G again. The squad goes there and a gold line shows the way.
4. The action menu also has Attack here, Defend here, Stop where they are and Choose another squad. With an enemy on the table, point at it to attack.
5. When they arrive you hear Order done. A squad with players gets a normal order and is not moved.

Setting: Command squads from the 3D table (nobody, group leaders, everyone at the command post).
Look at: is the ring where you look, and is pointing easy enough on a small table?

## New in version 1.0.20: hologram calls

1. Alone: start the demo and stay near the holo table. After one minute the leader of Raven 1-3 calls. It rings; press Alt+K, or use the action Answer hologram call on the laptop or table.
2. A blue figure builds up beside the holo table. It turns, kneels and walks in place like the real leader. Raven calls again every five minutes.
3. With two players: walk more than 25 m away, Home, Posts, Call. Someone at the post answers. Voice goes over your radio.
4. Either side can hang up: End hologram call at the post, or Hang up on the page. It also ends when the caller is down or nobody is near the hologram.
5. Look at: is the whole figure blue (helmet and vest may keep their colours), does it move smoothly, does it stand on the floor? The .rpt has a line "[Lodestar] Hologram call".

Mission makers: `[unit, 0] call LODESTAR_fnc_startCall` on the server lets any unit, also AI, call command post number 0.

## Check these first, they are the least certain

1. The two tripod screens show a dark blue live map.
2. The table on the right shows the terrain in 3D, with units above it.
3. Open command post at the laptop. Put the drone on a screen: a live picture appears.
4. Move and zoom this map, then Show this view. The real screen follows.

## Chat, Back, callsign and radio

1. Home shows the version at the top right. It must say Version 1.0.37.
2. Comms: type a line and press Send. It must appear on the right. If something is refused, a hint says why.
3. Holocom: draw a line and place a marker, close the device, open the normal map (M). Both must be there.
4. Back, top left, returns to the page you came from. The chat you were reading and the map position are kept.
5. Settings, Callsign and keys: set your callsign and, as leader, the group's.
6. With TFAR or ACRE: your channels show beside the tracker, on the Radio page, and on a command post screen when you choose Radio nets. On that screen everyone sees their own radios.

## New in version 1.0.19: six features

1. **Threat level.** Open command post, the row at the top: Normal, Raised, High, Critical. Tablets, visors and the big screens of your side change colour. A camera that fills a whole screen covers the edge.
2. **Timers.** Home, Timers. Type or press a name, choose everyone or your group, press a time. Group leaders and people at the command post can start one. It counts on the visor and the big screens too.
3. **Marking.** Aim at an enemy and press Ctrl+Shift+T. It works through a gun sight or a drone too. In the demo an enemy car and two soldiers stand about 200 metres south-west; they don't fight. No enemy there: a spot that fades. The same enemy again: the mark moves.
4. **Vehicles.** Home, Vehicles: fuel, hull, ammo and broken parts. Also as Vehicle status on a big screen.
5. **Motion sensors.** You start with two. Home, Sensors, Place one where I look. The demo has one at the walking enemies: it warns after a while. Range: Addon Options, Lodestar. In Eden and Zeus: Lodestar Motion Sensor, under Things.
6. **Landing.** Flight page: click the map, then Land here. Or look at the ground and press Ctrl+Shift+H while you fly. A ring on the ground is green, yellow or red. Next zone steps through shared Landing markers.

For missions, on the server: `[west, 2] call LODESTAR_fnc_setThreat;` sets the threat level (0 to 3).

## From version 1.0.16: Zeus, the tablet as an object, and photos

1. Tablet: open it, All apps, Put down. It stands where you look: on a table, a crate or the ground. Check that it stands upright, isn't see-through and its screen faces you. Others walk up, scroll, Use Lodestar Tablet. Pick up puts it back in the bag. In Eden and Zeus it is under Things.
2. Zeus: in the demo press Y. Modules, Lodestar, Command post: a window opens. New equipment sets up a table, laptop, screens and a 3D table. What stands here uses the props within 10 metres. Place the module again beside a command post to rename or remove it.
3. Zeus: Modules, Lodestar, Fixed camera: height, direction and tilt.
4. Photo: Ctrl+Shift+P. Then Photos: add a line and send it, or send it as a contact report. Reports has See the photo. A command post screen can show it too: it is in the list after the cameras.
5. A photo is the view from where it was taken, with the names of what stood there. The game can't send real pictures between players, so things that moved since are not where the names are. It needs Picture in Picture in the video options.

## From version 1.0.15: a quiet HUD that works beside OPTRE's VISR

1. New standard: only the small map, radio channels, messages and the way to your order. Arma's own weapon panel stays. Flying keeps speed, height, compass and the cockpit map.
2. With OPTRE's VISR on, the small map goes too, and the rest stands clear of the VISR. Settings, OPTRE's VISR says whether Lodestar sees it. If it says Not seen while the VISR is on, set the switch to In use, and send the .rpt file: it has lines with "[Lodestar] VISR".
3. More on screen: Ctrl+Shift+L, click a part, Show. There is a health bar, compass, weapon with a mark for each round, grenades and the squad list. With and without the VISR are two separate layouts.
4. Style button there: thin lines (new, standard) or the earlier panels.
5. Ctrl+K hides everything of Lodestar in your view: HUD, cockpit map, notices and floating names. Orders and messages stay on the device.

## From version 1.0.14: fixes from the Pelican screenshots

1. The round maps are round: the middle of the map no longer lies over the ring.
2. Your own crew no longer clutters the arrow in the middle of the map. Other vehicles show as one mark.
3. Speed, height and compass stay hidden in aircraft with a display of their own, such as OPTRE's Pelican. Show them again: Ctrl+Shift+L while flying it, click the part, Show.
4. HUD layout: names stand beside the boxes, so they cover nothing. The squad list moves aside for Arma's radar panel.

## From version 1.0.13: arrange the visor yourself

1. Ctrl+Shift+L, or Settings, Change the HUD layout: every part of the visor gets a box. Drag it, pull its corner or turn the mouse wheel to resize it, or hide it. Reset puts a part or the whole layout back.
2. On foot, in a vehicle and flying each have their own layout. They are kept for every mission. All three can be changed while you stand on the ground.
3. The buttons can be moved out of the way: drag the words HUD layout.
4. The small maps are round, on foot and in the cockpit. Check that the map has no seams and names are not cut.
5. Flying: speed and height are plain text at the far left, the radio too. The lines in the middle are gone, so the aircraft's own display, such as OPTRE's, stays free.

## From version 1.0.12: a cockpit map you can edit

1. The cockpit screen is smaller and always a standard Arma map. 
2. Ctrl+Shift+M opens the quick map in the corner, on foot too, and gives it the mouse. Same key, Escape or Done closes it. You can't steer while it is open, so level out first, or use auto-hover in a helicopter.
3. The same moves work on the quick map, Holocom and the Flight page: hold Ctrl and drag to draw, double click to place a marker or change one, drag a marker to move it, Delete to remove what is under the mouse.
4. The buttons above the quick map do the same without keys. Path: click the points, double click the last one.
5. Units on top of each other share one symbol, such as Raven 1-3 +4. Zoom in to split them.
6. Taking the controls of an aircraft picks up the newest flight path by itself.
7. Place names on the dark Holocom map are now light. The game's own black ones stay under them.

## From version 1.0.11: flying, and the two map looks

1. Visor: the tracker at the bottom left is now a real Arma map that follows you, north up.
2. Holocom: Arma map / Holo map, at the top, switches the look. Units, markers and drawings stay on it. The visor's map always keeps the Arma look.
3. Get in the small helicopter south of the command post as pilot. Speed and height show at the left, and the cockpit screen at the bottom right.
4. Press Shift+K: in an aircraft the Flight page opens. Press Next path to follow the path of the demo. The cockpit screen, the compass and the view point to the next point. It goes on by itself when you come close.
5. Draw your own: Flight page, Draw path. Hold the left button and draw, or click points and press Share. Everyone on your side can follow it.
6. Click on the Flight map to measure the distance and direction to a place.
7. Driver, gunner and commander of a ground vehicle also get the cockpit screen. Passengers don't.

## From version 1.0.10, not checked yet

1. Comms: press a message with a grid. Holocom opens on that spot with a gold ring.
2. Holocom, Draw: hold the left button and draw. It is shared when you let go. Remove my last line takes it back.
3. Command post: 3D table comes first, with 3D map on and Off. Pick a screen, choose 1, 2 or 4 under Fields on this screen, press a field and choose what it shows. Show numbers floats each number over the real screen for a few seconds.
4. Holo table: the terrain lies on the glass, vehicles stand apart.
5. Visor: health under the compass, weapon and ammo at the top right on foot. In a vehicle the game's own panel comes back. Switches are in Settings, Visor.
6. TFAR switches itself off in singleplayer; its channels only show in multiplayer.

## OPTRE screens and holograms

1. Load CBA_A3, OPTRE and Lodestar. In Lodestar Demo the 3D table is now OPTRE's holo table, with a Smartboard behind it.
2. Vehicles stand on the table as small holograms: OPTRE's own holo models (Pelican, Falcon, Hornet, Warthog, Scorpion, Longsword and more), or the vehicle's own model in blue. Crewed vehicles only. Switch them off under Settings, Vehicle holograms.
3. Scenarios, Lodestar Prop check: the OPTRE props that can hold a picture or terrain stand in rows, each with its class name above it.
4. Picture on the wrong part: open that command post, pick the screen, Try another part. Holo tables: Bigger, Smaller, Higher and Lower fit the terrain to the table.
5. Send me the newest .rpt.

In your own missions: sync an OPTRE console, screen or holo table to the Command post module. Holo tables need no table module.

## Then

5. Shift+K, Holocom. Marker: pick one from the menu, a colour and a text, click the map, Place. Click a marker on the map to edit or remove it.
6. Draw: line, arrow or area. Then press M: markers, lines, orders and contacts are on the normal map too. Put a marker on the normal map: it shows in Holocom.
   Full map gives the map the whole screen. With OPTRE loaded, its vehicles stand south-east of you, each with its own symbol.
   Comms: groups and people on the left, one-press replies below. My position adds a grid you can click. Reports: mark the order as done.
7. The walking display shows compass, tracker, squad and the order marker.
8. With a second player: messages, orders and screens arrive on their side. A late joiner sees them too.

## Your own missions

- Modules, Lodestar: Command post, 3D command table, Fixed camera.
- Sync the command post to a laptop and screens. Put the table module on top of a table and sync it to that table.
- Fixed camera: place, raise and turn the module itself; it films from there.
- Tablet and wrist terminal are in the Arsenal. Server options are under Configure Addons, Lodestar.
- Hacking, timers, orders, win or lose and more without scripting: MISSIONS.md.
- Without modules: see init.sqf in the demo mission.

## If something fails

Send a screenshot and the newest .rpt file from %LOCALAPPDATA%\Arma 3. Lines from this mod start with [Lodestar].
