# ORBITAL FAILURE — Game Overview

> No crew. No rescue. Just you and a dying spacecraft.

## 1. Game Target

Build an immersive, single-player, first-person 3D sci-fi survival game in Godot 4.8. The player wakes up alone aboard a severely damaged spacecraft and must restore its critical systems, survive environmental hazards, establish communications and secure a way to safety.

The primary challenge is engineering and survival rather than combat. The spacecraft itself is the central gameplay environment, with six interconnected rooms and an exterior repair area.

## 2. Game Identity

| Attribute | Target |
|---|---|
| Title | ORBITAL FAILURE |
| Engine | Godot 4.8 |
| Genre | Sci-fi survival, engineering simulation, atmospheric thriller |
| Perspective | First-person 3D, visible player hands |
| Mode | Single-player |
| Environment | Damaged spacecraft in deep space |
| Visual style | Realistic industrial sci-fi with restrained cyberpunk aesthetics |
| Initial scope | Six rooms, central corridor and exterior repair area |

## 3. Opening Sequence

The protagonist wakes up in the Crew Quarters following an unknown accident. Emergency lights flicker, alarms sound and an automated announcement reports reactor failure, declining atmospheric pressure and unknown crew status.

The player gains control, collects essential equipment and begins investigating the spacecraft.

**Initial objective:** Restore emergency power.

## 4. Room Overview

### Room 01 — Crew Quarters

- **Purpose:** Starting location, equipment collection and narrative discovery.
- **Environment:** Sleeping pods, scattered belongings, damaged furniture and flickering emergency lights.
- **Equipment:** Flashlight, spacesuit, wrist computer and crew recordings.
- **Objective:** Recover essential equipment and investigate the accident.

### Room 02 — Command Center

- **Purpose:** Central diagnostics, navigation and communications control.
- **Environment:** Panoramic reinforced windows overlooking dark space, damaged terminals and illuminated control panels.
- **Equipment:** Navigation computer, diagnostic terminals, security camera controls and communication console.
- **Objective:** Identify spacecraft failures, restore navigation and establish communications when supporting systems are operational.

### Room 03 — Engineering & Power Core

- **Purpose:** Generate and distribute electrical power.
- **Environment:** Industrial machinery, exposed cables, cooling pipes, electrical sparks and orange warning lights.
- **Equipment:** Reactor, backup batteries, distribution panels, cooling systems and replaceable components.
- **Objective:** Restore power generation and allocate electricity to critical systems.

### Room 04 — Life Support Chamber

- **Purpose:** Maintain a survivable internal atmosphere.
- **Environment:** Oxygen tanks, ventilation ducts, pressure valves and cyan system lighting.
- **Equipment:** Oxygen generation system, carbon dioxide scrubbers, pressure regulators, temperature controls and emergency oxygen reserves.
- **Objective:** Stop atmospheric losses and stabilize oxygen, pressure and temperature.

### Room 05 — Cargo & Maintenance Bay

- **Purpose:** Resource storage, equipment collection and component repair.
- **Environment:** Metal storage crates, tool racks, workbenches and spare mechanical parts.
- **Equipment:** Repair tools, replacement cables, pipes, circuit boards and welding equipment.
- **Objective:** Collect and repair components needed to restore other spacecraft systems.

### Room 06 — EVA & Airlock Chamber

- **Purpose:** Controlled access to the spacecraft exterior.
- **Environment:** Reinforced airlock doors, spacesuit stations and pressure-control equipment.
- **Equipment:** EVA suit, safety tether, external repair tools and airlock controls.
- **Objective:** Perform a spacewalk, repair external hull damage and restore the communication antenna.

## 5. Spacecraft Layout

```text
                [02 Command Center]
                         |
[01 Crew Quarters] ------+------ [04 Life Support]
                         |
[05 Cargo & Maintenance]-+------ [03 Engineering]
                         |
                 [06 EVA / Airlock]
                         |
                  Spacecraft Exterior
```

All six rooms connect through a central corridor. Each room should be developed as an independent, reusable Godot scene.

## 6. Core Gameplay

- First-person exploration with visible hands and physical object interactions.
- Diagnose damaged systems through terminals and environmental clues.
- Collect tools and replacement components.
- Manually repair wires, circuit boards, valves and mechanical equipment.
- Manage oxygen, pressure, temperature, electrical power and suit battery.
- Prioritize limited resources and respond to cascading system failures.
- Perform external repairs and restore communications.

### Interconnected Systems

The reactor supplies electrical power to life support, navigation, communications and other equipment. Damaged systems and limited power create trade-offs. Repairs must produce observable changes in the spacecraft rather than merely completing scripted objectives.

### Player Interface

A wrist-mounted computer displays oxygen, station power, hull integrity, suit battery, warnings and estimated remaining oxygen. Prefer in-world interfaces and physical controls over a permanently visible conventional HUD.

## 7. Visual & Audio Direction

- Realistic metallic surfaces, scratched panels, exposed wiring and damaged machinery.
- Gunmetal and steel interiors with cyan system indicators, orange power lighting and red emergency warnings.
- Dark outer space visible through reinforced windows.
- Atmospheric lighting, electrical sparks and restrained visual effects.
- Machinery hum, alarms, ventilation sounds, breathing and environmental silence during spacewalks.

## 8. Initial Development Scope

Start with the Crew Quarters as a playable vertical slice. Establish first-person movement, hand interactions, lighting, doors and basic equipment pickup before expanding to the other rooms.

Use artificial gravity inside the spacecraft initially. Introduce zero-gravity movement for exterior EVA gameplay later.

The six-room layout, specific repair mechanics and visual direction are proposed design targets, not implemented features. Exact dimensions, story resolution, survival balancing and technical architecture remain open for later design.
