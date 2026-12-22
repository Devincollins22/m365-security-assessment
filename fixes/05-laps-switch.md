# Turn on Windows LAPS in Entra

**Fix ID:** F8 · **Found by:** Maester · **Date:** 2026-12-22

## Problem
**LAPS** (Local Administrator Password Solution) gives each Windows PC its own random local admin password and stores it safely. It was turned off for the account.

## Why it matters
Without it, PCs often share one local admin password, so one stolen password works on every PC.

## What I changed
| Where | Setting | Before | After |
|---|---|---|---|
| Entra admin center > Devices > Device settings | `localAdminPassword.isEnabled` | False | True |

I changed it with a script (Microsoft Graph). The script saved the old value first, made only this one change, read the setting back, and confirmed nothing else in the same settings changed.

## Result
Maester rescan:
- CIS.M365.5.1.4.5: Failed → Passed

ScubaGear doesn't check this setting, so its results didn't change.

## What could break
Nothing changes on PCs until a device policy uses LAPS.

## How to undo
Set it back to `False`.

[Back to README](../README.md)
