# Temporary Access Pass: one-time use

**Fix ID:** F1 · **Found by:** Maester · **Date:** 2026-12-22

## Problem
A **Temporary Access Pass** (TAP) is a short-term sign-in code that an admin gives a user, for example to set up a new phone. The pass could be used more than once while it was valid.

## Why it matters
If a pass leaked, someone else could keep using it until it expired.

## What I changed
| Where | Setting | Before | After |
|---|---|---|---|
| Entra admin center > Authentication methods > Temporary Access Pass | `isUsableOnce` | false | true |

I changed it with a script (Microsoft Graph). The script saved the old value first, made only this one change, read the setting back, and confirmed nothing else in the same settings changed.

## Result
Maester rescan:
- EIDSCA.AT02: Failed → Passed

ScubaGear doesn't check this setting, so its results didn't change.

## What could break
None in daily use. A pass now works for one sign-in only.

## How to undo
Set `isUsableOnce` back to `false`.

[Back to README](../README.md)
