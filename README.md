# Microsoft 365 Security Assessment with ScubaGear and Maester

I scanned my own small Microsoft 365 test account with two free security tools, fixed the safe findings, and scanned again to check the results.

![Microsoft 365](https://img.shields.io/badge/Microsoft_365-tenant-0078D4) ![ScubaGear](https://img.shields.io/badge/ScubaGear-2.0.0-005288) ![Maester](https://img.shields.io/badge/Maester-3.0.0-6A1B9A) ![PowerShell](https://img.shields.io/badge/PowerShell-5.1_%7C_7-5391FE)

> This is my own small test account (Microsoft 365 Business Standard), not a client. In this write-up the company is called **Contoso**, and all real names and IDs are removed.

## 📊 Before and after

![Bar chart of ScubaGear results. Dec 16: 21 pass, 33 warning, 43 fail. Dec 18 and Dec 22: 42 pass, 31 warning, 24 fail.](images/scubagear-results.svg)

![Bar chart of Maester results. Before: 74 pass, 41 fail. After: 83 pass, 32 fail.](images/maester-results.svg)

The two tools use different checklists, so their numbers are shown separately and never added together.

## What I did

```mermaid
flowchart LR
    A[1. Scan] --> B[2. Plan]
    B --> C[3. Fix safe items]
    C --> D[4. Scan again]
```

1. **Scan.** I ran two tools.
   - [ScubaGear](https://github.com/cisagov/ScubaGear) is from CISA, the U.S. cybersecurity agency. It checks settings against CISA's **baselines**, which are lists of safe settings.
   - [Maester](https://maester.dev) runs hundreds of small tests on Microsoft **Entra ID**, the service that handles sign-ins and user accounts.
2. **Plan.** I combined the failed checks from both tools and removed duplicates. Each one got a label: fix now, needs license, accept, or check by hand.
3. **Fix.** I only changed settings that were low risk, easy to undo, and couldn't lock anyone out. In round 2, a script saved the old value for each setting, made one change, and read the setting back.
4. **Rescan.** I ran both tools again.

I used Claude Code to help combine results and write the scripts. I approved every change and ran the scripts myself.

Details: [how I worked](docs/how-i-worked.md).

## Results

**ScubaGear** (109 checks):

| Scan | Pass | Warning | Fail |
|---|---|---|---|
| Dec 16 (before any fixes) | 21 | 33 | 43 |
| Dec 18 (after round 1 fixes) | **42** | **31** | **24** |
| Dec 22 (after round 2 fixes) | 42 | 31 | 24 |

I fixed settings in two rounds. Round 1 (Dec 16 to 18) doubled the passed checks and cut the fails from 43 to 24. Round 2 (Dec 22) fixed settings that only Maester checks.

**Before any fixes (Dec 16)**

![ScubaGear summary report from Dec 16, before any fixes: 43 failed checks in total.](images/scubagear-dec16-summary.png)

**After round 1 (Dec 18)**

![ScubaGear summary report from Dec 18, after round 1: 24 failed checks in total.](images/scubagear-dec18-summary.png)

*Real names and IDs were replaced in the reports. Numbers are unchanged.*

**Maester** (919 tests, Microsoft Graph connection only):

| Scan | Pass | Fail | Skipped | Error | Not run |
|---|---|---|---|---|---|
| Before | 74 | 41 | 449 | 25 | 330 |
| After | **83** | **32** | 449 | 25 | 330 |

**Before (64%)**

![Maester report before the fixes: 64% of scored tests passed, 74 passed, 41 failed, 7 high severity.](images/maester-before-summary.png)

**After (72%)**

![Maester report after the fixes: 72% of scored tests passed, 83 passed, 32 failed, 7 high severity.](images/maester-after-summary.png)

*Company name replaced in the screenshots. Numbers are unchanged.*

- **Why ScubaGear didn't change in round 2:** all of the Dec 22 fixes were settings that Maester checks and ScubaGear doesn't. ScubaGear's 24 fails are the same 24 as before. 13 of them need a higher license (see below).
- **High-severity Maester fails stayed at 7.** All 8 round 2 fixes were medium- or low-severity settings. The 7 high-severity fails need one of these:
  - a paid license (2 tests)
  - changes to admin account setup, which I chose not to make (3 tests)
  - changes to admin sign-in settings, which I left out of this round (2 tests)
- **Tests that didn't run:**
  - **330 not run:** 270 need an on-premises Active Directory, which this account doesn't have. 41 are preview tests and 19 are long-running tests, which are off by default.
  - **449 skipped:** 268 because their service wasn't connected (I connected Maester to Microsoft Graph only, not Exchange, Teams or SharePoint). 149 because the license is missing. 32 for other reasons.
  - **25 errors:** mostly Defender for Endpoint checks, a product this license doesn't include.

Full numbers: [docs/results.md](docs/results.md).

## Round 1 fixes (Dec 16 to 18)

These moved the ScubaGear score the most:

- **Teams:** no chats with outside companies or personal accounts, no email into channels, and guests wait in the lobby.
- **SharePoint:** guests must prove who they are again every 30 days, and their access ends after 30 days.
- **Entra ID:** only admins can invite guests.

Details: [docs/round-1.md](docs/round-1.md).

## Top 5 fixes from round 2 (Dec 22)

| Fix | Problem | Why it matters | What I changed |
|---|---|---|---|
| [Join by email](fixes/03-join-by-email-validation.md) | People with an email address at the company's domain could add themselves to the account just by verifying that email. | Someone with a company email address could get in without an admin approving it. | Turned it off. |
| [Self-service sign-up](fixes/02-self-service-sign-up.md) | Users could sign up for free Microsoft services with their work email. | It creates accounts and data that IT doesn't control. | Turned it off. |
| [Old MSOnline PowerShell](fixes/07-block-msonline-powershell.md) | A retired admin tool was still allowed to connect. | Old tools get no security updates and are rarely watched. | Blocked it. |
| [Temporary Access Pass](fixes/01-temporary-access-pass-one-time.md) | A **Temporary Access Pass** (a short-term sign-in code an admin gives a user) could be used many times. | A leaked pass could be reused until it expired. | Made it one-time use. |
| [Office Store and trials](fixes/04-office-store-and-trials.md) | Users could add store apps and start free trials. | Unchecked apps can read company data. | Turned both off. |

All 8 round 2 fixes are in [fixes/](fixes/). All 8 now pass in Maester.

## What's left and why

- **Needs a license:** 13 of ScubaGear's 24 fails. Examples are **Conditional Access** (sign-in rules, Entra ID P1) and risk-based protection (Entra ID P2).
- **Left open by choice:** admin account changes, under my own rule for this project.
- **Planned:** sign-in, device, email and Power Platform settings that need more care or a decision first.

Full list with reasons: [docs/whats-left.md](docs/whats-left.md).

## What I learned

- **Two tools see different things.** My fixes moved Maester and left ScubaGear unchanged in round 2. Using only one tool would have told half the story.
- **Check the permission screen carefully.** I gave a script's write permissions to the whole organization by mistake. I removed them about 12 minutes later and logged it.
- **Read back every change.** One change (Power Platform) looked successful but didn't save. The read-back caught it.
- **"Safe only" still helps.** Eight low-risk changes raised Maester's pass count from 74 to 83 without touching admin sign-in.

## Folder guide

```
README.md          this page
fixes/             one page per fix, same layout
docs/              full results, what's left, how I worked, earlier round
images/            charts and screenshots
scripts/           read-only checks and the fix script (no secrets)
```
