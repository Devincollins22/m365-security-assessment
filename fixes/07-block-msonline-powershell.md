# Block the old MSOnline PowerShell module

**Fix ID:** F11 · **Found by:** Maester · **Date:** 2026-12-22

## Problem
**MSOnline** is an old admin tool for PowerShell (a command-line tool for managing Microsoft 365). Microsoft retired it, but the account still allowed it to connect.

## Why it matters
Retired tools get no security updates and are rarely monitored, so they make a quiet back door.

## What I changed
| Where | Setting | Before | After |
|---|---|---|---|
| Entra authorization policy | `blockMsolPowerShell` | False | True |

I changed it with a script (Microsoft Graph). The script saved the old value first, made only this one change, read the setting back, and confirmed nothing else in the same settings changed.

## Result
Maester rescan:
- MT.1185: Failed → Passed

ScubaGear doesn't check this setting, so its results didn't change.

## What could break
Nothing. The module already doesn't work, and neither scan tool uses it.

## How to undo
Set it back to `False`.

[Back to README](../README.md)
