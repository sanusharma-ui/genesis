# Command Center

Run the main scene and walk through transit after repairing A1. The temporary P shortcut has been removed. Your equipment and the cabin air simulation remain active in the bridge.

## First watch

1. Face the entry door from inside the bridge. Aim at the orange breaker and press **E**. The command bus boots on emergency power.
2. At the center table press **E**, then **Enter** to scan. **Q** cycles the six sector reports. Amber sectors have faults.
3. Select a load with **↑ ↓** and adjust by 1 kW with **← →**. **R** restores the committed values. Confirm with **Enter**. One solution is 15, 12 and 10 kW, leaving 3 kW from the 40 kW budget.
4. Inspect the two forward desks for navigation and flight faults. Power allows testing. The propulsion controller remains unavailable.
5. Tune communications on the port side to channel 06 and send the distress call. The antenna drops the relay response.
6. At CCTV select each cached record with **← →** and confirm both. Channels 03 and 04 hold the Engineering and Life Support records. Channels 01 and 02 show the actual cabin and bridge. Only the selected live camera renders, and closing the panel stops the camera.
7. Open the command chair log, use **Space** for playback and confirm authorization. The current slice ends with clearance. Engineering is not built.

Mouse buttons mirror terminal actions. **E** or **Esc** closes an open bridge terminal. The cabinet supplies one spare pack if the player has room. Power, diagnostics and authorization persist on revisits during the current run.

## Power and presentation

The table shows actual supply and proposed allocation. The initial reactor trip leaves 40 kW. A damaged recycler can use at most 15 kW. Below 15 kW oxygen falls, the wrist warns you and prolonged exposure slows movement. Use the mask while restoring power. Over-budget edits leave the committed allocation intact.

Use **V** on the bridge to reduce motion, light dips and low-battery flashing. **B** toggles low graphics, which reduces bridge 3D resolution to 78% per axis and disables the table shadow. HUD resolution stays unchanged. CCTV runs at up to 15 Hz in standard mode or 8 Hz in low mode.

Later rooms can use `bus.command.set_fault` with the reactor, recycler, antenna or thruster fault. After a reactor trip the system falls back to the initial distribution if demand exceeds the emergency budget. Run a fresh flight recovery after repairs. The trajectory indicator uses a gameplay trend. The repair sites themselves are outside Room 02.

## Implementation and verification

The bridge scene owns collision proxies and station transforms. BridgeInterior builds the visible fittings at runtime, so the editor viewport shows the underlying blockout. The procedural glass, indicator shaders and shared hull materials use the Compatibility renderer. The orbit view is illustrative. The recorded captain and relay clips use locally synthesized speech with a radio filter.

Run from the project root using the Godot 4.8 executable.

```powershell
godot --headless --fixed-fps 60 --script res://tests/room_01.gd
godot --headless --fixed-fps 60 --script res://tests/room_01.gd -- --delayed
godot --headless --fixed-fps 60 --script res://tests/bridge_systems.gd
godot --headless --fixed-fps 60 --script res://tests/room_02.gd
godot --headless --fixed-fps 60 --script res://tests/room_02.gd -- --delayed
godot --resolution 1280x720 --disable-vsync --script res://tests/bridge_benchmark.gd -- --low-first
```

Room 02 tests complete the cabin repair, walk to each station with movement input, aim the camera, send key and mouse events and revisit the bridge. The shorter graphical run with `-- --only-bridge --capture` uses a repaired cabin fixture and places the player at the desks for screenshots. The benchmark samples the entry view and surveillance panel separately with VSync disabled. It measures a short run at a fixed viewpoint.
