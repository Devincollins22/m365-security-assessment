# Stop users from creating security groups

**Fix ID:** F12 · **Found by:** Maester · **Date:** 2026-12-22

## Problem
Any user could create **security groups**, which are groups used to give people access to apps and files.

## Why it matters
Groups made by users can quietly grant access that admins don't track.

## What I changed
| Where | Setting | Before | After |
|---|---|---|---|
| Entra admin center > Groups > General | `defaultUserRolePermissions.allowedToCreateSecurityGroups` | True | False |

I changed it with a script (Microsoft Graph). The script saved the old value first, made only this one change, read the setting back, and confirmed nothing else in the same settings changed.

## Result
Maester rescan:
- CIS.M365.5.1.3.1: Failed → Passed
- MT.1069: Failed → Passed

ScubaGear doesn't check this setting, so its results didn't change.

## What could break
Only admins can create security groups now.

## How to undo
Set it back to `True`.

[Back to README](../README.md)
