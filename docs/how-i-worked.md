# How I worked

## 1. Scan
- **ScubaGear 2.0.0** ran in Windows PowerShell 5.1 against all 7 products.
- **Maester 3.0.0** ran in PowerShell 7, connected to Microsoft Graph only. It used the same settings before and after.
- Raw reports stayed in a private folder on my PC. They are **not** in this repo.

## 2. Plan
- I combined the failed checks from both tools and grouped checks that point at the same setting.
- Each item got one label: **fix now**, **needs license**, **accept** or **check by hand**.
- Then I narrowed "fix now" to changes that met all three rules:
  - low risk and easy to undo
  - can't lock anyone out or change how admins sign in
  - don't touch admin accounts, DNS or email delivery

## 3. Fix
- **Read first.** A read-only script recorded every current value before any change. The values went into a rollback file.
- **One change at a time.** The fix script ([scripts/apply-batch.ps1](../scripts/apply-batch.ps1)) did this for each fix:
  1. Check that the current value still matched the rollback file.
  2. Save the full original settings as a file.
  3. Ask me to type `y`.
  4. Make one change.
  5. Read the setting back.
  6. Stop if anything else in the same settings had changed.
- **Least permission.**
  - The script asked only for the 4 write permissions it needed.
  - I left out one fix (third-party storage) because it would have needed a much broader permission.
  - After the batch, a second script ([scripts/remove-write-permissions.ps1](../scripts/remove-write-permissions.ps1)) removed the write permissions and confirmed only read permissions were left.
- **Mistake, logged.** The write permissions were granted to the whole organization instead of just my account. They were removed the same day, about 12 minutes later, and the removal was read back.
- **No Smart App Control changes.** Windows Smart App Control blocks untrusted programs. It blocked a newer version of a Microsoft sign-in module, so I loaded an older version instead of turning Smart App Control off.

## 4. Rescan
- Both tools ran again with the same settings, and I compared the reports test by test.

## Scripts in this repo
| Script | What it does | Changes settings? |
|---|---|---|
| [read-current-values.ps1](../scripts/read-current-values.ps1) | Reads the current value of every setting in the batch | No |
| [apply-batch.ps1](../scripts/apply-batch.ps1) | Applies the 8 fixes, one at a time, with read-back | Yes |
| [remove-write-permissions.ps1](../scripts/remove-write-permissions.ps1) | Removes the write permissions after the batch | Yes (permissions only) |
| [verify-F2-F7-F10.ps1](../scripts/verify-F2-F7-F10.ps1) | Reads the 3 planned settings | No |

None of the scripts contain passwords, keys or tokens. Sign-in uses a device code, which means typing a short code at a Microsoft web page. The token stays in memory only.
