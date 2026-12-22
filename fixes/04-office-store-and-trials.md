# Turn off Office Store access and user trials

**Fix ID:** F6 · **Found by:** Maester · **Date:** 2026-12-22

## Problem
Users could add apps from the Office Store and start free trials of paid products on their own.

## Why it matters
Store apps can ask for access to mail and files. Trials can add services that nobody reviewed.

## What I changed
| Where | Setting | Before | After |
|---|---|---|---|
| Microsoft 365 admin center > Settings > Org settings > User owned apps and services | `isOfficeStoreEnabled` and `isAppAndServicesTrialEnabled` | true / true | false / false |

I changed it with a script (Microsoft Graph). The script saved the old value first, made only this one change, read the setting back, and confirmed nothing else in the same settings changed.

## Result
Maester rescan:
- CIS.M365.1.3.4: Failed → Passed

ScubaGear doesn't check this setting, so its results didn't change.

## What could break
Users can't add store apps or start trials. Admins still can.

## How to undo
Set both back to `true`.

[Back to README](../README.md)
