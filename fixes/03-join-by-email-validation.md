# Block joining the account by email validation

**Fix ID:** F5 · **Found by:** Maester · **Date:** 2026-12-22

## Problem
People with an email address at the company's domain could add themselves to the account just by verifying that email. No invite was needed.

## Why it matters
It is a way into the account that no admin approves.

## What I changed
| Where | Setting | Before | After |
|---|---|---|---|
| Entra authorization policy | `allowEmailVerifiedUsersToJoinOrganization` | True | False |

I changed it with a script (Microsoft Graph). The script saved the old value first, made only this one change, read the setting back, and confirmed nothing else in the same settings changed.

## Result
Maester rescan:
- EIDSCA.AP06: Failed → Passed

ScubaGear doesn't check this setting, so its results didn't change.

## What could break
New users must be added by an admin, which is already how this account works.

## How to undo
Set it back to `True`.

[Back to README](../README.md)
