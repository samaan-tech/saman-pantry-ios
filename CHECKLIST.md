# Owner console checklist

Do these in the dashboards. This branch does not deploy functions, run SQL, or submit a build.

Nothing here goes to App Review without an explicit yes. Marketing version on `main` is **1.8.2**. The App Store is **1.8.1** (released 29 Nov 2026). Do not bump again unless App Store Connect has already closed the 1.8.2 train.

## Before the next upload

1. **Re-run iOS CI** on the latest `main` (and on this PR). Run `51827082189` (25 Dec 2026, commit `2f85f6d`) is red because the `xcodebuild` job was **cancelled before a Mac runner was assigned** (`runner_id` 0, no steps, about 15 minutes). It is not a compile failure and not a test failure. `.github/workflows/ios-ci.yml` has no `timeout-minutes`. Static checks passed, including `ci_scripts/check_share_extension.py`. Do not weaken that check. Do not archive until a later `xcodebuild` job actually compiles.
2. **Xcode Cloud** archives every branch push from the `Default` workflow. If a build appears from this branch, cancel it. Do not submit it.

## Supabase Auth (project `mcknboqvblbonmaebmjg`)

3. Turn on **leaked password protection**. The org is on Pro, so Auth settings can enable it. It was off as of the 24 Nov 2026 security advisor.
4. Confirm **auth email SMTP** and **rate limits** still match what you want for signup and password reset.
5. Confirm `samaan://auth-callback` is still in the Auth redirect allow list.

## RevenueCat and Edge Functions

Do not deploy these from git in this PR. The repo copies are the source of truth. The live functions may differ.

6. Confirm `REVENUECAT_SECRET_API_KEY` is set. If it is missing, Pro is metered as free.
7. Replace the live **`revenuecat-webhook`** with the repo file from #78. The live function is a hand deploy: it ignores sandbox events and does **not** revoke `TRANSFER` donors. The repo file does. A family transfer can leave two people on Pro until this is deployed.
8. Delete **`asr-bakeoff`** from production if the engine bake-off is finished. It is live and not in the repo.

## Still your call, not part of this branch

9. Confirm the old Anthropic key is revoked.
10. Confirm the App Review demo account still signs in.
11. Product Hunt launch `1329488` was scheduled for 6 Dec 2026 00:00 Pacific. That date has passed. The repo does not record whether it ran. Do not invent a result.
