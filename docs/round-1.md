# Round 1 (Dec 16 to Dec 18): ScubaGear only

Before this project, I ran ScubaGear alone on the same test account and fixed Teams, SharePoint and guest settings.

| Scan | Pass | Warning | Fail |
|---|---|---|---|
| Dec 16 | 21 | 33 | 43 |
| Dec 18 | 42 | 31 | 24 |

The numbers come from the Dec 16 and Dec 18 ScubaGear reports. Product-by-product numbers are in [results.md](results.md).

## Changes made in round 1

| Area | Change |
|---|---|
| Teams | Staff can no longer chat with Teams users from any outside company. |
| Teams | People with free personal Teams accounts can't start chats with staff. |
| Teams | Staff can't start chats with personal Teams accounts. |
| Teams | Team channels no longer accept email from the internet. |
| Teams | Only staff skip the meeting lobby (the waiting room). |
| SharePoint | Guests must prove who they are again every 30 days. |
| SharePoint | Guest access ends on its own after 30 days. |
| Entra ID | Only admins can invite guests. |

Some other checks also moved from Fail to Pass in round 1 because of changes made before the change log was started: app consent, auto-forwarding, calendar sharing, audit logging and the SharePoint sharing level. Their before values weren't recorded, so they don't have their own pages.

Round 2 (this repo) started from the Dec 18 numbers.
