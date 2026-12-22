# What's left and why

After round 2, ScubaGear still has 24 fails and Maester has 32. Many of these are the same problem, found by both tools.

## Needs a license

A **license** is the paid plan that unlocks a feature.

- **Entra ID P1:** Conditional Access, which means sign-in rules like "always require **MFA**" (a second sign-in step). Also custom account lockout.
- **Entra ID P2:** risk-based sign-in blocking, and **PIM** (admins get their powers only when they need them).
- **Entra Workload ID Premium:** rules for app passwords and certificates.
- **Defender for Office 365 and Purview:** link and attachment scanning, and data loss prevention.

Of ScubaGear's 24 fails, 13 are in this group.

## Left open by choice

- **Admin account setup.** For this project I set a rule: don't change admin accounts. The best-practice fix is separate admin accounts with smaller roles. That's a decision for a later round.

## Planned

These are safe to do later. They were left out of this round because they change how people sign in, affect email, or needed more access than I wanted to grant.

- Sign-in method and MFA prompt settings
- Device, group and guest settings
- Power Platform settings (one change didn't save, so I'll retry it carefully)
- Email authentication settings
- Alert and app access settings that need a decision first

One check was accepted and won't be fixed: ScubaGear MS.EXO.4.3. It asks for email reports to be sent to a U.S. federal agency address, which only applies to federal agencies.
