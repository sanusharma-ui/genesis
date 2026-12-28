# ORBITAL FAILURE — Room 01: Crew Quarters

## Purpose
The starting room introduces the damaged spacecraft, first-person movement, physical interactions, emergency atmosphere and the first objective: restore emergency power. The player wakes up alone after an unknown incident.

## Room dimensions and layout
Proposed dimensions: 7 m long × 5 m wide × 2.8 m high. Use Godot units of one metre. Keep a clear walking path at least 1.2 m wide where practical.

- North wall: reinforced viewport overlooking dark space and distant debris.
- West wall: two sleeping bunks; the southern bunk is the player spawn.
- East wall: personal computer terminal, equipment locker and storage cabinet.
- Centre: compact table, offset toward the viewport to preserve circulation.
- South wall: mechanical sliding exit door leading to the central corridor.

```text
                 NORTH / SPACE VIEWPORT
+-------------------------------------------+
| Bunk 02       [ reinforced window ]       |
|                            Crew terminal  |
|               Table                       |
| Bunk 01                    Equipment      |
| Player spawn               locker         |
|                            Storage        |
|                                           |
+--------------- EXIT DOOR -----------------+
                    CORRIDOR
```

## Art direction
Realistic industrial spacecraft with restrained cyberpunk accents and psychological tension. Use gunmetal walls (#161C24), worn steel (#46535E), cyan displays (#42D4EB), orange equipment accents (#FF8B32) and red emergency lighting (#D82C38). Avoid excessive neon, luxury furniture and fantasy machinery. Use PBR materials, roughness variation, scratches, exposed wiring, ventilation grilles, modular wall panels and subtle damage. The viewport should remain intact and pressure-sealed.

## Asset and interaction requirements
| Asset | Appearance | Interaction |
|---|---|---|
| Two bunks | Metal frames, worn bedding, reading lights | Wake-up sequence at bunk 01 |
| Viewport | Thick reinforced frame, dark outer space | Look outside |
| Terminal | Wall-mounted display, physical controls | Read emergency status and crew logs |
| Equipment locker | Industrial cabinet with orange markings | Open and collect flashlight, wrist computer and emergency oxygen; spacesuit stored here |
| Storage cabinet | Modular metal drawers | Inspect or open selected drawers |
| Table | Compact fixed metal table | Inspect scattered belongings |
| Exit door | Heavy sliding bulkhead, damaged panel | Operate manual emergency release |
| Environment props | Cables, vents, loose papers, damaged panel | Mostly decorative in initial build |

## Lighting and audio
Emergency state: dim pulsing red lights, flickering terminal, dark corners, occasional sparks, distant alarms, breathing and mechanical vibration. Keep navigation readable and avoid aggressive strobing.

Restored state: soft neutral ceiling lighting, active cyan screens and quieter ventilation. This state can be implemented after the power system exists. For the first prototype, provide a debug toggle.

## Player experience
First-person 3D camera; no visible full character body is required for the initial build. Hands and forearms appear during relevant interactions. Start with a standing controller and add the wake-up animation later. Use collision for walls, furniture and doors. Provide a clear interaction prompt for usable objects.

## Opening sequence
1. Black screen, heartbeat and emergency announcement: “Emergency protocol initiated. Main reactor offline. Atmospheric pressure declining. Crew status unknown.”
2. Vision gradually returns as the protagonist wakes on the bunk.
3. The protagonist gets up; movement control begins.
4. Inspect the room and collect equipment from the locker.
5. Read the terminal to discover the reactor failure.
6. Operate the emergency door release and enter the corridor.

First mission: **Restore emergency power.** Room 01 introduces this mission; the actual reactor repair occurs in Room 03.

## Godot implementation plan
Suggested independent scene: `room_01_crew_quarters.tscn`.

```text
CrewQuarters (Node3D)
├── Architecture (Node3D)
├── Furniture (Node3D)
├── Interactables (Node3D)
│   ├── CrewTerminal
│   ├── EquipmentLocker
│   └── ExitDoor
├── Lighting (Node3D)
├── Audio (Node3D)
├── Effects (Node3D)
└── PlayerSpawn (Marker3D)
```

Build order: greybox dimensions and collision; test player movement; place furniture; add door and locker interactions; add terminal; apply materials and lighting; add audio and damage effects; add first-person hand animations and cinematic opening. Keep the room independent of unfinished station systems by using temporary state flags during prototyping.

## Visual reference brief
Create or collect three consistent references using the same layout and materials:
- `room_01_wide.png`: wide-angle interior from the entrance, showing bunks left, viewport ahead, terminal and lockers right.
- `room_01_player_pov.png`: eye-level view from the protagonist's bunk, with hands visible and red emergency lighting.
- `room_01_cutaway.png`: isometric cutaway showing the full floor plan, furniture placement and exit.

Optional fourth reference: material and prop detail sheet. Store references in `references/rooms/01_crew_quarters/`. Images are visual guides, not exact engineering drawings or ready-to-import 3D assets.

## Initial completion criteria
The player can walk around a correctly scaled room without clipping, recognize the exit and key objects, open the locker, collect equipment, read the terminal and release the door. The room has a coherent industrial sci-fi appearance and readable emergency lighting. Full survival simulation, detailed animations and final art polish are later milestones.

## Open decisions
Dimensions, exact prop placement, final story details, suit design, oxygen balancing and the specific animation system remain provisional. No additional rooms need to be built to complete this first prototype.
