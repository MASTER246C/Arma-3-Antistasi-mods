# Virtual Garage by master246c

Reusable, mission-local virtual vehicle storage for Arma 3 multiplayer missions.

The default facility lists cover Overthrow CE's Altis, Malden, Tanoa, and Livonia
missions. They include the base-game airport terminals and sections, control towers,
hangars, Overthrow-built helipads, industrial garages, fuel pumps, wooden and concrete
piers, quays, and navigation-pier pieces used across those maps. Workshop terrain
assets can be added without changing the module code by extending the class arrays in
`config.sqf`.

## Behavior

| Access point | Store | Retrieve |
| --- | --- | --- |
| Hangar | Planes, helicopters, cars, trucks, boats | Planes, helicopters, cars, trucks |
| Helipad, including Overthrow-built helipads | Planes, helicopters, cars, trucks, boats | Planes, helicopters, cars, trucks |
| Airport terminal or control tower | Planes, helicopters, cars, trucks, boats | Planes, helicopters, cars, trucks |
| Large garage | Planes, helicopters, cars, trucks, boats | Cars, trucks |
| Gas station | Planes, helicopters, cars, trucks, boats | Cars, trucks |
| Dock, pier, or quay | Planes, helicopters, cars, trucks, boats | Boats, cars, trucks |

Storage has two scopes:

- **Personal Garage** is keyed by Steam UID and holds 60 vehicles by default.
- **Group Garage** is shared by an RP group and holds 120 vehicles by default.

There is no public or server-wide vehicle pool. A vehicle owned by another Overthrow player or RP group cannot be stored.

The garage preserves:

- overall damage and individual hit-point damage;
- fuel and ACE fuel cargo;
- weapon, magazine, item, and backpack cargo;
- textures, pylon loadouts, and weapon ammo state;
- Overthrow custom name, lock state, ownership, and attached-weapon state.

The retrieval list displays overall damage, worst damaged component, fuel, and storage time before the vehicle is placed.

## Player controls

Approach a configured hangar, helipad, airport building, large garage, fuel pump, dock, pier, or quay and use the action menu:

- **Open Virtual Garage** opens the compatible vehicle list.
- **Store Nearby Vehicle** selects the nearest eligible empty vehicle to the player and asks for confirmation.

During retrieval placement:

- aim at the desired ground position, or clear water when retrieving a boat;
- press `Q` / `E` to rotate by five degrees;
- left-click, `Space`, or `Enter` to confirm;
- right-click or `Esc` to cancel.

Both the client preview and the server validate range, terrain or water, buildings, other vehicles, trees, and rocks. Boats must be placed on water from a dock; other vehicles cannot be placed on water. The server repeats all ownership and placement checks before creating the real vehicle.

The storage confirmation lets an owner choose the personal garage or donate the vehicle to the group garage. Group vehicles remain group-owned when retrieved and automatically return to that group garage.

## RP groups

Use the player's **Open RP Groups** action to create or join a persistent RP group.

- The creator is the **Leader** and manages membership.
- A **Member** has shared-garage access.
- A **Recruit** belongs to the RP group for roleplay purposes but has no shared-garage access until promoted.
- A leader can promote recruits, demote members, remove people, or disband the group.
- Joining is open and initially assigns the recruit role.

RP groups do not use Arma engine groups. They do not join players into squads, change their locations or map visibility, alter radio channels, or affect player-controlled AI and high command.

If a group is disbanded, its stored and active vehicles transfer to the leader's personal garage rather than being deleted.

## Ownership and automatic return

The first human player to enter an otherwise unowned supported vehicle becomes its personal owner. Existing Overthrow vehicle ownership is respected.

An owned vehicle that remains empty, stopped, and switched off for 30 minutes automatically returns with its current state to its personal or group garage. Player or AI crew, movement, or a running engine resets the inactivity timer. The timer and scan interval are configurable.

## Add to another mission

1. Copy the entire `VirtualGarage` folder into the mission root.
2. Add this top-level include to `description.ext`:

   ```cpp
   #include "VirtualGarage\ui.hpp"
   ```

3. Merge these function entries into `CfgRemoteExec > Functions` if the mission defines a whitelist:

   ```cpp
   class M246_VG_fnc_serverRequestList { allowedTargets = 2; jip = 0; };
   class M246_VG_fnc_serverStore       { allowedTargets = 2; jip = 0; };
   class M246_VG_fnc_serverRetrieve    { allowedTargets = 2; jip = 0; };
   class M246_VG_fnc_serverRequestGroups { allowedTargets = 2; jip = 0; };
   class M246_VG_fnc_serverGroupAction   { allowedTargets = 2; jip = 0; };
   class M246_VG_fnc_serverVehicleEntered { allowedTargets = 2; jip = 0; };
   class M246_VG_fnc_clientReceiveList { allowedTargets = 1; jip = 0; };
   class M246_VG_fnc_clientNotify      { allowedTargets = 1; jip = 0; };
   class M246_VG_fnc_clientRetrieved   { allowedTargets = 1; jip = 0; };
   class M246_VG_fnc_clientReceiveGroups { allowedTargets = 1; jip = 0; };
   ```

4. Add this line to the mission's `init.sqf`:

   ```sqf
   [] execVM "VirtualGarage\init.sqf";
   ```

5. Repack the mission PBO and restart or reload the mission.

## Configuration

Edit `config.sqf` to change:

- interaction, search, scanning, and placement distances, including larger dock-specific distances;
- per-player vehicle capacity;
- per-group vehicle capacity;
- inactivity return delay and scan interval;
- maximum placement slope;
- hangar, helipad, airport, large-garage, gas-station, and dock class lists;
- the persistent database key.

Class lists use exact `CfgVehicles` class names. The defaults cover Altis, Malden,
Tanoa, and Livonia; add workshop-map or mod-specific facility classes to the
appropriate array.

## Persistence and backups

The dedicated server stores the personal and RP-group databases in its `profileNamespace` under separate configured keys. It writes immediately after every successful store, retrieval, or group change. Back up the server profile (`*.vars.Arma3Profile`) with the rest of the mission save data.

Do not change `M246_VG_persistenceKey` or `M246_VG_groupPersistenceKey` after vehicles or groups exist unless you intentionally want separate empty databases.

## Scope

The module supports fixed-wing aircraft, helicopters, boats (`Ship` subclasses), and wheeled `Car` subclasses (including trucks and MRAPs). It intentionally excludes tracked tanks, static weapons, occupied vehicles, moving vehicles, and destroyed vehicles.
