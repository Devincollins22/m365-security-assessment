# Lower the device limit per user

**Fix ID:** F9 · **Found by:** Maester · **Date:** 2026-12-22

## Problem
Each user could register up to 50 devices.

## Why it matters
A high limit makes it easier for a stolen account to add many unknown devices.

## What I changed
| Where | Setting | Before | After |
|---|---|---|---|
| Entra admin center > Devices > Device settings | `userDeviceQuota` | 50 | 10 |

I changed it with a script (Microsoft Graph). The script saved the old value first, made only this one change, read the setting back, and confirmed nothing else in the same settings changed.

## Result
Maester rescan:
- CIS.M365.5.1.4.2: Failed → Passed

ScubaGear doesn't check this setting, so its results didn't change.

## What could break
Only users with more than 10 devices are affected. No user was over the new limit.

## How to undo
Set it back to `50`.

[Back to README](../README.md)
