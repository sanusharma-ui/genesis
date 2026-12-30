# Command Center

Run the main scene. Walk through transit after repairing A1 or press **P** in the editor build to jump directly to the bridge. The jump skips the wake animation and freezes the unrepaired cabin air simulation. It leaves the hatch and inventory untouched. Restart for normal progression.

## First watch

1. Face the entry door from inside the bridge. Aim at the orange breaker and press **E**. The command bus boots on emergency power.
2. At the center table press **E**, then **Enter** to scan. **Q** cycles the six sector reports. Amber sectors have faults.
3. Select a load with **↑ ↓** and adjust by 1 kW with **← →**. **R** restores the committed values. Confirm with **Enter**. One solution is 15, 12 and 10 kW, leaving 3 kW from the 40 kW budget.
4. Inspect the two forward desks for navigation and flight faults. Power allows testing. The propulsion controller remains unavailable.
5. Tune communications on the port side to channel 06 and send the distress call. The antenna drops the relay response.
6. At CCTV select each cached record with **← →** and confirm both. No live feed is available.
7. Open the command chair log, use **Space** for playback and confirm authorization. The current slice ends with clearance. Engineering is not built.

Mouse buttons mirror terminal actions. **E** or **Esc** closes an open bridge terminal. The cabinet supplies one spare pack if the player has room. Power, diagnostics and authorization persist on revisits during the current run.

## Implementation and verification

The bridge scene owns collision proxies and station transforms. BridgeInterior builds the visible fittings at runtime, so the editor viewport shows the underlying blockout. The procedural glass, indicator shaders and shared hull materials use the Compatibility renderer. The orbit view is illustrative. The recorded captain and relay clips use locally synthesized speech with a radio filter.

Run from the project root using the Godot 4.8 executable.

```powershell
godot --headless --fixed-fps 60 --script res://tests/room_01.gd
godot --headless --fixed-fps 60 --script res://tests/room_01.gd -- --delayed
godot --headless --fixed-fps 60 --script res://tests/room_01.gd -- --bridge-preview
godot --headless --fixed-fps 60 --script res://tests/room_02.gd
```

Room 01 tests continuous traversal. Room 02 tests move the player to each station, aim the actual camera and send key and mouse events. Use a graphical run with `-- --capture` for a distribution panel screenshot in the temporary directory.
