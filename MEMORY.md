# Project Memory
Last updated: 2026-12-27 | Branch: samaan/share-and-a11y
Memory health: 8/10

## Project Overview
Samaan Pantry: iOS pantry app for one desi kitchen. SwiftUI + SwiftData + Supabase `mcknboqvblbonmaebmjg` + RevenueCat. Legal entity: Saman Technologies LLC dba Samaan Technologies. Bundle `com.samanpantry.Saman` and `samanpantry.com` stay single-a. Paid tier: Samaan Pro. THESIS.md wins product arguments.

## Where We Left Off
- **App Store:** **1.8.1 is what shipped**, released 2026-11-29 (Apple public lookup, US). 1.8 was 2026-11-24. One US rating, 5.0, as of 2026-11-24. Do not invent a newer count.
- **main:** marketing **1.8.2** (#107, 7 Dec) plus the Safari share sheet (#108, #109). Not submitted. Do not bump unless App Store Connect has closed the 1.8.2 train. Xcode Cloud supplies build numbers. `CURRENT_PROJECT_VERSION` is not the App Store build number.
- **Share sheet (checked 2026-12-27, no code change):** Safari can attach two URLs. `ShareViewController.lastSharedURL` keeps the last http(s) URL. `SamaanApp.onOpenURL` returns on `IncomingRecipeImport.parse` before family join and before auth. `samaan://auth-callback` and `samanpantry.com/join/...` still parse as nil. Activation rule is a `public.url` predicate, not MaxCount 1, and not TRUEPREDICATE.
- **Product Hunt:** launch 1329488 was scheduled 2026-12-06 00:00 Pacific. That date has passed. Outcome unknown. Do not invent results. Copy remains in `docs/launch/copy.md`.
- **iOS CI:** run 51827082189 (25 Dec, #108 on main) is red because `xcodebuild` was cancelled with no runner (`runner_id` 0, no steps). Not a test failure. The workflow has no `timeout-minutes`, so it was not shortened. Static checks, including the share-extension rule, passed. Re-run before any archive. Do not weaken the activation check.
- **Accessibility:** draft #106 (Dynamic Type, stock bars, dark contrast) still merged cleanly onto current main. This branch carries it. No further layout rewrite. Paywall close, VoiceOver labels, and 44 pt targets were already in #104 / 1.8.1.
- **Server (last verified 2026-11-24):** project was ACTIVE_HEALTHY, org on Pro, ElevenLabs on Creator. `extract-recipe` v23 matched `main` at #85. Live `revenuecat-webhook` is still the hand deploy that ignores `TRANSFER` (no donor revoke), unlike #78. `asr-bakeoff` v6 is live and not in the repo. Owner steps: `CHECKLIST.md`. This branch does not deploy functions or migrations.
- **Next step:** run `CHECKLIST.md`, re-run iOS CI, then decide on an 1.8.2 upload that includes the share sheet. Nothing goes to App Review without an explicit yes.

## Completed
- 2026-11-27 Product Hunt brag video built with /brag: `brag-output/brag.mp4` (1920x1080, 26.2s, poster baked as frame 0). Six scenes from real screenshots, colorsets, fonts and in-app copy. Music is a placeholder, see Known issues.
- 2026-11-28 THESIS v2: recipe first, decided by Haaris. Launch accessibility fixes on branch `launch-a11y-thesis-v2` (paywall Not now, mark-bought row and stock status for VoiceOver, header traits, 44 pt targets, restock confirmation + haptic, still-working text, Home card copy, save 37%). Audit: Notion Samaan.Tech › Projects, Nov 28.
- 2026-11-25 Supabase org moved to Pro; ElevenLabs moved from free to Creator (both verified via API).
- 2026-11-24 1.8 live on the App Store. Product Hunt launch submitted for 2026-12-06; maker comment pricing line now says "5 recipe extractions, no card". Docs: skill/MEMORY/copy/runbooks match 1.8 live, `revenuecat-sync` #94 deployed (v11), hosted privacy page verified (updated 2026-11-21).
- 2026-11-23 Community opt-in for every recipe (#98); migration `20261123000000_community_opt_in` applied. 1.7 live; 1.8 (218) submitted to App Review.
- 2026-11-20 Docs: skill/MEMORY/runbooks match 1.7, PRs C/D shipped, `revenuecat-sync` v1 key (#94). Live sync still unverified as v8.
- 2026-11-18 `revenuecat-sync` uses v1 `REVENUECAT_SECRET_API_KEY` and `/subscribers` (#94). Privacy manifest matches the live App Privacy label (#93); PR D disclosures (#92).
- 2026-11-16 Server transcription PR C (#86): record to file, upload, Apple recognizer gone. PR A (#83) deployed as `extract-recipe` v19 with Haaris's OK; spec merged (#82). Sandbox webhook filter + TRANSFER donor revoke on `main` (#78) — the live webhook differs, see Server above.
- 2026-11-06 Docs: skill and MEMORY match 1.6 including #71/#74/#76/#79. Runbooks: `docs/billing-and-extract-quota.md`, `docs/analytics.md`, `docs/family-cookbooks.md`. Prior docs PRs #72 and #80 never merged.
- 2026-11-01 Family `saveCopy` stays a private `.url` recipe and does not auto-publish to Community (#79).
- 2026-10-26 Identify RevenueCat with the Supabase user id (#76).
- 2026-10-24 Family cookbooks for 1.6 (#74): private families, invites, snapshots, RevenueCat webhook/sync in-repo. Go-steps in `docs/family-books-go-steps.md`.
- 2026-10-21 HeyCatch bind only for signed-in users (#71). HeyCatch product analytics (#69). Marketing 1.6. Samaan copy / gender-neutral demo strings (#70, 10-15).
- 2026-10-12 Family book opt-in for link recipes (#68, migration 012). Billing free-tier + Pro paywall + first-launch onboarding (#66, migration 011). Marketing 1.5 (#67).
- 2026-10-04..08 1.3 (133) released; full transcript across pauses (#49), marketing 1.3.1 (#50). On-device transcription of a recording or audio file (#46); public family recipe book for transcript saves (#44). Atomic 5/day quota (#58), cross-owner card mutations blocked (#57), JSON-LD budget (#54), Int-conversion crash (#56), both 009 migrations applied. Link-shaped miss errors (#60); stale auth sessions no longer restore signed-out accounts (#59). Parser hardening (#61); #63 meta/caption scan on main, not deployed.
- 2026-09-25..26 Recipe link extraction (#39) shipped in 1.2 (119) with Samaan Pro; migrations 003-006 applied. Anonymous usage events + one-time Anthropic consent (#36) in 1.1 (106). 1.2 prices were Monthly $4.99 / Yearly $39.99 / Lifetime $79.99, **not** the current fixture.
- 2026-09-15..19 Guest browse + in-binary legal links, build 65 (#20). ReorderView / RestockSheet / `*.pages` deleted (#21). June launch reports deleted, docs trued up. 1.2-era monetization copy superseded 2026-10-12 (pantry and lists are unlimited).
- 2026-08-23..09-05 Foundation: pull-sync + tombstones (local dirty wins), recipe `updatedAt` + tombstones, extract-recipe JWT + quota, in-app password recovery, iPhone-only, PrivacyInfo in the synchronized group, "Flag as low below" copy, `PantryListView` / `AddPantryView` / `ItemRepository` / `PricesView` deleted, live legal URLs, expert skill on main (#5).
- 2026-04 THESIS.md + foundation (#2 restock writeback; the Reorder tab was deleted later, restock is mark-bought).
## Active Work
- [ ] Product Hunt launch 1329488 was scheduled 2026-12-06. Date passed. Outcome unknown. Do not invent a result.
- [ ] Swap the brag video's placeholder music for a licensed culturally appropriate track, then re-render (see Known issues)
- [ ] Owner, confirm don't assume: `REVENUECAT_SECRET_API_KEY` set (else Pro is metered as free)
- [x] `revenuecat-sync` #94 deployed (v11, verified 2026-11-24)
- [x] Supabase org on Pro; ElevenLabs on Creator (2026-11-25, verified)
- [ ] Owner: auth email SMTP and rate limits; turn on leaked password protection (`CHECKLIST.md`)
- [x] Product Hunt launch submitted, scheduled 2026-12-06 00:00 Pacific
- [ ] Decide: deploy repo `revenuecat-webhook` (#78, TRANSFER donor revoke) over the hand-deployed variant
- [ ] Delete `asr-bakeoff` from prod if the bake-off is done
- [ ] Owner: family-books remaining go-steps (AASA, webhook auth, App Privacy for 1.7)
- [x] Hosted `samanpantry.com/privacy` covers HeyCatch, family cookbooks, and server transcription (updated 2026-11-21, verified 2026-11-24)
- [x] 1.7 live 2026-11-23; 1.8 live 2026-11-24; **1.8.1 live 2026-11-29**
- [x] #78 on `main`: ignore sandbox RevenueCat webhooks; revoke TRANSFER donors (not the live variant)
- [x] Server transcription PR A (#83) merged and live
- [x] Server transcription PR B (#84) merged, live in v20
- [x] Prompt follow-up: alternatives ("X or Y") stay one ingredient (#85, live in v21)
- [x] Server transcription PR C (iOS record-to-file + upload) (#86)
- [x] Server transcription PR D (copy/privacy, PrivacyInfo audio) (#92/#93). Owner decisions in spec section 9 still open.
- [x] #79: family `saveCopy` stays out of the public community book
- [ ] Owner, confirm don't assume: old Anthropic key revoked
- [ ] Owner, confirm don't assume: pre-confirmed App Review demo account still works
- [ ] Owner, confirm don't assume: `samaan://auth-callback` in Supabase Auth redirect URLs
- [x] Guest browse (#20). Do not restore a login wall
- [x] Reorder UI deleted (#21). Do not restore ReorderView
- [x] HeyCatch bind only for signed-in users (#71)
- [ ] Household mode stays off (THESIS)

## Blockers
- None in the repo. Release steps (migrate, deploy, submit, console checks) are Haaris's call.

## Key Decisions
| Date | Decision | Reasoning | Affects |
|------|----------|-----------|---------|
| 2026-11-23 | Community sharing is opt-in per recipe | Transcript saves were auto-publishing a public card. The owner now sets "Share to Community"; the 6 cards that already existed were kept by backfilling the flag | Recipe.shareInFamilyBook, 20261123000000_community_opt_in, Recipes UI |
| 2026-11-16 | Prompt changes gate on `scripts/recipe-eval.ts` against a private recording set | The repo is public; recordings and transcripts never enter it. The script tests the checkout's prompt before deploy | prompts.ts, release checklist |
| 2026-11-16 | Move recording transcription to the server (ElevenLabs Scribe v2), engine as a server setting | Apple on-device mangles desi words and duplicates partials; Scribe v2 got bhindi/zeera right on a real recording | extract-recipe, RecipeAudioTranscriber (removed in PR C), privacy copy (PR D) |
| 2026-10-24 | Private family cookbooks; Pro/grandfathered to create; join free | Recipe sharing among invited members is not household mode | FamilyService, family_* tables, paywall `.createFamily` |
| 2026-10-26 | Identify RevenueCat with the lowercased Supabase user UUID | Webhook/sync/extract-recipe all key off that id; keep guest anonymous purchases | PurchaseSessionBinding, revenuecat-sync |
| 2026-10-21 | HeyCatch + anonymous Supabase events; bind after session | Product analytics without recipe text or personal properties; no guest identify | HeyCatch, AnalyticsService, privacy docs |
| 2026-10-12 | URL recipes opt into the community book | Transcripts stay auto-public; link extracts stay private until the owner adds them | Recipe.shareInFamilyBook, 012, recipe-book harness |
| 2026-10-12 | Split free extract quota; Pro is unlimited extracts; pantry/lists unlimited | New accounts get 5 lifetime; pre-2026-10-12 keep 5/day. 402 opens paywall. 503 is retry. | FreeLimits, extract-recipe, 011, OnboardingView |
| 2026-11-18 | `revenuecat-sync` uses v1 `REVENUECAT_SECRET_API_KEY` | The v2 secret was never set; extract-recipe already had the v1 key | revenuecat-sync |
| 2026-10-04 | Transcribe on device; extract on the server (superseded 2026-11-16, PR C #86) | Audio stays on the phone; extraction needs the model and the quota | RecipeAudioTranscriber (removed), extract-recipe |
| 2026-09-18 | Delete June launch reports; truth-up skill/MEMORY/THESIS | Stale launch copy would send the next agent to undo #20/#21 | launch docs, skill |
| 2026-09-17 | Delete ReorderView + Pages thesis binaries | Unreachable tab; live loop is item detail → list → mark bought. `.pages` copies were ~777KB each next to THESIS.md | ReorderView, LowStockBanner |
| 2026-09-15 | Guest browse; legal links without login | App Review 5.1.1(v) + 3.1.2(c). Auth only for sync / extract / delete | RootView, AuthView, Settings, paywall |
| 2026-09-05 | Delete PantryListView / AddPantryView | Unreachable; synchronized group would ship them | Inventory |
| 2026-09-05 | extract-recipe JWT + quota table | Anon Bearer was an open Anthropic proxy | extract-recipe, RecipeExtractionService |
| 2026-08-29 | Delete unreferenced files rather than quarantine them | The Xcode target uses `PBXFileSystemSynchronizedRootGroup`, so every file on disk compiles and ships. An orphan is not free | ItemRepository, PricesView |
| 2026-08-23 | Tombstones in UserDefaults, flushed before upload/pull | Deletes must survive a killed process | SyncManager, AppEnvironment.deleteRecord |
| 2026-08-23 | Local dirty wins over newer server | Avoid clobbering an in-flight edit | SyncReconcile |
| 2026-08-23 | iPhone only | UI is iPhone-designed; no iPad screenshots | pbxproj TARGETED_DEVICE_FAMILY |
| 2026-08-23 | No push alerts in v1 | Copy was lying; flagging as low is enough | ItemDetailView |
| 2026-04-20 | Restock UX: mark bought on the list restocks pantry | Explicit commit, no lying to user. ReorderView later deleted | ShoppingListDetailView |
| 2026-04-19 | SwiftData local + Supabase auth/sync | Native Apple, RLS for access | All models |
| 2026-04-19 | isDirty flag pattern for sync | Simple optimistic tracking | Models, SyncManager |

## Roadmap (do in order)
- [x] Restock writeback, bidirectional sync, recipe sync, password reset, iPhone-only
- [x] Live legal URLs, guest browse (#20), Reorder UI deleted (#21)
- [x] 1.0 through 1.3 on the App Store; Samaan Pro since 1.2
- [x] Billing split + onboarding + community-book URL opt-in + HeyCatch + family cookbooks on `main` (1.6)
- [x] 1.7 (2026-11-23) and 1.8 (2026-11-24) on the App Store
- [ ] Product Hunt 2026-12-06 date has passed (outcome unknown); owner checks in `CHECKLIST.md`
- [ ] Household mode only after 500 WAU + 30% asking + sync stable

## Strategic decisions (do not reopen)
- Primary user: 25-35 diaspora adult, solo kitchen, single device
- Household/sharing: v2 only, conditions in THESIS.md. Private family cookbooks are not household mode.
- Core loop (THESIS v2, 28 Nov 2026): capture → extract → keep → cook → missing ingredients to a list → mark bought → pantry updates
- Cuts approved: Prices tab (view deleted 2026-08-29), Scanner as top-level tab, Settings as tab, PantryListView / AddPantryView (deleted 2026-09-05), ReorderView / ReorderItemRow (deleted 2026-09-17)
- Scanner stays inside Add Item. It is a data-entry method, not a destination
- Cultural specificity is the moat — no generic mode
- Recipe first (THESIS v2, decided by Haaris 28 Nov 2026): the pantry and lists are the kitchen around the recipe. The public Community book and private family cookbooks are intentional.
- Guest browse stays. Do not restore a login wall.

## Known issues (open)
- `image_url` is modeled, migrated, and synced but nothing populates it. No photo picker, no Storage upload.
- Xcode Cloud's single `Default` workflow archives and uploads a TestFlight build on every branch push. Use `[ci skip]` for docs-only pushes.
- Live `revenuecat-webhook` is a hand-deployed variant, not the repo file, and does not revoke TRANSFER donors.
- `asr-bakeoff` is live in prod and not in the repo.
- The brag video's music is a placeholder corporate bed from the bundled `/brag` library, tonally wrong for a culturally specific product. Swapping it needs a licensed track or the HeyGen CLI (not installed); timings are cue-derived so a re-cut is cheap.
- Leaked password protection is off (security advisor). The org is on Pro now, so it can be turned on in Auth settings.

## Key Files
| File | Purpose |
|------|---------|
| CHECKLIST.md | Owner console steps: Auth, webhook #78, delete asr-bakeoff. No deploy from this branch |
| THESIS.md | Product forcing function |
| docs/billing-and-extract-quota.md | Pro, grandfathered vs lifetime extract, RC identity, 402/503, deploy order |
| docs/analytics.md | Supabase `events` + HeyCatch bind/outbox |
| docs/family-cookbooks.md | Private families: invites, snapshots, Pro gate |
| docs/family-books-go-steps.md | Owner apply/deploy for family SQL + webhook + AASA |
| Saman/App/RootView.swift | Onboarding gate, then tab shell. Guest browse after onboarding. AuthView for sync / extract / delete / password recovery |
| Saman/App/AppEnvironment.swift | auth, modelContainer, syncNow(), deleteRecord(), requireAccount(), extractionQuota |
| Saman/Core/Services/FreeLimits.swift | Free/Pro copy, fixture prices, extract counter labels, family Pro policy |
| Saman/Core/Services/FamilyService.swift | Private family RPCs and invite URLs |
| Saman/Core/Services/PurchaseService.swift | `Saman Pro`, logIn/logOut, revenuecat-sync |
| Saman/Features/Onboarding/OnboardingView.swift | First-launch only (`samaan.hasCompletedOnboarding`) |
| Saman/Core/Services/HeyCatch.swift | Product analytics SDK wrapper |
| supabase/functions/extract-recipe/prompts.ts | Extraction prompts; speech rules 4-6 |
| scripts/recipe-eval.ts | Private recording test set runner; schema in `scripts/recipe-eval.schema.json` |
| supabase/migrations/011_billing_grandfathered_and_quota.sql | `user_accounts`, reserve RPC, `my_extraction_quota_status` |
| supabase/migrations/012_recipe_book_url_opt_in.sql | `share_in_family_book` for link recipes |
| supabase/migrations/20261024000000_family_books.sql | Private families |
| supabase/migrations/20261123000000_community_opt_in.sql | Per-recipe Community opt-in, `family_label_for()` |
| marketing/ | App Store creative, 3 screenshots, Product Hunt video + render scripts (#100) |
| brag-output/ | /brag launch video: `brag.mp4`, poster, plan, brief, Hyperframes project. Untracked |
