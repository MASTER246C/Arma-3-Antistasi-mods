# Overthrow CE mission guards

These scripts came from the August 30, 2026 Tanoa mission. Copy M246_OverthrowFixes under the mission's scripts directory. The two hooks below are independent.

## Headless client notifications

Add this line once to the mission's init.sqf.

```sqf
[] execVM "scripts\M246_OverthrowFixes\init.sqf";
```

On a headless client, the script waits for OT_fnc_notifyMinor, initializes two notification arrays and attempts to suppress nine UI handlers. Use only with Overthrow CE. It can wait indefinitely without that function. Final functions can reject reassignment. The published log reports an attempt because the original success message did not verify those assignments. Check the HC RPT for rejected assignments and notification errors.

The server leaves the five [addon edits](../../archive/CE-v2.7.0.0/) inactive.

## Optional MARTA map symbols

Use only if the mission already initializes the legacy MARTA module and you control the point where it starts the local FSM. The original mission used a modified game script. That game file is excluded here.

Merge this registration into description.ext, keeping existing classes.

```cpp
class CfgFunctions {
    class M246 {
        class Marta {
            class startMartaClient {
                file = "scripts\M246_OverthrowFixes\fn_startMartaClient.sqf";
            };
        };
    };
};
```

For an existing Functions allowlist in CfgRemoteExec, merge the recovered entry without changing the global mode.

```cpp
class M246_fnc_startMartaClient { allowedTargets = 0; jip = 1; };
```

At the original MARTA local FSM dispatch point, replace the existing dispatch with this call. Do not run both.

```sqf
[] remoteExec ["M246_fnc_startMartaClient", 0, true];
```

The helper waits for a player on machines with an interface and guards against repeated starts. Registration alone does not launch it. Check the RPT for one start per human client, including a late join, and none on the dedicated server or HC. Restore the original dispatch and remove the registration and allowlist entry to undo the change.
