# Block self-service sign-up with a work email

**Fix ID:** F4 · **Found by:** Maester · **Date:** 2026-12-22

## Problem
Users could sign up for some free Microsoft services (email-based subscriptions) on their own, using their work email.

## Why it matters
It creates accounts and data that IT doesn't know about or manage.

## What I changed
| Where | Setting | Before | After |
|---|---|---|---|
| Entra authorization policy | `allowedToSignUpEmailBasedSubscriptions` | True | False |

I changed it with a script (Microsoft Graph). The script saved the old value first, made only this one change, read the setting back, and confirmed nothing else in the same settings changed.

## Result
Maester rescan:
- EIDSCA.AP05: Failed → Passed

ScubaGear doesn't check this setting, so its results didn't change.

## What could break
Users can't start these sign-ups themselves. An admin can still assign the service.

## How to undo
Set it back to `True`.

[Back to README](../README.md)
