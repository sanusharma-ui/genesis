# Room 01 · Crew Quarters

Open the project with Godot 4.8 and press F5. The existing main scene is `res://rooms/room_01_crew_quarters.tscn`. Room 01 objectives end inside the short transit corridor. Continue straight into the walkable Command Center blockout in `res://rooms/room_02_command_center.tscn`. The main reactor remains offline.

The bridge uses the same player and inventory. Walk around either side of the chair and diagnostic table to reach the viewport. The Room 01 test walks both aisles, checks the viewport collision and returns to transit. See [Command Center](ROOM_02.md) for the next objectives.

## Controls

| Input | Action |
| --- | --- |
| WASD, mouse or arrow keys | Move and look |
| E | Inspect, collect or close a record |
| Hold E | Operate the highlighted component. Look away or release to cancel |
| F / R | Toggle lamp / consume a spare pack |
| M | Seal or remove the oxygen mask |
| Tab | Raise or lower the wrist computer and inventory |
| T | Equip or stow the insulated driver |
| Esc / left click | Release or capture the mouse |

## Walkthrough for testers

1. Read the crew terminal. Inspect the launch photograph, watch log on the table, note at berth 02 and service drawers. Check the pressure and reactor status again.
2. Open the locker and take each of the four items. A short delay precedes the blackout. The storage tray beside the locker holds the spare pack and the 15 A fuse. Both can be collected early.
3. Use the lamp, mask and wrist computer. The backup terminal, tray and A1 pilot remain available without the lamp. The mask consumes its own bottle only while sealed. Low oxygen slows movement. A mechanical reserve limits pressure loss so a late repair remains possible.
4. At A1 beside the viewport, equip the driver and hold E on TEST. Isolate FEED, disconnect FANS, loosen the orange clamp on F3, extract the cartridge, insert its replacement and secure the clamp. Reset FEED, then FANS. The two switches independently affect lights and air return.
5. Start pressure balancing at the terminal. Close V7 beneath the left side of the window. Monitor the pressure difference. Pull the orange hatch release once the air is safe and walk into transit.

## Implementation

`systems/cabin_bus.gd` owns supply, load, fuse, pressure, oxygen and interlocks. `systems/loadout.gd` owns equipment and consumables. Both advance using seconds. The atmosphere and oxygen saturation curves are simplified gameplay models. `systems/interactions.gd` binds existing colliders and individual layer 2 hit regions, and handles uninterrupted holds. The player ray sees world geometry and interaction regions. The first-person meshes use render layer 2 to avoid casting a shadow into the lamp.

The room controller connects these components to the existing player, junction, trim and hatch. The physical panel, valve, props, display, audio and gloves have separate scripts. No autoload, plugin or network service is needed.

## Regression tests

Run from the project root after importing with Godot 4.8. Replace `godot` with the console executable if needed.

```sh
godot --headless --fixed-fps 60 --script res://tests/room_01.gd
godot --headless --fixed-fps 60 --script res://tests/room_01.gd -- --delayed
```

The test simulates keyboard events, walks between stations, aims the camera programmatically and checks actual ray hits and state changes. The delayed variant advances survival simulation by 320 additional seconds during the blackout. For Windows screenshot QA, replace `--headless` with `--disable-render-loop --windowed --resolution 1100x660` and append `-- --capture` to the first command. Captures go to the Windows temporary directory.

## Art, audio and remaining work

- Existing hull maps, pressure collar, bedding, locker front and sky are retained. The launch photograph is AI-generated. Equipment, hands, wreckage and added fittings use procedural geometry. Production assets still needed include rigged gloves with authored grips and contact animations, detailed mask and tools, a flight suit, torn wiring, and bespoke wear, fabric and damage maps.
- The three PA recordings use the installed Windows speech synthesizer. Other effects are synthesized, including motor, footstep, ventilation and breathing sounds. A listening pass, recorded foley and final voice work remain.
- A first-time human playtest is needed to measure the 5–8 minute target, discoverability and comfort. The automated route checks progression. It skips reading time and searching. Screenshot tests do not measure sustained frame rate.
