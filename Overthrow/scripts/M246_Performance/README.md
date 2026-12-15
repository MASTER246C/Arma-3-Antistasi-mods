# Performance - master246c

Mission-local server and headless-client performance monitoring for Overthrow CE.

Open the Arma map to see the panel. Drag its header to move it; the position and
selected display mode are saved in the local player profile.

- **FULL** shows live statistics, rolling averages, the 15-minute low, AI locality,
  uptime, and the FPS health scale.
- **STATS** shows the live statistics without explanatory text.
- **MIN** leaves only the Performance header and the three mode buttons.

The server samples its own performance and receives the HC1 sample every five
seconds. The included HC manager conservatively transfers stable foot-garrison
groups while excluding player-owned, occupied, mission-critical, and unrelated AI.

This next-tier build can also transfer ordinary virtualized town pedestrians. It
requires Overthrow's `civ=true` and hometown markers; excludes vehicles, owned or
recruited units, players, mayors, shops, dealers, faction representatives, HVTs,
and reserved squads; and caps ambient civilians on HC1 at 100. Transfers remain
gradual at four groups per ten-second pass after twenty seconds stable.

Configuration variables use the `M246_HC_` prefix. The client display and collected
rows use the `M246_Performance_` prefix.
