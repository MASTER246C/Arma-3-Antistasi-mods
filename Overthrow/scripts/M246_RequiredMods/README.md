# Required Mods by MASTER246C

This optional ComHub client check looks for BloodLust, Remove Stamina, Remove Stamina – ACE 3 **and** LAMBS Turrets. The two stamina packages are separate requirements. Review the four checks in [init.sqf](init.sqf) before enabling this on another server.

Copy this directory into the unpacked mission's scripts folder. Add the following to the mission's init.sqf once.

```sqf
[] execVM "scripts\M246_RequiredMods\init.sqf";
```

On clients with a player interface, the script checks CfgPatches first and falls back to matching words in loaded mod metadata. A missing requirement displays a list and ends the local mission after the dialog. Dedicated servers and headless clients skip the check. A player hosting a session also has an interface.

Name matching can misidentify renamed or bundled mods. This is a client reminder, not server authentication. Test with all four loaded, then omit each one individually. In particular, check that the ACE version alone does not satisfy the base stamina requirement. Remove the startup line to turn it off.

## Recovery review

The August 30, 2026 version passed a string where the BloodLust fallback expected a word array. The published version wraps that word in an array and removes the retired community invite. No Workshop content is bundled.
