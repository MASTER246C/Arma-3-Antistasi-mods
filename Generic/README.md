# Arma 3 Server + Headless Client Performance Monitor

A lightweight, map-only performance panel for an Arma 3 dedicated server and one headless client. No client mod is required: players receive the scripts with the mission.

## Features

- Dedicated-server and HC current FPS
- Uptime for each process
- Locality-aware AI counts: West, East, Independent, and Civilian
- Rolling 5-minute and 15-minute FPS averages
- Session average and rolling 15-minute low
- Health based on the 15-minute average
- An on-map FPS legend
- Automatic panel height for different resolutions and UI scales
- Works on any terrain; no terrain name is hardcoded

## Customize the community/server name

Edit `scripts/PerformanceMonitor/config.sqf`:

```sqf
SPM_panelTitle = "MY COMMUNITY PERFORMANCE";
SPM_serverLabel = "MY SERVER";
SPM_hcLabel = "HC1";
```

The panel title is branding only. `SPM_serverLabel` and `SPM_hcLabel` identify the two rows.

## Choose a map

There is no map setting in the monitor. Install it into the unpacked mission directory for the map being played. Arma mission directories already contain the terrain suffix:

```text
MyMission.Altis
MyMission.Tanoa
```

Keep the mission's existing suffix exactly as-is. For other terrains, use the suffix already present on that mission; do not guess or rename it merely to install this monitor.

## Install into a normal unpacked mission on Linux

Set these two paths:

```bash
PACKAGE_DIR="/path/to/Arma3_Performance_Monitor_Generic"
MISSION_DIR="/path/to/server/mpmissions/MyMission.Tanoa"
```

Copy the scripts:

```bash
install -d -m 0755 "$MISSION_DIR/scripts/PerformanceMonitor"
install -m 0644 "$PACKAGE_DIR/scripts/PerformanceMonitor/"*.sqf "$MISSION_DIR/scripts/PerformanceMonitor/"
```

Add this one line to the mission root `init.sqf`:

```sqf
[] execVM "scripts\PerformanceMonitor\init.sqf";
```

This shell command appends it only when it is not already present:

```bash
grep -Fqx '[] execVM "scripts\PerformanceMonitor\init.sqf";' "$MISSION_DIR/init.sqf" 2>/dev/null || printf '\n%s\n' '[] execVM "scripts\PerformanceMonitor\init.sqf";' >> "$MISSION_DIR/init.sqf"
```

Repack the mission using the PBO tool already used by the server. With `armake2`:

```bash
MISSION_PBO="/path/to/server/mpmissions/$(basename "$MISSION_DIR").pbo"
armake2 pack -f "$MISSION_DIR" "$MISSION_PBO"
```

Back up the mission and persistent data before deployment, then restart or reload the mission when convenient.

## Windows/manual installation

1. Copy the package's `scripts/PerformanceMonitor` folder into the unpacked mission's `scripts` folder.
2. Add the same `execVM` line shown above to the mission root `init.sqf`.
3. Repack the mission with the community's normal PBO tool.
4. Deploy the mission PBO and restart/reload the mission.

## Restricted `CfgRemoteExec`

The HC sends its row to the server through `SPM_fnc_receiveSample`. Check the mission's existing `CfgRemoteExec` in `description.ext`:

- `mode = 2` allows functions and needs no monitor entry.
- `mode = 1` is whitelist-only. Add this inside the existing `class Functions`:

```cpp
class SPM_fnc_receiveSample {
    allowedTargets = 2;
    jip = 0;
};
```

Do not create a second `CfgRemoteExec` block. Merge the function into the existing one. `allowedTargets = 2` permits execution only on the server.

## Missions embedded in signed addons

Do not modify a signed mod/addon PBO. Its signature would no longer match, and clients might require a modified mod.

Instead, extract the mission into a working directory, add this monitor, and pack it as a separate mission PBO under a unique mission name. Update the server's mission template to that unique name.

### Important persistent-save warning

Arma mission-profile saves are associated with the mission name. Renaming a mission can make an existing campaign report **no save available**, even if the monitor does not change the campaign's internal save identifier.

Before switching names:

1. Complete an in-game or automatic persistent save.
2. Stop the server and HC.
3. Back up the entire server profile directory.
4. Copy the old mission's `.vars` file to the new mission name.
5. Confirm both files have the same hash before starting the renamed mission.

Generic example:

```bash
PROFILE_DIR="/path/to/server/profile"
OLD_MISSION="OldMissionName"
NEW_MISSION="Community_OldMissionName"

cp -a "$PROFILE_DIR/$OLD_MISSION.vars" "$PROFILE_DIR/$OLD_MISSION.vars.backup"
cp -a "$PROFILE_DIR/$OLD_MISSION.vars" "$PROFILE_DIR/$NEW_MISSION.vars"
sha256sum "$PROFILE_DIR/$OLD_MISSION.vars" "$PROFILE_DIR/$NEW_MISSION.vars"
```

The hashes must match. If the renamed mission still reports no save, do not start a new campaign; restore the original template and save backup.

## How to read the panel

```text
AI W:28 E:8 I:0 C:23
```

- `W`: West / BLUFOR
- `E`: East / OPFOR
- `I`: Independent / Resistance
- `C`: Civilian

Counts exclude players and include only AI local to the displayed machine. If the HC row remains at zero during active AI gameplay, the mission is not transferring AI locality to that HC.

Health uses the rolling 15-minute average:

```text
45–50  EXCELLENT
35–45  GOOD
25–35  MODERATE
15–25  HEAVY LOAD
<15    CRITICAL
```

During the first 15 minutes, it uses every sample collected so far. Startup loading can therefore move the classification from moderate to excellent as performance stabilizes. The 15-minute low uses that same rolling window, so startup dips expire after 15 minutes.

## Technical notes

- Sampling interval: five seconds
- Five-minute window: 60 samples
- Fifteen-minute window: 180 samples
- Network flow: HC to server only; server republishes a compact two-row snapshot
- Supported topology: one dedicated server plus one HC
- The display exists only while a player has the map open
- Existing mission AI systems are not modified

## Troubleshooting

### The panel does not appear

- Confirm the root `init.sqf` contains the `execVM` line.
- Confirm the deployed PBO contains all four files under `scripts/PerformanceMonitor`.
- Check the server RPT or journal for the loaded `Mission file` and `Mission directory`. A mission embedded in an addon can win a name collision; use a unique custom mission name.
- Check the client RPT for SQF errors.

### The HC row appears but all AI counts are zero

The HC is connected, but it currently owns no AI. Check again during active gameplay. If it remains zero, troubleshoot the mission's HC offloading configuration.

### The averages start equal

That is normal. Before five or fifteen minutes of samples exist, each rolling average uses all samples collected so far.
