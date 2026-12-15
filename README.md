# Arma-3-Overthrow-mods

## Virtual Garage and server stats

Mission scripts by **MASTER246C**. The Overthrow modules come from the August 30, 2026 Overthrow CE Tanoa mission build. The repository name mentions Antistasi, but these scripts have not been tested with Antistasi.

| Package | What it does |
| --- | --- |
| [Virtual Garage](Overthrow/VirtualGarage/) | Store and retrieve vehicles, manage RP groups and shared garages, and return idle vehicles to storage. Includes boat and dock support. |
| [Overthrow Performance](Overthrow/scripts/M246_Performance/) | Show server and headless client FPS, averages, AI counts and uptime on the map. Also transfers eligible AI groups to HC1. |
| [Generic Performance Monitor](Generic/) | Display server and HC1 stats without the Overthrow AI manager. Choose this for monitoring alone. |
| [Required Mods](Overthrow/scripts/M246_RequiredMods/) | Optional player-side check for the four ComHub requirements. Missing mods end the local mission. |
| [Overthrow Fixes](Overthrow/scripts/M246_OverthrowFixes/) | Headless client notification guard and optional MARTA map-symbol helper. |
| [CE source archive](Overthrow/archive/CE-v2.7.0.0/) | Five inactive addon edits with upstream credit, license and review notes. Keep these outside the mission. |

These are mission scripts. Install one performance monitor at a time. The garage can be installed separately.

## Install in an Overthrow CE mission

Back up the mission and server profile, including the .vars.Arma3Profile file that holds garage data. Work in an unpacked mission copy. Preserve the folder names and capitalization.

### Virtual Garage

1. Copy [VirtualGarage](Overthrow/VirtualGarage/) to the mission root.
2. Add this at the top level of description.ext.

```cpp
#include "VirtualGarage\ui.hpp"
```

3. If the mission uses a remote execution allowlist, merge the ten entries in the [garage instructions](Overthrow/VirtualGarage/README.md#add-to-another-mission) into the existing Functions class.
4. Add this line once to the mission's init.sqf.

```sqf
[] execVM "VirtualGarage\init.sqf";
```

### Overthrow Performance

1. Copy [M246_Performance](Overthrow/scripts/M246_Performance/) under the mission's scripts folder.
2. If the mission uses a remote execution allowlist, merge these entries into CfgRemoteExec > Functions. Keep the mission's existing policy.

```cpp
class M246_Performance_fnc_receiveSample { allowedTargets = 2; jip = 0; };
class M246_Performance_fnc_prepareAmbientCivilianLocality { allowedTargets = 1; jip = 0; };
```

3. Add this line once to the mission's init.sqf. This starts the map panel, sampling and headless client manager.

```sqf
[] execVM "scripts\M246_Performance\init.sqf";
```

**Optional campaign settings** — The original Tanoa build also ran [server_load_limits.sqf](Overthrow/scripts/M246_Performance/server_load_limits.sqf) before the performance bootstrap. It sets civilian and vehicle spawn fractions to 0.02 and spawn distance to 1000, and disables BloodLust effects on machines without a player interface. Leave it out to retain your existing settings.

### Check a test mission

Repack and load the copy. Open the map and check that the server row updates. With HC1 connected, check its row and AI counts. At a garage, store and retrieve an empty vehicle you own. Check cargo and fuel, then store it again and confirm it survives a mission restart. Check the server and client RPT logs for missing files or blocked remote calls.

For the standalone stats panel, follow the [generic installation guide](Generic/README.md). Use the Generic directory as the package root.
