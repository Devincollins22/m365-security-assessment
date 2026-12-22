# Full results

All numbers come from the tools' own reports. The two tools are never added together.

## ScubaGear 2.0.0

ScubaGear has 109 checks. Each one is **Pass**, **Warning** (a "should" item), **Fail** (a "shall" item), **N/A** (manual or not checked) or **Error** (the check couldn't run).

| Scan | Pass | Warning | Fail | N/A | Error |
|---|---|---|---|---|---|
| Dec 16 (first scan) | 21 | 33 | 43 | 8 | 4 |
| Dec 18 (after round 1) | 42 | 31 | 24 | 8 | 4 |
| Dec 22 (after round 2) | 42 | 31 | 24 | 8 | 4 |

By product (Pass / Warning / Fail):

| Product | Dec 16 | Dec 18 | Dec 22 |
|---|---|---|---|
| Entra ID (sign-ins and accounts) | 4 / 8 / 19 | 10 / 7 / 14 | 10 / 7 / 14 |
| Exchange Online (email) | 4 / 2 / 6 | 7 / 2 / 3 | 7 / 2 / 3 |
| Defender (malware and phishing protection) | 6 / 8 / 3 | 7 / 8 / 2 | 7 / 8 / 2 |
| SharePoint and OneDrive (files) | 0 / 0 / 8 | 7 / 0 / 1 | 7 / 0 / 1 |
| Teams (chat and meetings) | 5 / 6 / 3 | 9 / 5 / 0 | 9 / 5 / 0 |
| Power Platform (low-code apps) | 2 / 1 / 4 | 2 / 1 / 4 | 2 / 1 / 4 |
| Power BI (reports) | 0 / 8 / 0 | 0 / 8 / 0 | 0 / 8 / 0 |

Dec 18 and Dec 22 have the **same 24 failed checks**. Round 2 changed only settings that ScubaGear doesn't check. Round 1 is described in [round-1.md](round-1.md).

The 4 errors are Safe Attachments and Safe Links checks. Those features are part of Defender for Office 365, which this license doesn't include.

## Maester 3.0.0

Both runs connected to **Microsoft Graph only**, the interface Maester uses to read Entra ID settings. Both used the default test selection, which leaves out preview, long-running and Active Directory tests.

| Run | Passed | Failed | Investigate | Skipped | Error | Not run | Total |
|---|---|---|---|---|---|---|---|
| Before (Dec 22, 15:47) | 74 | 41 | 0 | 449 | 25 | 330 | 919 |
| After (Dec 22, 16:46) | 83 | 32 | 0 | 449 | 25 | 330 | 919 |

**Failed tests by severity:**

| Severity | Before | After |
|---|---|---|
| High | 7 | 7 |
| Medium | 25 | 19 |
| Low | 9 | 6 |

**Tests that changed (all from Failed to Passed):**

| Test | Severity | Fix |
|---|---|---|
| EIDSCA.AT02 | Medium | [Temporary Access Pass one-time](../fixes/01-temporary-access-pass-one-time.md) |
| EIDSCA.AP05 | Medium | [Self-service sign-up](../fixes/02-self-service-sign-up.md) |
| EIDSCA.AP06 | Medium | [Join by email validation](../fixes/03-join-by-email-validation.md) |
| CIS.M365.1.3.4 | Medium | [Office Store and trials](../fixes/04-office-store-and-trials.md) |
| CIS.M365.5.1.4.5 | Medium | [LAPS](../fixes/05-laps-switch.md) |
| CIS.M365.5.1.4.2 | Low | [Device limit](../fixes/06-device-limit.md) |
| MT.1185 | Medium | [Block MSOnline](../fixes/07-block-msonline-powershell.md) |
| CIS.M365.5.1.3.1 | Low | [Security group creation](../fixes/08-security-group-creation.md) |
| MT.1069 | Low | [Security group creation](../fixes/08-security-group-creation.md) |

No test got worse.

**Why the 7 high-severity fails didn't change:**

| Tests | Reason they are still open |
|---|---|
| 2 | They need Conditional Access, which needs an Entra ID P1 license. |
| 3 | They need changes to admin account setup. My rule for this project: don't change admin accounts. |
| 2 | They change admin sign-in settings, which this round left out on purpose. |

**Tests that did not produce a pass or fail:**

| Result | Count | Why |
|---|---|---|
| Not run | 270 | Active Directory tests. They need an on-premises Active Directory connection, and this account has none. |
| Not run | 41 | Preview tests, which are off by default. |
| Not run | 19 | Long-running tests, which are off by default. |
| Skipped | 268 | The service wasn't connected. Only Microsoft Graph was connected (not Exchange, Teams, SharePoint, Azure and others). |
| Skipped | 149 | The license wasn't found in the account. |
| Skipped | 32 | Other reasons: the test skipped itself (29), not applicable (2), nothing to test (1). |
| Error | 24 | Defender for Endpoint device checks. The service returned "Bad Request" because the product isn't licensed. |
| Error | 1 | Critical Asset Management: "Account is not provisioned". |

Because only Graph was connected, these results say nothing about Exchange, Teams or SharePoint. ScubaGear covers those.
