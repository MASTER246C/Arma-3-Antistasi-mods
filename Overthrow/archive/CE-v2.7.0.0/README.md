# Overthrow CE addon edits | source archive

**Inactive in the recovered mission.** These five files were alongside the mission scripts, but the bootstrap deliberately left final addon functions unchanged. Copying this folder into a mission will not activate them. The paths here mirror upstream for source comparison. No rebuilt addon is provided.

Based on [Overthrow Community Edition v2.7.0.0](https://github.com/rekterakathom/Overthrow/tree/v2.7.0.0) by the Overthrow contributors. The original cleanup and raid functions credit ThomasAngel. Modifications by MASTER246C, recovered from the August 30, 2026 Tanoa build. The [upstream GNU GPL v2](LICENSE.md) accompanies these derived sources. These files come without warranty.

| File | Change reviewed | Remaining check |
| --- | --- | --- |
| fn_assignJob.sqf | Rejects missing, non-array or short job results before registration. | Confirm all valid job types supply seven fields. |
| fn_cleanupVehicle.sqf | Rejects null vehicles and forwards nonlocal cleanup to the owner. | A forwarded request returns false locally. Check callers and locality changes. |
| fn_NATOsendRaid.sqf | Schedules the game routine asynchronously. | Relies on caller variables and deducts resources before completion. |
| fn_NATOSupportRecon.sqf | Accepts a group config or class name. | Verify the resolved config exists. |
| fn_NATOSupportSniper.sqf | Handles the same two group formats. | Verify both formats with the target faction. |

The five original upstream files and license were matched against the tagged Git tree after newline normalization. The recovered edits are preserved with provenance headers. This review covered source and mission wiring only. No gameplay tests were performed.
