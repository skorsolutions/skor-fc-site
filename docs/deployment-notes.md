# v58.46 — Clean roster names on promotion (prepared)
    
The regular-season promotion keeps the player ID and cleans both roster names. Explicit Guest and TEMP annotations are removed. A surname such as Guest remains intact. Marker-only field names fall back to the usual display name. The captain form explains the change. The proposed migration is docs/sql/CLEAN-PROMOTED-NAMES.sql. It acts on future promotions. Disposable Postgres regression coverage checks both fields, ordinary surnames, repeat updates, and rollback on missing names. Production migration pending approval.

# v58.45 — Open the existing season roster

Entering a saved season tag in Captain Portal offers a button to open that roster. New seasons still start empty. A conflicting tag from another fee group or a concurrent save gets readable guidance. Captain build and shared season form updated with phone and desktop regression coverage. No database change.

# v58.44 — Seasons, selected rosters and historical teams (deployed)

2026-12-11 UTC. User requested a season management area, Fall 2026 labeling/history, individual Spring 2027 selection and season-specific portal access without disabling older logins.

- New season management in Roster reuses the existing payment season/membership source. Fall remains current initially; Spring 2027 is empty/private until players are selected. Future season creation starts empty. Current activation publishes the selected roster and snapshots the previous public team for archive browsing.
- Public homepage/Squad/Players label the selected season roster and support historical selection with season-scoped public stats; private seasons, contacts, ledger data and public cards remain excluded.
- Player and guest portals show only their own season areas, announcements and personal season stats; prior logins/history persist. Database membership guards cover upcoming games, RSVP, feedback/chat and reactions, not just UI hiding. Public Final lineup/schedule publication remains explicit.
- Captain Schedule and Announcements gain explicit season/audience selectors; season match links synchronize with Payments. Only available-player choices filter by season; historical identity resolution, TEMP fill-ins and TBD numbers remain.
- Proposed SQL: docs/sql/TEAM-SEASONS.sql. New private lifecycle/snapshot/receipt tables, match/announcement season IDs, guarded APIs/RLS, exact replay/concurrency and membership-aware existing player APIs. Legacy non-event fixtures and current paid memberships become the initial Fall context; no fees, payments, identities or access states are invented/changed. The approved production migration `20261211182746_team_seasons_rosters_and_member_access.sql` was applied on 2026-12-11. Production verification found 20 current Fall 2026 members, 20 publicly listed players and zero private Spring 2027 members. Counts for accounts (21), profiles (23) and match events (103) matched before and after deployment.
- Source scope: Captain/Player Portal, Home/Squad/Players, shared season module/styles, exact SQL, unit/browser/DB fixtures, workflow/package and docs. All 35 local suites pass. [Feature CI 48846524833](https://github.com/skorsolutions/skor-fc-site/actions/runs/48846524833) passes all 35 suites, native phone/desktop season, homepage, match clock/results flows, and disposable Postgres 17 season/privacy/replay and existing match-result migrations. Source `a51b45b3848e342bc569fbf269d68a729d8ec9c1` is prepared on `feature/team-seasons`, not main. Exact proposed SQL SHA-256 `c190b62636452ce701180a915f139302eea85ce2439d0c80191617809f22865f`. Read-only live check confirms all 20 public roster players match current Fall membership; migration verified in production. All 22 proposed file hashes were checked (documentation finalized separately); no removed files and all original assets remain. [TEAM-SEASONS.md](TEAM-SEASONS.md) documents details and limits.

Cloudflare deployment `87802e25-f543-4aaa-bb4a-7de18aa72afd` serves v58.44 at 100%. Main runs 48848230122, 48848230157 and 48848229956 passed. A live browser rendered the Fall label and season selector. The signed-out database role sees Fall only and a Fall player can still read their match record. Release summary recorded here because the connected GitHub tools do not support commit comments.

**Season management v58.44 is live on SKORFC.net.** Open **Captain Portal → Roster → Seasons & season rosters**, choose **Spring 2027**, select the players, and save. Spring starts private with zero players. Selected players get the Spring area and announcements. Fall players retain their login and match history.

The public site shows **Fall 2026 roster** with all 20 players. When you make Spring current, Fall moves into **Historical teams**. The approved database update is live. All 35 suites and the production checks passed. [Release](https://github.com/skorsolutions/skor-fc-site/commit/c6c7eff6a2cdad2265c5e081c848ddc53ade396e)

# v58.43 — Final scores, penalty results and private discipline (deployed)

Approved 2026-11-15; frontend verified 2026-11-16 UTC. User requested penalty-win labels, public final scores and no public cards, superseding the former no-final-score presentation.

- Match Center selected/past cards show published completed match goals and explicit SKOR win/loss/draw, with a separate confirmed shootout score. Upcoming/live scores remain private. Captain Game Day uses acknowledged completed kicks and tied current match goals, never an unsaved draft; stale/account/match guards clear obsolete banners. Regular Player Portal match history shares published result labels without changing personal stats. Public raw match events, cards/fouls/discipline sections and public player/team/guest card aggregates are hidden. Public goals, assists, MOTM, Final lineups and canonical guest/profile identities remain. Homepage source and private event/guest/ledger APIs are unchanged.
- User approved database deployment on 2026-11-15. Exact SQL SHA-256 `a8f22341c6bbb9b3d8c2a05e9d6039700db2b33f91c4731624bf44310adaf53e` is applied as migration `20261115235631 publish_final_match_results_and_hide_discipline`; filename `20261115235631_publish_final_match_results_and_hide_discipline.sql`. Both stored bodies match exactly; explicit RPC grants, stable/definer/empty-search-path flags, event RLS and restrictive read policy pass. Read-only anonymous and real captain/player checks verify 3–3 won 4–2, hidden event/discipline data, captain card/kick reads and personal player card records. All 58 original data-table fingerprints and normalized public goals/assists/MOTM aggregates match. Existing advisor groups remain 6 security/4 performance; the only new findings are expected anon/authenticated execution warnings for the deliberately public final-results aggregate RPC.
- Source `8045181a39dbf61f8ce03a5e94fa7599212d52a7` is live. Cloudflare build `637b44d0-ceb1-4b0a-9ec3-9e41f4d93fb0` succeeded at 2026-11-16T00:01:51.931Z; deployment `0ded7cf6-2304-47f6-9e81-e3822dd8ff6b` serves version `0af73e6c-db5b-4f27-a38c-01fbd342c1e9` at 100%. Build logs confirm the same version. Main CI `43777944965` and `43777944913` pass all 34 suites, native phone/desktop goal/shootout/save/reopen and public result/privacy flows, disposable Postgres role/replay tests and actual signed-out production Match Center/Squad/Players checks. Live checks verified published final score and penalty winner against the public RPC with no raw event requests, discipline or public card tiles. Initial application release `d15e79d8d207ae6b96ef2940d85a9f4bdd13400a` passed main CI `43777769273` and `43777769246`; the follow-up adds live verification only. All 27 release-file hashes match checked local source; no removed files and all 20 original assets are preserved. Production writes were limited to the approved schema/migration; no match scores, players, attendance, saved lineups or ledger rows were changed.
- Functional scope: Captain admin/tiebreak controller; public Match Center, Players/Squad; Player Portal match history; shared results module/styles; exact approved SQL plus migration copy; unit/native browser/DB fixtures, workflow, build metadata and docs. Existing private stats/goals remain separate from shootout kicks.
- GitHub commit-comment creation is unavailable through connected tools. Matching plain-language release summary is recorded here and in chat:

**v58.43 is live.** Refresh [Match Center](https://skorfc.net/matches#past) and the portals.

- Results show **3–3 · Won on penalties (4–2)**.
- Public cards, fouls and discipline totals are hidden.
- Captain and personal player records are preserved.

The approved database update is applied. All 34 suites and live phone/desktop checks passed. [Release](https://github.com/skorsolutions/skor-fc-site/commit/8045181a39dbf61f8ce03a5e94fa7599212d52a7).

# v58.42 — Numbered penalty takers and editable shootout rounds (deployed)

2026-11-15 UTC. User reported missing jersey numbers, a locked five-kick setting and difficulty entering a 4–2 shootout.

- Penalty takers display jersey number, short name and TEMP status (or Jersey TBD) while saving the same scoped player key. The shootout editor shows each assigned player’s scored/taken totals, separate from match goals, with unknown kickers explicitly uncredited. Starting kicks per team remains editable after entry; five starting rounds are not a hard cap and a tied fifth round continues into paired sudden death. Retrospective outcome corrections are retained even when the intermediate sequence is invalid; a clear warning and disabled save protect the strict existing API until corrected. Kick IDs, retries, match-goal separation and embedded post-game persistence remain. No Player Portal aggregate/stat contract or database change is part of this fix.
- Scope: Captain build/cache markers, tiebreak controller/styles, model/controller/native browser tests, package and existing build-marker assertions, handbook and workflow docs.
- No SQL/migration, schema, API, permissions, Edge Function or production data writes. Actual kick outcomes/scorers are never inferred or entered by deployment.
- Source `aa7621ff4b8b3d8155ee8c4a6fa4c8c85d6f5f6f` is live. Cloudflare build `4c25d552-f4b5-4dd8-a148-503a4b32f675` succeeded at 2026-11-15T22:30:17.088Z; deployment `b107cf32-9ff0-42fb-aa09-f669e67da587` serves version `8a982a55-54cc-4406-8d0b-65fc1ea1ec3f` at 100%. Main CI `43769605001` and `43769605018` and feature CI `43769484529` pass all 33 suites, native phone/desktop 4–2 save/reopen with numbered regular/guest kickers, editable rounds, staged corrections and existing event/shootout isolation, plus PostgreSQL role/replay fixtures. All 13 release hashes match tested local source, zero removed files and all 20 original asset blobs preserved. Native data was fictional; no production match outcomes, participants or attendance were written or inferred. No SQL or migration.
- Native test fixtures now supply the actual scoped participant shape and UTF-8 charset; production page charset was already correct. Separate Player Portal shootout aggregates were asked as an optional preference and remain pending; this release shows the saved per-match shootout record only.
- GitHub commit-comment creation remains unavailable. Matching final summary is recorded here and in chat:

**v58.42 is live. Refresh the Captain Portal.**

- Penalty takers now show **jersey number + name** and retain their player identity.
- **Starting kicks per team** stays editable; sudden death can continue beyond five.
- **4–2 entry, saving and reopening** are verified; corrections preserve the draft.

Each selected player’s **shootout scored / taken** record appears in the penalty section, separately from regular goals. Player Portal shootout totals are pending your preference.

All 33 suites and phone/desktop browser checks passed. No database change. [Release](https://github.com/skorsolutions/skor-fc-site/commit/aa7621ff4b8b3d8155ee8c4a6fa4c8c85d6f5f6f).

# v58.41 — Goal-by-goal post-match recording (deployed)

2026-11-15 UTC. User requested team goal controls and a scorer/assister per goal instead of adding players first.

- SKOR and opponent goal counters sit together at the top of each period. Each SKOR goal has visible Scorer and Assister selectors; adding a goal does not guess a scorer, and saving waits until each scorer is selected. Assists may be Unknown / not recorded or No assist. Cards have their own collapsed section. Existing goal IDs, original live timestamps, manual historical entries, exact retry receipts, overtime and embedded penalties remain preserved. Counter undo restores attribution within the draft. Existing APIs and downstream official-event/stat consumers are unchanged; no SQL or production data change.
- Scope: admin build/cache markers, post-match model/UI/styles, unit/native browser tests, package/workflow, existing build-marker tests and workflow documentation. No SQL, schema, API, Edge Function or production data writes.
- Source `68e41c2c3fd9eb2617909f760373d985e8b8427f` is live. Cloudflare build `29260360-5687-40ab-8bfb-55d2e226c03a` succeeded at 2026-11-15T21:43:52.402Z; deployment `2ca24c2d-c59d-48b1-92c4-82b8e37af4fc` serves version `1b032c61-ef78-4961-87b8-e4e633fe741b` at 100%. Main CI `43765270901` and `43765270891` pass: all 32 suites, native phone/desktop goal/scorer/assist/card correction, stable save/continue IDs, embedded penalties and PostgreSQL role/replay fixtures. All 15 release blob hashes match tested local files; no removed files or asset changes. Browser data was fictional; no production records were written and no migration was performed.
- GitHub commit-comment creation is unavailable through the connected tools. Matching final release summary is recorded here and in chat:

**v58.41 is live. Refresh the Captain Portal once.**

In **Record after game**, use **SKOR goals +/−** just like opponent goals. Each of our goals now has visible **Scorer** and **Assister** dropdowns. Cards are in a separate section. Existing goals, overtime and penalties are preserved.

All 32 test suites and phone/desktop browser checks passed. No database change. [Release](https://github.com/skorsolutions/skor-fc-site/commit/68e41c2c3fd9eb2617909f760373d985e8b8427f).

# v58.40 — Record penalties inside Record after game (deployed)

2026-11-15 UTC. User requested penalty recording in the post-game form shown in their screenshot.

- Added This match went to penalties below overtime. The existing shootout editor, settings, optional kickers, scored/missed results and saved kick history appear there; overtime length/golden-goal settings remain beside the clock.
- One editor instance and shared draft move into the modal; match counter rerenders and modal reopening preserve kick IDs/drafts. Match goals/cards and shootout saves are explicitly labeled. Unsaved match events must be saved first; a shootout save refreshes the event baseline to avoid a stale next correction.
- Outside overtime-settings saves use acknowledged kicks, so they cannot silently publish a hidden penalty draft. Existing version checks, receipt retries, role/account cancellation and goal/stat separation remain.
- No SQL migration, schema/API/permissions, Edge Function or production data correction. The approved v58.39 backend is reused unchanged.
- Scope: admin mount/markup/build, post-match and tiebreak controllers, post-match styles, unit/browser/build-marker tests, package/workflow and documentation. Public pages, Player Portal, clock semantics and lineup exports are unchanged.
- Source `6e6f32dbc6bc1a876cff9559c27d807b18e1d313` is live. Cloudflare build `8a119424-6fa2-4e09-8f37-5dd6d03f5ce0` succeeded at 2026-11-15T21:18:49.153Z; deployment `0a2c2c94-cb64-448e-8bad-9335482b0086` serves version `cf528f6b-3279-43a4-af02-6905ff0f9cc0` at 100%. Main CI `43762951622` and `43762951654` pass all 31 suites, native phone/desktop embedded shootout placement, retained drafts across goal rerenders, ordered saves, subsequent card correction, reopen and failed-refresh recovery. All 17 release blob hashes match checked local files, zero files were removed and all 20 original asset blobs are preserved. Browser APIs used fictional fixtures; the existing v58.39 backend was reused without a production database write or migration.
- Overtime reload cannot discard hidden penalty drafts; the clock points to the new post-game location. GitHub commit-comment creation remains unavailable through the connected tools. Matching release summary is recorded here and in chat:

**Moved and live in v58.40.** Refresh the Captain Portal once.

In **Record after game**, tick **This match went to penalties** below overtime. Save match goals/cards first, then **Save penalty shootout**. Existing saved kicks load there automatically.

All 31 suites and phone/desktop browser checks passed. No database change. [Release](https://github.com/skorsolutions/skor-fc-site/commit/6e6f32dbc6bc1a876cff9559c27d807b18e1d313).

# v58.39 — Continued post-game recording, clearer kickoff, overtime and shootout (deployed)

2026-11-15 UTC. User approved deployment of the complete tested release and exact database update.

- Post-game Save → Add more goals or cards reloads authoritative events/revision. Native dialog-close races are guarded; repeated saves preserve original IDs and do not duplicate goals.
- The full-width Start game — 1st half action, plain wording, running feedback and exception-safe controls clarify kickoff.
- Live and retrospective overtime have two editable 5-minute halves and a golden-goal choice. The separate captain shootout log has configurable initial kicks, first team, optional kicker, scored/missed results, early clinch and paired sudden death. Kicks never inflate match/player goals.
- Captain, Crowd, public Home/Match Center and shared clock labels understand overtime/shootout phases. Existing public score privacy and the player-stat event source remain. Attendance, lineup/export data, payments, Player Portal source and Edge Functions are unchanged.
- User approved database deployment on 2026-11-15. Exact reviewed SQL (2e1a78f52c503f8b8188bafd2e77348267f2844fc53822eafa06201991503d58) is applied as migration `20261115195600 add_match_overtime_and_shootouts`; the server-generated migration filename is `20261115195600_add_match_overtime_and_shootouts.sql`. All eight stored bodies match the reviewed text, private-table RLS/direct ACLs and API role boundaries pass, and security/performance advisors remain unchanged (6/4). Real captain and ordinary-player checks verified live/post-game overtime, golden-goal progression, editable normal halves, separate shootout persistence/finalization, exact receipts and conflicts, anonymous/private-match denials. All test writes rolled back: all 65 original table fingerprints match, and both new private tables are empty. Frontend deployment is complete.
- Verification: all 30 suites, native phone/desktop goal/save/continue, kickoff errors, editable settings and shootout persistence, and disposable PostgreSQL 17 role/replay checks passed on tested source `e71fd8663f32c619f2207316e3bca85863357fa3`, CI `43754284819`. Original GitHub source was read back by exact blob hashes. Production frontend verification passed. Browser scenarios use fictional APIs; production DB checks use real roles in a rolled-back transaction.
- Affected files: Captain admin, post-match and new tiebreak controllers/styles, shared public clock, Home/Match Center/Crowd labels, approved SQL plus matching server-generated migration copy, unit/browser/database fixtures, build-marker tests, package command and documentation. Workflow: `docs/MATCH-TIEBREAKS.md`.
- Production source [`66ae79eb066169dabd74233835bc09d5e351ff2c`](https://github.com/skorsolutions/skor-fc-site/commit/66ae79eb066169dabd74233835bc09d5e351ff2c) is live. Cloudflare build `2c14cc67-7c1a-44de-8bd0-583d4838a4ce` succeeded at 2026-11-15T20:39:33.283Z; deployment `f59c5c8f-918f-45e4-85d5-c8834adf0295` serves version `e7ee3dd8-8eb0-4b05-9028-9ba6d0d7b5ec` at 100%. The initial complete release `d95c162fb130aa5e5e0d1a0a0e2d386a1c8dc74d` also passed all three main workflows, including the real signed-out production homepage check (`43755702947`). The final Schedule compatibility follow-up passes main CI `43759287158` and `43759287163`: all 30 unit/controller suites, native phone/desktop controls and complete shootout UI, and disposable PostgreSQL replay/roles. All 29 release files are scoped, zero files removed and all 20 original asset blobs preserved; application/test blobs were independently verified against local source.
- Connected GitHub tools still have no commit-comment creation operation. Matching release summary is recorded here and in chat:

**v58.39 is live. Refresh the Captain Portal once.**

- After saving, tap **Add more goals or cards** to continue.
- Use **Start game — 1st half** for kickoff.
- Overtime supports two editable **5-minute halves**, golden goal, and a separate penalty shootout with sudden death.

For today’s finished game, use **Record after game → This match had overtime**. Enter penalties in **Overtime & penalty shootout**.

Database, browser and permission checks passed; existing records were preserved. [Release](https://github.com/skorsolutions/skor-fc-site/commit/66ae79eb066169dabd74233835bc09d5e351ff2c).

# Homepage v58.38 — Recover newly published games after the built-in schedule ends (deployed)

2026-11-14 UTC. User requested repair and public visibility of the newly scheduled November 15 game. Public homepage only; Captain Portal remains v58.37 and Player Portal remains v58.28.

- Root cause: the immediate expired built-in fallback replaced the Next Match card with empty-state markup. When the asynchronous published match query returned, the renderer accessed elements it had removed and aborted before updating Upcoming Games.
- Preserve the initial card template and restore it before rendering a later match. Ordinary refreshes retain existing card/clock nodes. Successful empty published responses clear removed matches; request failures preserve the last successful schedule or built-in fallback.
- Existing published-match query and public Production / Final lineup RPC remain authoritative. Verified anonymously that the November 15 scheduled game is published and its official lineup is readable. No publication flags or lineup records were changed.
- Affected files: `index.html`, `tests/browser-home-schedule.mjs`, `.github/workflows/home-schedule.yml`, handbook and this note.
- Verification before publication: original renderer reproduces the null-element TypeError; corrected renderer recovers the delayed fixture; inline scripts parse. New Chromium CI covers expired fallback → delayed publication, authoritative empty → republished, repeated refreshes, transient errors/retry, logos/links, Eastern times for a visitor in another timezone, and phone/desktop geometry. Browser CI and Cloudflare deployment are pending at source publication.
- SQL/database: read-only diagnostics and anonymous visibility checks only. No migration, data write, RLS/grant, API, Edge Function or Captain Portal change. No private fixtures are committed.
- Production verification: source commit `56860b32495f6c2711d781ce0481294bbd00eef7` passed Cloudflare build `b121a4c4-0f95-4ea1-a651-247c946f1fdc` at 22:05:07 UTC; deployment `e59746fa-bdff-42eb-8752-3845cca86b3c` serves version `f1ba6cdb-425f-4000-8b13-c99bbe1bfd9f` at 100%. All five published files were independently read back against reviewed content. Follow-up test commit `ac09a0d8a6ca181b983f568dcab2796d20b3e300` corrects assertions to semantic text (CSS uppercases the visible headings) and adds a real signed-out production browser read; application code is identical.
- CI `43646326891` passes delayed/empty/retry and phone/desktop browser scenarios plus an actual signed-out live check. Its output at 22:07:01 UTC confirms homepage next-game slug `2026-11-15-concord-fc-playoff` and the correct Match Center link. Existing 29 suites, disposable database role checks and captain browser flow pass in CI `43646326854`. The published lineup was independently verified with the anonymous public RPC; no personal records or lineup data were rewritten.
- Commit-comment creation remains unavailable through the connected GitHub tools. Matching release summary is recorded here and in chat:

Fixed and live: **homepage v58.38**. An expired built-in schedule broke the homepage before newly added games could display.

Confirmed without signing in:

- **November 15 vs Concord FC** appears on the homepage.
- The match link works, and your published lineup is publicly readable.
- **11:00 a.m. kickoff · 10:45 a.m. arrival · East Roswell Park SC #2.**

Phone/desktop browser and all 29 existing regression suites passed. No database changes.

[Fix details](https://github.com/skorsolutions/skor-fc-site/commit/56860b32495f6c2711d781ce0481294bbd00eef7).

# v58.37 — Opponents, AI match plans and Strategy edit lock (deployed)

2026-11-05 UTC. User requested the complete feature and explicitly authorized deployment. Source release [`48590d14b85968cf2dd8ba5285f4aede147224a7`](https://github.com/skorsolutions/skor-fc-site/commit/48590d14b85968cf2dd8ba5285f4aede147224a7) is live. Cloudflare build `c8cfe266-16d4-4a24-be6d-b3478492e5f1` passed at 13:51:09 UTC; logs identify version `f6af8f2f-077b-437c-8e37-e3b36054bd4f`. Deployment `44f757c5-5630-401f-aa9d-c22582617d90` serves it at 100%. All 29 exact file hashes match tested sources; no source removals and all 20 original asset blobs are preserved.

- New captain-only Opponents navigation contains shared team profiles, general tactics, dangerous players, dated expected/observed formations and linked past/upcoming games. Game Day opens the exact opponent; Strategy explicitly applies a dated immutable scouting snapshot and optional matching role labels.
- Opponent notes feed the authenticated AI lineup/tactics mode and existing pregame talk, with opt-out, eligible-player filtering, structured identity validation, review and explicit local application. Existing Final/shared saves and AI publication remain deliberate actions.
- Strategy starts locked for scrolling. Edit step unlocks both teams/ball/marks; Finish editing saves locally and locks; Cancel restores changes. Add/duplicate/switch/save/export require finishing. Both-team editable baseline and GIF remain.
- Database: additive reviewed `20261105075301_opponents_scouting.sql` / `docs/sql/OPPONENTS-SCOUTING.sql`, four private RLS tables, captain-only guarded RPCs, exact fixture-link trigger and nullable private scouting snapshots on existing strategy/bundle records. Applied on SKOR FC, SHA-256 `90caa2f62dcb846e3d787fd8e993b74c6d58a0522bf319ef3781b9d2d7b0334c`. All eight live bodies and role ACLs match; real-role rollback checks pass, all 29 existing data fingerprints match and security advisors are unchanged. Nine opponent identities/eleven game links are derived; zero scouting observations invented. AI Edge Function v18 is ACTIVE with JWT verification and exact five-file readback. No authentication, billing or roster-record change is part of the release.
- Verification: unit/controller/AI context suites, disposable Postgres 17 replay and role checks, and Chromium fictional-API browser workflow including real native GIF rasterization/download. All 29 suites, Postgres 17 and the real Chromium flow pass on feature CI `42039006827` and production main CI `42039209520`, including native touch scrolling over the locked board, edit/finish/cancel, step guards, shared scouting snapshot persistence, local AI lineup/Strategy application and actual native SVG/canvas GIF download. Manual opponent creation/rename, candidate exclusion, UTF-8 snapshot bounds and mocked Edge auth/context/output tests pass. Production opponent, guest-participation and post-match role checks all roll back; 29 original data fingerprints still match. Browser APIs and provider responses use fictional fixtures; live Google login and paid AI output were not exercised. Full workflow: `docs/OPPONENTS.md`.
- Affected: Captain admin/navigation, Strategy controller, new opponent/AI modules and stylesheet; generate-pregame-talk and packaged pure modules; migration and database/browser/unit tests; handbook and release documentation. Player Portal v58.28 and homepage v58.15 remain.

Release summary (same as chat; commit-comment posting unavailable):

**Skor FC v58.37 is live.**

- **Opponents:** profiles, formation history and dangerous-player notes feed Strategy and AI lineup recommendations.
- **Strategy lock:** tap **Edit step**, then **Finish editing** before adding steps. **Cancel** restores positions.

29 suites plus browser, touch-scrolling and GIF checks passed. Database and AI updates are deployed. [Release](https://github.com/skorsolutions/skor-fc-site/commit/48590d14b85968cf2dd8ba5285f4aede147224a7). Browser tests used fixture data; live AI generation wasn’t exercised.

Release notes contain this summary; commit comments are unavailable.

# v58.36 — Load the saved lineup’s own players for Attack / Defense GIF (deployed)

2026-11-05 UTC. Source release [`dea2a29660cbb75ccfd0ed433ce8a41037936b4b`](https://github.com/skorsolutions/skor-fc-site/commit/dea2a29660cbb75ccfd0ed433ce8a41037936b4b) is deployed. Cloudflare build `9dde350a-9c09-4087-953f-dcc6b51c5968` succeeded at 07:18:04 UTC. Version `ba868b98-d059-4a95-bda3-1435e87c574c`, deployment `88ce0a36-45ea-4b7b-8754-0d9c26456219`, serves 100% traffic. The exact thirteen-file release and all source hashes match tested files; original assets are preserved.

- The screenshot’s missing/duplicated-player error was caused by checking a valid saved Freeform lineup against the current editor’s roster cache. Match fill-ins were missing from that cache. The saved lineup had distinct valid identities and one existing rostered Keeper, without a separate keeper assignment. No source lineup repair is needed.
- Resolve referenced regular players by exact player_key and selected TEMP players by exact UUID plus saved match_id. Explicitly saved inactive players can resolve without reactivation; other-game cached fill-ins never substitute. Existing names, numbers, positions and saved plans are retained.
- Honor explicit starting keepers and standard GK slots. If none is assigned, a unique existing on-field rostered Keeper can stay fixed in the baseline; ambiguous roles still require a choice. No identity/keeper/jersey data is invented or written.
- Loading has visible feedback, repeat-click protection and actor/permission/editor/selection/source-state cancellation. Older background library status no longer overwrites newer progress/errors. All editable template/save/export behavior remains.
- Affected: `admin.html`, `strategy.js`, new `strategy-lineup-source.js`, `package.json`, new `tests/verify-strategy-lineup-source.mjs`, expanded `tests/verify-attack-defense.mjs`, four build-marker suites and Strategy/handbook/deployment documentation. Captain v58.36; other portal, public and pregame versions are unchanged.
- Targeted tests pass. The actual privately fetched saved source resolves all selected regular/fill-in identities and its existing keeper, completes the real one-click handler and GIF encoder through a synthetic raster adapter, and leaves the original saved state unchanged. Private identities, fixture values and source IDs are omitted from public code/docs. All 27 local suites, module/inline syntax and whitespace checks pass. Browser rendering/device download and authenticated browser saves remain unverified.
- Database: read-only source verification only. No application-data write, SQL migration, schema/RLS/grant, RPC, backend or Edge Function change. Runtime source loading uses the existing captain client and existing policies.

Release summary (same as chat; commit-comment posting unavailable):

**Fixed and deployed: v58.36.** The button now loads the selected game’s fill-ins and recognizes its existing keeper. Your lineup and editable views are preserved. Reload Skor FC once, then try again.

Verified all 10 saved players and GIF encoding; all 27 test suites pass. No player or lineup records changed. [Release](https://github.com/skorsolutions/skor-fc-site/commit/dea2a29660cbb75ccfd0ed433ce8a41037936b4b). Browser/device download remains unverified; release notes are updated because commit-comment posting is unavailable.

# v58.35 — Editable Attack / Defense baseline and one-click GIF (deployed)

2026-11-05 UTC. Source release [`86eae532ff4b4740180eef3b07d24e121fba164c`](https://github.com/skorsolutions/skor-fc-site/commit/86eae532ff4b4740180eef3b07d24e121fba164c) is deployed. Cloudflare build `0979bdee-532a-4cc8-866c-2fd8bb20cd38` succeeded at 07:02:13 UTC and its logs confirm version `6ef62233-7647-4743-963a-a32f5514bd85`. Deployment `23438838-31c7-4863-b198-edf761a81f10` serves that version at 100% production traffic. The exact thirteen-file source set and all uploaded hashes match tested local files; all existing assets are preserved.

- Strategy has a Create Attack ↔ Defense GIF action using the selected current/saved lineup and opponent formation. The Balanced template moves both teams through Defending → Attacking → Return to defending; keepers stay fixed initially and stable identities/jerseys are retained. Source lineups and saved originals are unchanged.
- This is an editable baseline. Drag either team and the ball, add coaching marks, rename/save and download again. The quick action then says Download edited Attack ↔ Defense GIF and reuses those views. Defending/return edits mirror in the original three-step layout; added/reordered steps remain manual. An explicit lineup-source change requests a new baseline. Opponent formation changes preserve SKOR edits. A local previous-draft backup can be restored.
- Show opponents in preview / GIF controls captain board/PNG/GIF visibility without deleting opponent positions. It is a local preference; existing explicit player-event shares and AI retain the complete scenario. Three ordinary physical frames flow through existing normalization, shared strategies, bundle library, role-based reuse, sanitized player animation and opt-in AI context. No automatic save or publication.
- GIF encoding captures immutable title/positions/context/visibility; concurrent exports are blocked and account/role/editor changes stop stale downloads. Account changes reset private recovery/library state.
- Affected: `admin.html`, `strategy.js`, `strategy.css`, new `strategy-attack-defense.js`, `package.json`, new `tests/verify-attack-defense.mjs`, four existing build-marker suites (captain notifications, lineup export, referee card, Strategy animation), `docs/PROJECT-HANDBOOK.md`, `docs/STRATEGY-ANIMATION.md` and this note. Captain v58.35; Player Portal, pregame function and homepage versions are unchanged.
- All 26 local suites pass; module/inline syntax and whitespace checks pass, and existing inline auth/data/save controllers are byte-identical apart from the ready build label. Targeted checks pass actual one-click/editing/save handlers, both-team transformations, all formations/Freeform, keepers, source immutability, defense mirroring, edited-template reuse, opponent hiding, previous-draft restore, shared/bundle reloads, real GIF encoding with synthetic pixels and async session guards. Browser rasterization/device download and real authenticated save remain unverified because of executor browser/socket restrictions.
- SQL/database: none required or performed. No migration, backend/permission/RLS/API, Edge Function or production data changes.

Release summary (same as chat; commit-comment posting unavailable):

**Skor FC v58.35 is live.** Strategy now creates editable Attack ↔ Defense baseline views, with both teams moving. Drag either team and the ball, add coaching marks, then save or download the GIF. Later downloads retain your edits.

All 26 test suites pass; no database changes were needed. [Release](https://github.com/skorsolutions/skor-fc-site/commit/86eae532ff4b4740180eef3b07d24e121fba164c). Browser visual and signed-in save checks remain unverified. Commit-comment posting is unavailable; release notes are updated.

# v58.34 — Strategy-style free movement in Freeform Lineup (deployed)

2026-11-05 UTC. Source release [`3e1f073c6043e640993efcb71ff7b30cbf3c5d4c`](https://github.com/skorsolutions/skor-fc-site/commit/3e1f073c6043e640993efcb71ff7b30cbf3c5d4c) is deployed. Cloudflare build `470a7996-7955-4f45-8639-748e11a78b8d` succeeded at 06:34:32 UTC; its logs confirm version `3561ce7d-9f64-4aa0-a142-a655c32b947d`. Deployment `92d5b16a-1ad3-4854-952a-b129b5de7d39` serves that version at 100% traffic, and the GitHub Workers Builds check is successful. The exact eleven-file source set and all uploaded hashes match tested local files; all previous assets are preserved.

- On-field Freeform / Custom players follow the mouse, pen or finger continuously, using Strategy's Pointer Events/pointer-capture approach. Grabbing the edge of a shirt preserves the grip offset; release commits one position through the existing placement/draft path.
- Tap-to-place, keyboard activation, roster/bench native dragging, standard formation slots and freeform drag-to-bench remain available. A completed drag consumes its release click. Interrupted gestures, rerenders, changed boards/games/accounts/roles and lost capture cancel without a save. Marker-only touch handling lets the rest of the page scroll.
- Existing player keys, names, jersey/keeper/captain metadata, substitutions and shared variation JSON are preserved. Named shared saves, same-name overwrite and Production / Final updates remain explicit. Image preview/PNG/JPG, Strategy import and published renderers use the same freeform percentages; the SVG renderer is unchanged.
- Affected files: `admin.html`, new `lineup-free-move.js`, `package.json`, new `tests/verify-lineup-free-move.mjs`, build-marker updates in the lineup-export/referee/Strategy-animation/captain-notifications suites, `docs/LINEUP-EXPORT.md`, `docs/PROJECT-HANDBOOK.md` and this note.
- Verification: new behavioral suite passes pointer lifecycles, grip offsets, bounds, tap/click handling, cancellation/multi-pointer/stale-context guards, bench movement, real draft normalization, in-memory shared insert/overwrite/reload, actual SVG export and Strategy import. All 25 local suites pass (including the unchanged, hash-verified sanitized referee template); all inline scripts parse, auth/data-access code and the SVG renderer/formation map are byte-identical, and git diff whitespace checks pass. Chromium launch is blocked by executor socket permissions; visual phone/desktop and real signed-in Supabase saves remain unverified.
- SQL/database: none required or performed. No Supabase migration, API/RLS/permission, production application-data or Edge Function change. No private test identities or credentials are added to source/docs. Player Portal, pregame version and homepage remain unchanged.

Release summary (same as chat; commit-comment posting unavailable):

Skor FC v58.34 is live. Freeform Lineup players now move continuously like Strategy with mouse, touch or pen. Tap-to-place, bench movement, saved positions, exports and Strategy import remain connected. All 25 test suites pass; no database changes were needed. Browser visual and signed-in save checks remain unverified. Release: https://github.com/skorsolutions/skor-fc-site/commit/3e1f073c6043e640993efcb71ff7b30cbf3c5d4c. Commit-comment posting is unavailable; this summary is recorded in the release notes.

# v58.33 — Ask captains to confirm unmarked guest attendance (deployed)

2026-11-02 UTC. Cloudflare build `e998d069-9d84-4b84-a26b-1e060e9aa537` succeeded for source release [`7f0296457c5c6d334b0d8ae441f94593dc21c9ce`](https://github.com/skorsolutions/skor-fc-site/commit/7f0296457c5c6d334b0d8ae441f94593dc21c9ce); version `b78b268c-baf3-4b54-942c-b69e91874f5a`, deployment `a49dffcb-16b3-4d82-9982-8f5548727ef7`, is verified at 100% production traffic. Build completed at 2026-11-02 14:04:18 UTC. All 13 source hashes and the exact release file set match checked source; build logs confirm the same deployed version.

- Guest/TEMP cards show confirmed attendance separately from unmarked games and display total completed records. The collapsed card shows a pending-confirmation badge; the open card asks whether the player attended the listed dates instead of implying the confirmed count is the player's entire history.
- Captains can explicitly confirm the listed games Present or review individual Present/Absent/Excused choices. Individual choices default to Unmarked. Opening, refreshing, viewing history or creating/linking a guest does not write attendance. No real historical attendance was confirmed for this release.
- Use existing guarded attendance APIs with fresh-record checks, observed-conflict rejection, bounded explicit game lists, stable retries for unacknowledged writes and fresh receipts for new intentional confirmations. Successful partial saves remain visible; remaining dates stay unmarked. Account, permission, stale-response and closed-dialog guards stop further writes.
- Scope: Captain Guest/TEMP directory and its stats dialog; the player-only record display retains its default behavior. Existing participation eligibility, returning-name pickers, RSVP, jerseys, scores, ledger and fee rules remain. No SQL migration, schema/permission or Edge Function change.
- All 24 local suites and six real-role database rollback suites pass. The live record renders 3 completed records, 1 confirmed and 2 dated questions; its real attendance remains unchanged. All fourteen original application/ledger fingerprints match the pre-test baseline.
- Affected: `admin.html`, `guest-profiles.js`, `guest-profiles.css`, package/test commands, attendance/history/build-marker tests and documentation. Browser visual checks and GitHub commit-comment tooling remain unavailable.

Release summary (same as chat; commit-comment API unavailable):

v58.33 is live. Guest/TEMP cards separate confirmed attendance from unmarked games and ask dated attendance questions. Captains explicitly confirm the listed games or review each one; unanswered dates stay Unmarked. Saved choices synchronize through existing Game Day and match records. All 24 local suites and six database rollback suites passed. No migration or Edge Function change; attendance changes require explicit confirmation. Release: https://github.com/skorsolutions/skor-fc-site/commit/7f0296457c5c6d334b0d8ae441f94593dc21c9ce. Browser visual checks and GitHub commit comments remain unavailable.

# v58.32 — Choose previously used TEMP players without retyping (deployed)

2026-11-02 UTC. Cloudflare build `2aa26a5a-021e-45a7-a4d1-b225829aead6` succeeded for source release [`4b3619d840a8881b218a52df32c2fa563d67bfe2`](https://github.com/skorsolutions/skor-fc-site/commit/4b3619d840a8881b218a52df32c2fa563d67bfe2); version `c9c12ec5-1989-4507-bc26-7e4f55299800`, deployment `37f18e3e-90d5-440e-a2db-d6e29fd140b8`, is verified at 100% production traffic. Build completed at 2026-11-02 02:07:43 UTC. All 14 source hashes and the complete release file set from the previous production base match checked sources; build logs confirm the deployed version.

- Both guest pickers now include reusable profiles and saved TEMP names. RSVP and game-history eligibility do not filter remembered identities. Selecting a saved person fills the name and requires identity confirmation once, rather than typing a new TEMP player from scratch.
- Re-adding a removed guest with the same number reactivates the same match TEMP and immediately refreshes the Lineups roster; both receipt recovery and the active/inventory projection are verified.
- Reuse existing guarded RPCs for reviewed profile/history setup, unused identity linking and match assignment. Existing same-game TEMP IDs are reused; old numbers stay with their own games. Unused identity links never manufacture participation, attendance, fees or RSVP. Full referee names are requested only once when a historical name is incomplete.
- Add a typed match-number option beside physical inventory. Preserve in-progress selection during refresh; clear jersey drafts when switching games. Stable receipts support lost-response retries and partial-setup recovery; account and duplicate guards prevent further unsafe writes.
- One authorized administrative data correction created a reusable guest profile, linked two eligible earlier assignments, and assigned the user-confirmed current-game jersey and Present attendance. The removed unused assignment stays untouched; all original TEMP identities/numbers, RSVP, events, lineups and ledger fingerprints are preserved. Private identity details are excluded from this public note.
- All 23 local suites and six database rollback suites pass. The live returning selector contains two reusable profiles and four previous names, with the corrected person shown once.
- Affected: `admin.html`, `guest-profiles.js`, package/test commands, returning/history/lineup/build-marker tests and documentation. No SQL migration, schema/permission or Edge Function change. Browser visual checks and commit-comment tools remain unavailable.

Release summary (same as chat; commit-comment API unavailable):

v58.32 is live. Both guest pickers now reuse saved TEMP names without retyping; jerseys stay with their game and RSVP is not required. Roster, Lineups, attendance/history and exports keep stable identities. The authorized guest setup is complete. All 23 local suites and six database rollback suites passed; no migration or Edge Function change. Release: https://github.com/skorsolutions/skor-fc-site/commit/4b3619d840a8881b218a52df32c2fa563d67bfe2. Browser visual checks and GitHub commit comments remain unavailable.

# v58.31 — Require participation evidence for guest match history (deployed)

2026-11-02 UTC. User approved deployment. The new database migration is applied and verified; frontend production deployment is verified.

- Diagnosis: a removed guest was absent from the actual CTM Final lineup, with no official personal events/MOTM, but persisted on three old draft benches. The previous technical-reference test incorrectly retained a saved-game card. Private identities are omitted here.
- Use exact Final/Production field/bench selection or confirmed Present/official player/assist event/MOTM evidence for guest history. Profile creation, active availability, drafts and other metadata alone do not qualify. Reusable profiles, original TEMP IDs, saved plans, jerseys, stats, attendance and payments are retained.
- The directory moves unused entries into a closed, uncounted section without game-link actions. Shared completed-match queries and guest portal history use the same eligibility. Upcoming assigned match access and regular roster records remain compatible. Removing a TEMP or changing/deleting a Final lineup refreshes the directory immediately.
- Affected: `admin.html`, `guest-profiles.js`, controller/history/build-marker tests, prepared SQL and a dedicated post-approval database fixture. No Edge Function change. Additive console participation_version 1 requires explicit history_eligible flags; existing history_version 1 remains compatible.
- All 22 local suites pass, including actual immediate-removal refresh and active/inactive draft-only exclusions. All six database rollback suites now pass.
- Applied exact approved SQL: `docs/sql/GUEST-PARTICIPATION-RECORDS.sql` (SHA-256 `e9a91a21621f655cc2a1ccf34d10795f6247c283e93e15f23c3325ef14f8bbe8`). It adds private guarded evidence helpers and replaces the existing console/completed-record/guest-portal/import functions. Exact approved migration `20261102005325 fix_guest_participation_records` is applied (SHA-256 `e9a91a21621f655cc2a1ccf34d10795f6247c283e93e15f23c3325ef14f8bbe8`), with seven matching live function bodies and verified role ACLs. Six real-role rollback suites pass, including guest participation, atomic history import, guest portal/promotion/dues, optional numbers, post-match and match-record regressions. All 14 original application/ledger fingerprints match; no new advisor notices. Live captain readback excludes the reported draft-only guest and classifies ten unlinked entries as four eligible saved games across three names plus six unused entries. No real records were deleted or rewritten. Cloudflare build `22ba046a-5965-4389-b571-d15ad3de340e` succeeded for source release [`cfaeda74b931a8b3f013feb90749ae33d3f60023`](https://github.com/skorsolutions/skor-fc-site/commit/cfaeda74b931a8b3f013feb90749ae33d3f60023); version `0e3b0769-851a-48d0-b2f0-c3dbe013a90e`, deployment `52888387-8340-41a9-b5e5-3e6553d76de2`, is verified at 100% production traffic. Build completed at 2026-11-02 00:56:22 UTC. All 17 source hashes and the exact release file set match checked source; build logs confirm the same deployed version. Player Portal remains v58.28, pregame version 16 and homepage v58.15. Browser visuals and commit-comment creation remain unavailable.

Release summary (same as chat; commit-comment API unavailable):

v58.31 is live. Created-only and draft-only TEMP entries no longer create match history across Roster, Lineups and Player Portal. Removal refreshes immediately; confirmed attendance, official stats, jerseys and payments are preserved. The approved database migration is applied; 22 local suites and six database rollback suites passed, with original data unchanged. Release: https://github.com/skorsolutions/skor-fc-site/commit/cfaeda74b931a8b3f013feb90749ae33d3f60023. Browser visual checks and GitHub commit comments remain unavailable.

# v58.30 — Guest history root fix (deployed)

2026-11-02 UTC. User approved deployment. Exact migration `20261102001635 fix_guest_history_and_canonical_assignments` is applied; frontend production deployment is verified.

- Previous TEMP players now have one create-profile/link-history action pair per person. One reviewed atomic save links selected saved games, preserving each exact TEMP identity and jersey. Games are read-only history rows; linking does not mark attendance.
- Unique saved-game counts exclude removed unused rows. The latter remain in a default-closed archive; referenced inactive records stay visible. Active/referenced conflicts require review rather than automatic merging. Read-only live classification confirms 10 raw records become 8 saved game assignments across five names, with two removed unused records retained separately.
- Lineups uses reusable profiles; deliberate re-add reuses a canonical game assignment. Server guards reject stale history, conflicting assignments, duplicate selected games, unsafe same-name creation and the old direct TEMP INSERT bypass. Exact retry receipts and captain/account/dialog guards are retained.
- Affected: `admin.html`, `guest-profiles.js`, `guest-profiles.css`, history/controller/lineup tests, build-marker tests and workflow documentation. Player Portal, exports, keeper/match jersey contracts, Strategy, AI and ledger schemas remain compatible.
- All 22 local suites pass, including actual mounted atomic history handlers, archive counts, retry/account guards, Lineups assignment, referee/keeper/export and connected feature regressions.
- Applied the exact approved SQL in `docs/sql/GUEST-HISTORY-ROOT-FIX.sql` (SHA-256 `9dbc5cd1433a3e984d5dbcfa38ab6c46e3fb7c8536debffc068cfcd4225d80c1`), with a byte-identical versioned migration. Five stored bodies/ACLs match; five real-role rollback suites pass, including physical inventory assignment/preservation/clearing and anonymous/noncaptain boundaries. All 14 original application/ledger fingerprints match. No new advisor notices, real profile/link/promotion/attendance/ledger changes or Edge Function deployment. Browser visuals and commit-comment creation remain unavailable. Cloudflare build `ccbcc978-57af-475e-bef4-46b440580d8f` succeeded for source release [`53f8c34bec63a1cab2d9b4401dec9a15dd752fcf`](https://github.com/skorsolutions/skor-fc-site/commit/53f8c34bec63a1cab2d9b4401dec9a15dd752fcf); version `8aac1b71-2e36-424f-9193-a0093c13f56b`, deployment `ee3d16e7-4c8b-4a0c-83f5-85e9f9078093`, is verified at 100% production traffic. Build completed at 2026-11-02 00:20:47 UTC. All 17 source hashes and the exact release file set match checked source; build logs confirm the same deployed version. Player Portal remains v58.28, pregame version 16 and homepage v58.15.

Release summary (same as chat; commit-comment API unavailable):

v58.30 is live: one create/link action per guest, unique saved-game counts, archived unused duplicates, and reusable match assignments across Roster and Lineups. Attendance, portal history, jerseys and payments remain connected. The approved database migration is applied; 22 local suites and five database rollback suites passed, with existing data unchanged. Release: https://github.com/skorsolutions/skor-fc-site/commit/53f8c34bec63a1cab2d9b4401dec9a15dd752fcf. Browser visual checks and GitHub commit comments remain unavailable.

# 2026-11-01 — Data-only correction of confirmed TEMP name variants

- The user explicitly confirmed two short-name/full-name pairs refer to the same people and requested that each pair appear together. Only the two exact historical inactive TEMP rows' display names and update timestamps were changed to their existing full-name spellings; private identities/IDs are omitted from this public note.
- Independent readback confirms the directory now groups the same ten unlinked entries under five saved names. Target IDs, match IDs, jersey numbers, physical inventory assignments, created metadata and active flags are unchanged. All other TEMP rows, every official event and all saved lineup JSON match their baseline fingerprints.
- No deletion, profile creation/linking/promotion, paid-status change, schema migration, application/Edge Function code change or application release. Captain remains v58.29. Grouping is the existing saved-name presentation; historical records remain separately reviewable for profile linking.

# v58.29 — Show previous TEMP appearances in the guest directory (deployed)

- Fixes the one-profile-only view by adding a separate Previous TEMP players section under reusable profiles. All unlinked saved appearances appear, grouped by saved name for browsing, with each exact game and jersey. Grouping never establishes identity. Profile filters do not hide the section; counters distinguish reusable profiles from appearances needing links and opened groups survive refresh.
- Create profile prefills the existing name and lets a captain review the full name/email. The permanent number stays TBD. The next dialog explicitly reviews one saved appearance with the new profile selected and an unchecked confirmation. Link to existing profile reuses enabled guest/promoted profiles for additional games. A successful link opens the profile for Games & stats or Add to regular season; known same-game identity conflicts are excluded before submit and retain server enforcement.
- No automatic name/jersey matching, profile/link/promotion, historical data rewrite or paid-status change occurs on deployment. Stable source TEMP/match/profile keys and the existing API preserve jerseys, inventory bindings, saved lineups, stats and ledger history. Separate create/link saves retain stable IDs and per-appearance request IDs for retry. Stale reads, busy/viewer actions, unchecked reviews, closed/switched dialogs and account changes are guarded; account reset clears private dialog contents/errors. Native disclosures/buttons wrap on mobile with 44px targets and visible focus.
- **Affected files (12):** `admin.html`, `guest-profiles.js`, `guest-profiles.css`, `package.json`, `tests/verify-previous-temp-directory.mjs`, four build-marker suites (captain notifications, lineup export, referee card and Strategy animation), `docs/GUEST-PROFILES.md`, `docs/PROJECT-HANDBOOK.md` and this note. Captain v58.29; Player Portal stays v58.28 and homepage v58.15. Existing player/guest portal controller interfaces remain compatible.
- **Verification:** All 22 local suites pass. The new suite executes grouping/escaping/empty states, actual mounted directory/dialog/create/link handlers, unchecked review rejection, existing profile-card links, multiple appearances on one profile with original numbers, exact lost-response retry, disclosure/filter preservation, permission/stale/busy/dialog/account races, private cleanup and mobile controls. The core auth/controller/RPC implementation is byte-identical. A read-only live snapshot rendered every current unlinked entry: 10 appearances across 7 saved-name groups, 10 Create and 10 Link actions, and zero missing game labels. No private historical names or player contacts are added to source/docs. Browser visuals and real signed-in browser actions remain unverified.
- **SQL/backend:** No migration, database/Edge Function/grant/RLS/RPC source change or production application-data mutation. Existing protected guest APIs already return all legacy entries and enforce reviewed exact linking. Pregame stays version 16. No actual identities were created/linked/promoted for verification.
- **Live status:** Cloudflare build `61541286-ec52-4a89-a7ed-ebe43a5ee3bb` succeeded for source release [`4fa3837e0c39226d3c1f039d7ab4d0839f4fb11d`](https://github.com/skorsolutions/skor-fc-site/commit/4fa3837e0c39226d3c1f039d7ab4d0839f4fb11d); version `f2cc5026-03e6-446e-89cc-12d4fa3d4498`, deployment `c9268326-0c50-4f32-b4de-282302ef267f`, is verified at 100% production traffic. Build completed at 2026-11-01 20:37:58 UTC. All 12 source hashes and the exact release file set match checked source; build logs confirm the same deployed version. Published from main `cb666d4f140c54b243ef0fe33b4c59e311b2542d`. No deployment retry, database action or automatic profile/link/promotion was needed. A documentation-only follow-up records this evidence. Connected tools cannot create commit comments.

Release summary (same as chat handoff; commit comments are unavailable):

Deployed **v58.29**.

Refresh **Roster → Guest / TEMP directory**. **Previous TEMP players** now lists the older unlinked entries by saved name and game.

Expand a name → **Create profile** or **Link to existing profile** → confirm the appearance. Then use **Add to regular season** from that profile.

All 22 test suites passed. No database or Edge Function changes; production is verified at 100% traffic.

[Release](https://github.com/skorsolutions/skor-fc-site/commit/4fa3837e0c39226d3c1f039d7ab4d0839f4fb11d)

Browser visuals remain unverified. Release notes are saved; commit comments are unavailable.

# v58.28 — Optional permanent numbers and saved match jerseys (deployed)

- Implements the approved pending-number workflow: Guest / TEMP directory → Add to regular season and the regular roster form allow a blank permanent number. Public Squad/Players and the regular Player Portal show TBD. No actual player is promoted or renumbered by preparing/deploying this feature. Approved login, exact historical guest aliases, stats and ledger history stay on the same identity; no Paid status is invented.
- Lineups has a full-width default-closed Match jersey numbers disclosure, outside the compact player rail. Choose an unused number for a selected regular player; native controls wrap on phones, keep 44px targets and viewer guards, reject collisions with the current squad/active TEMP entries and ignore stale renderer controls. It records a number in saved lineup JSON; it is not physical inventory custody/reservation. Regular players do not receive TEMP tags for borrowed jerseys.
- `state.matchJerseys` snapshots the effective number at browser-draft, shared-save and export/getState boundaries, preserves explicit TBD/older assignments after later permanent-number changes, and clears on cross-game copy. Old snapshots retain their prior fallback. The shared bounded/prototype-safe helper feeds primary/keeper pairs, lineup PNG/JPG, referee PDF/Excel (number required), public/Crowd/Player event lineups, Captain event selection, Strategy import/reuse and approved AI lineup context. Event options carry stable roster keys even when two people share a name and no number. Original events/clock fields are not rewritten.
- Public aggregate results add the already-public roster key and group same-name TBD players separately without exposing contacts or match scores. Private post-match people resolves this game's published jersey map with bounded integer parsing. Existing publication, clock, attendance, fee and identity/security contracts remain.
- **Affected files (30):** `admin.html`, `docs/GUEST-PROFILES.md`, `docs/OPTIONAL-SQUAD-NUMBERS.md`, `docs/PROJECT-HANDBOOK.md`, `docs/deployment-notes.md`, `docs/sql/OPTIONAL-SQUAD-NUMBERS.sql`, `gameday.html`, `guest-profiles.js`, `match-jerseys-editor.js`, `match-jerseys.js`, `matches.html`, `package.json`, `player-portal.html`, `players.html`, `ref-game-card.js`, `squad.html`, `strategy.js`, `supabase/functions/generate-pregame-talk/index.ts`, `supabase/functions/generate-pregame-talk/match-jerseys.js`, `supabase/migrations/20261101193858_allow_optional_squad_numbers.sql`, `team-dues.js`, `tests/verify-captain-notifications.mjs`, `tests/verify-keeper-plan.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-optional-squad-numbers-db.sql`, `tests/verify-optional-squad-numbers.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `tests/verify-sub-wave-plan.mjs`, `tests/verify-team-dues.mjs`. Captain/Player Portal v58.28 frontend is deployed; homepage remains v58.15. The server-version migration is byte-identical to the approved SQL.
- **Verification:** All 21 local suites pass, including actual editor selector/write-guard behavior, 99-number/history roundtrips, native TBD/assigned controls, identical-name event keys, pending referee rejection, keeper pairs, Strategy/public/Crowd adapters, separate public stats and actual sanitized AI projection. Existing guests/dues, keeper/export, wave, privacy, clock/alarm, strategy reuse, notifications and equipment/activity suites pass. Six page structures/local script resources and 545 unique Captain IDs are checked; the browser/Edge match helper is byte-identical. A read-only PostgreSQL execution of the new aggregate separates two Alex/TBD identities with three goals across different worn numbers. The actual new private SELECT is planned (34 lines) and a read-only fixture resolves assigned 18, explicit null and invalid 100 correctly. No DDL or application records were written. Browser visuals and actual signed-in browser saves remain unverified.
- **Approved database deployment:** `docs/sql/OPTIONAL-SQUAD-NUMBERS.sql`, SHA-256 **`d1c1be86e567df8df039ed67cfa4510898794f2dcef299a9703e807354a174d3`**. Drop only `roster_regular_jersey_required`, retain numeric 1–99 CHECK/active unique index, replace existing guarded `manage_guest_profile(text,jsonb)` to allow blank/missing promotion numbers, replace aggregate `get_public_player_season_stats()` and private `post_match_people(uuid)`. Existing roles/ACLs, empty search paths, privacy scope, idempotency and other function behavior stay. No new tables, grants or auto-generated historical data. The user explicitly approved the exact SQL and protected function deployment. Applied as `20261101193858 allow_optional_squad_numbers`; all three stored function bodies match exactly. The obsolete required-number constraint is absent while the numeric CHECK and active unique index remain. The promotion RPC remains authenticated-only with its server captain guard; the private helper has no client execution grants and the public aggregate retains its original intended public grants.
- **Verified Edge deployment:** `generate-pregame-talk/index.ts` with unchanged `keeper-plan.js` and byte-identical new `match-jerseys.js`, version 16 is ACTIVE with JWT verification and exact readback of all three packaged files. Only approved lineup context gains resolved match numbers. No caller identity, prompts' privacy restrictions, key/configuration, payment or contact exposure change.
- **Production baseline:** 22 roster identities, 87 official events, 45 lineup variations, 20 protected opening-paid memberships, one guest profile and one exact guest-match link. Aggregate fingerprints were captured for post-approval preservation checks. No roster/profile/payment/lineup repair or mutation was performed. Prepared source is based on production main `130574ca6e93f65549b1cc55c22a7e31babf8b22` (v58.27 docs follow-up).
- **Database verification:** The new actual real-role fixture passes two TBD promotions (blank/missing), taken-number rejection, original approved account transition from guest to regular portal, exact historical alias/stat preservation, distinct same-name public aggregates and regular post-match jersey resolution. Existing guest-profile, post-match-entry and player-match-record real-role rollback suites also pass. All test identities/promotions/lineups/events/login rebinding roll back; all six original counts/fingerprints match. No actual player was promoted/renumbered and all 20 opening-paid memberships remain. No post-approval SQL changes were needed.
- **Advisors:** No feature-related security ERROR or missing FK/index is introduced. Existing intended [public aggregate SECURITY DEFINER](https://supabase.com/docs/guides/database/database-linter?lint=0028_anon_security_definer_function_executable) and [authenticated guarded API](https://supabase.com/docs/guides/database/database-linter?lint=0029_authenticated_security_definer_function_executable) warnings remain; exact role/grant checks and real noncaptain denials pass. Existing unrelated public_roster/public_fields definer-view ERROR, legacy auth/search-path/RLS/performance notices remain outside this release; no extra grants or DDL were added.
- **Live status:** Cloudflare build `a60255c6-ec07-41c2-9c17-5ee911c9e5fa` succeeded for source release [`4196c7a14c031ee12a220b4d814004edfd4b0884`](https://github.com/skorsolutions/skor-fc-site/commit/4196c7a14c031ee12a220b4d814004edfd4b0884); version `f9758b21-de0c-41b5-bb5c-ddaa4ef5d443`, deployment `5023f189-ac1c-4bbd-99bb-9656bb9dd119`, is verified at 100% production traffic. Build completed at 2026-11-01 20:07:29 UTC. All 30 source blob hashes and the exact release file set match checked source. The build log confirms the same deployed version. The approved database migration and JWT-protected pregame version 16 are deployed and verified. No retries, unapproved follow-up SQL, actual player promotion/renumbering or persistent fixture records were needed. A documentation-only follow-up records this evidence. Connected tools have no GitHub commit-comment creation capability.

Release summary (same as chat handoff; commit comments are unavailable):

Deployed **v58.28**.

- **Roster → Guest / TEMP directory → Add to regular season:** leave the permanent number blank for **TBD**.
- Public Squad and Player Portal show **TBD** until a permanent number is assigned.
- Assign borrowed jerseys under **Lineups → Match jersey numbers**. Past assignments and regular-player status are preserved.

Game Day, exports, Strategy and pregame AI use the saved match number.

All 21 local suites and four database suites passed. The approved migration and protected function update are live; production is verified at 100% traffic.

[Release](https://github.com/skorsolutions/skor-fc-site/commit/4196c7a14c031ee12a220b4d814004edfd4b0884)

Browser visual checks remain unverified. Release notes are saved; commit comments are unavailable.

# v58.27 — Starter identity and rolling sub-wave choices (deployed)

- Implements the approved plan in Captain Portal → Lineups → Planned Substitutions. Gold chips and a visible Started badge identify the original starters, including when they come off and later return. Bench players never receive a false starter label.
- Players In comes only from the projected bench; Players Out only from the projected field before each wave. The first wave uses the starting lineup/bench, and later waves carry the valid changes across halves. Selections use stable IDs, including guest/TEMP identities and Freeform positions.
- Complete equal-count eligible swaps alone affect the projected bench and first-half coverage. Stale, duplicate, cross-side or incomplete selections remain visible for review and removal after reordering or lineup edits. Subsequent waves explain earlier issues. Drafts remain saveable; publication, Final overwrite/update and gameplan image downloads require correction. Explicit player removal/Absent and Clear Pitch retain their prior clearing behavior.
- **Affected files (12):** `admin.html`, `sub-wave-plan.js`, `package.json`, `tests/verify-sub-wave-plan.mjs`, `tests/verify-saved-variations.mjs`, four build-marker suites (captain notifications, lineup export, referee card, Strategy animation), `docs/SUB-WAVES.md`, `docs/PROJECT-HANDBOOK.md` and this note. Captain v58.27; Player Portal v58.25 and homepage v58.15 remain unchanged. Existing save shape, canonical field, keeper pairs/notes, image renderer, referee/Strategy/public/Crowd behavior and Game Day timing are preserved.
- **Verification:** New behavioral suite passes 200 rolling 16-wave plans, both-half field/bench membership/count invariants, starter/TEMP/Freeform identity, legacy/JSON persistence, invalid/reordered/duplicate/incomplete waves, actual editor chip rendering/selection/revalidation, first-half coverage and publication/export guard contracts. All 20 local suites pass, including the existing saved-variation handlers and real save-helper draft/Final overwrite behavior. All 12 source hashes/exact commit file set and the production version are verified. Actual browser visuals and signed-in interactions remain unverified.
- **SQL/backend:** No migration, schema/grant/RLS/RPC/Edge Function change is required or performed. No production lineup, match, attendance, ledger or other application data is edited during verification. This release continues using the existing lineup JSON persistence and existing approved publication APIs.
- **Live status:** Cloudflare build `328e3687-fa4d-4282-918d-bdf1f2b82baf` succeeded for source release [`45d391f68ad61499b05325e3152e44bf3caa7656`](https://github.com/skorsolutions/skor-fc-site/commit/45d391f68ad61499b05325e3152e44bf3caa7656); version `117bf24c-cbb6-4def-8fcc-e541a789e5b4`, deployment `5600e072-0bdf-466d-9251-3c8181f54809`, is verified at 100% production traffic. Build completed at 2026-11-01 01:21:40 UTC. All 12 source blob hashes and the exact release file set match checked source. Source release was published from `38b6d2d3d7b0a6c5344f1adcd384787201988d4a`. A documentation-only follow-up records this evidence. No deployment retry or database action was needed. Connected tools have no commit-comment creation operation.

Release summary (same as chat handoff; commit-comment creation is unavailable):

Deployed **v58.27** in **Captain Portal → Lineups**.

- Original starters keep a gold **Started** label when subbed out or selected to return.
- **Sub IN:** bench players only. **Sub OUT:** players on the field only.
- Choices update through later waves and across halves. Invalid selections show a correction message; unfinished drafts can still be saved.

All 20 test suites passed. Existing Game Day and export formats are preserved. No database changes. Production is verified at 100% traffic.

[Release](https://github.com/skorsolutions/skor-fc-site/commit/45d391f68ad61499b05325e3152e44bf3caa7656)

Browser visual checks remain unverified. Release notes are saved; the connector cannot post commit comments.

# v58.26 — Record both halves after the game (deployed)

- Implements the approved mobile draft in Game Day → Record Event → Record after game. Expand either half, add roster or match guest/TEMP players, set goals/yellow/red counts, select an assist for each goal (including distinct No assist and Unknown), enter opponent goals and save both halves together. Short names, TBD jerseys and stable keys preserve guest identity. Per-half and final score summaries respect home/away order and existing own goals.
- Existing supported events load as desired totals. Only actual new/corrected/removed events are submitted. Manual identities, own goals, fouls and opponent cards stay in the official log, are listed and remain in totals. Original live event IDs/sequence/source/actor/date/time and unchanged name/match-jersey fields survive assist corrections. New post-match entries explicitly have no official minute, even when a first-half clock exists. Mark Final defaults on; it stops an existing clock at actual elapsed value and does not create one or set an invented 90 minutes. Attendance stays separate.
- One guarded captain RPC saves the reviewed diff atomically, checks canonical participant scope/self assists and target match, rejects future games and stale event/match/clock revisions, and stores a private idempotency receipt. Unchanged retries return the original result. Ordinary single-event writers share the match lock; serialization/deadlock errors require reload/review. Player/guest/viewer/anonymous access is denied by explicit server guards. Existing official event consumers feed personal/guest records, season totals and AI event context; public goal privacy/publication gates remain.
- **Affected files (16):** `admin.html`, `post-match-entry.js`, `post-match-entry.css`, `package.json`, `docs/POST-MATCH-ENTRY.md`, `docs/sql/POST-MATCH-ENTRY.sql`, `docs/GAME-DAY-CLOCK.md`, `docs/PROJECT-HANDBOOK.md`, this note, `tests/verify-post-match-entry.mjs`, `tests/verify-post-match-entry-db.sql`, `supabase/migrations/20261026194953_add_post_match_event_entry.sql` and four build-marker suites (captain notifications, lineup export, referee card and strategy animation). Captain v58.26 is live; Player Portal remains v58.25 and homepage v58.15. No Player Portal or Edge Function source changes.
- **Pre-approval verification:** All 19 local suites pass. The new suite executes 200 ID-preserving counter reconciliations, half/own-goal/assist/card totals, legacy assists, TBD TEMP identities, exact retries, overlapping saves, account/match/role changes, failures/conflicts, actual mobile dialog render/interactions, official log labels, inline scripts and document nesting. Existing keeper/export, score privacy, clock/alarm, guest/dues, player record, strategy, equipment/activity, notifications and layout regressions pass. Actual participant/revision/editor SELECT bodies pass read-only PostgreSQL planning (59 plan lines); no DDL, fixtures or existing records were written. A baseline records 77 original official events and all 20 Fall paid memberships plus match/clock/attendance digests. Browser visual and signed-in interaction remain unverified.
- **Approved migration:** The user explicitly approved database deployment. Exact `docs/sql/POST-MATCH-ENTRY.sql` SHA-256 **`df33466f470006b0772309b5078ad5fd3b0c1493d3aba690741872ebd5944b16`** is applied as **`20261026194953 add_post_match_event_entry`**; the server-version migration file is byte-identical. All six stored function bodies match approved source. The request table has RLS/no anon or authenticated SELECT; internal helpers and anonymous public RPC execution are revoked. Both guarded public RPCs have intentionally authenticated execution and empty search paths. The private owner-privilege lock trigger covers unpublished matches without granting callers mutation access. Existing clock trigger still stamps new live events.
- **Database verification:** The new real-role rollback fixture passes atomic both-half saves under an existing first-half clock, new null retrospective times, original live time/jersey/name preservation, exact retries, changed retry rejection, stale revisions, all-or-nothing validation, cross-match TEMP rejection, protected own goals, reviewed removal, regular and linked guest stats, Final without creating a clock, and anonymous/player/private-audit denials. One test-only ambiguous variable was qualified before the successful rerun; approved production SQL did not change. Existing player-match-record and guest-profile rollback suites also pass. All five normalized original fingerprints (events, matches, clock sessions, attendance and opening paid memberships) match. All 77 original events and 20 Fall paid records remain; zero request receipts or fixtures persist.
- **Advisors:** No new feature-related ERROR or uncovered FK. Two intentionally authenticated guarded RPCs yield [SECURITY DEFINER WARN](https://supabase.com/docs/guides/database/database-linter?lint=0029_authenticated_security_definer_function_executable); actual role denials and search paths are verified. The private request table yields expected [default-deny RLS INFO](https://supabase.com/docs/guides/database/database-linter?lint=0008_rls_enabled_no_policy), with expected unused new-index INFO. Existing unrelated view/auth/RLS project notices remain outside this release. No follow-up DDL or Edge Function deployment was needed.
- **Live frontend:** Cloudflare build `26aa2c69-1a76-40a0-bd4e-f27c369fe196` succeeded for source release [`afda6e1e915a4c0c0869f7205525f7bdc8bc3bb9`](https://github.com/skorsolutions/skor-fc-site/commit/afda6e1e915a4c0c0869f7205525f7bdc8bc3bb9); version `c027a66f-b8ea-4e28-947b-6d743d6f5ee8`, deployment `e80d5938-76c7-4fb8-8097-c6917da55143`, is verified at 100% production traffic. All 16 source blob hashes and the exact release file set match checked source. Build completed at 2026-10-26 20:27:47 UTC. No deployment retry or follow-up DDL was required. The request table remains empty and all verification fixtures rolled back. A documentation-only follow-up records verification. Browser visual/signed-in interaction and connected commit-comment creation remain unavailable.

Release summary (same as chat handoff; commit-comment creation is unavailable):

Deployed **v58.26**.

Open **Captain Portal → Game Day → Record after game**.

Enter both halves’ goals, assists and cards, then tap **Save all events**. No clock start needed. Existing events and live timestamps are preserved, and stats update from the official log.

The approved migration, 19 local suites and database checks passed. Production is verified at 100% traffic.

[Release](https://github.com/skorsolutions/skor-fc-site/commit/afda6e1e915a4c0c0869f7205525f7bdc8bc3bb9)

Browser interaction remains unverified. Release notes are saved; the connector cannot post commit comments.

# v58.25 — Reusable guest/event profiles and participation fees (deployed)

- Adds a separate Guest / TEMP directory with reusable identities, optional approved email, event-only participants, game assignments and match-specific jerseys that may stay TBD while planning. Captain-reviewed historical TEMP links preserve exact lineup/event keys. Promotion retains profile/login/history and reviews regular squad number, joining date and individual season dues.
- A separate guest portal shows assigned published games, own completed-match records, RSVP, feedback/private captain replies and own ledger balances. Tagged event guests appear in Game Day RSVP/attendance before a match jersey is assigned. Guests cannot use regular team equipment/activity APIs. Final / Production lineup and explicit reviewed strategy sharing gates remain. Existing keeper pairs, referee validation and TEMP/keeper notes are preserved.
- Payments gains a late-joiner calculator with editable game counts, joining-date suggestions, optional fixed one-time costs, old/new dues and receipt/balance review. Individual charges stay outside later shared-cost recalculations; the finalization review explicitly shows them preserved. Membership changes show an explicit editor reload action while retaining unfinished drafts.
- Guest fee proposals default off. Captains can enable a season rate/date, review confirmed Present appearances in completed linked games, assign a fee/waiver or append a reversal. Season totals retain mixed partial receipts and audit history. Optional promotion consolidation reverses earlier guest charges while keeping receipts. Collected guest fees can be copied into a future Run Numbers contribution as planning only. No processor or automatic charges are added.
- **Affected files (21):** `admin.html`, `player-portal.html`, `team-dues.js`, `guest-profiles.js`, `guest-profiles.css`, `guest-portal.js`, `package.json`, `tests/verify-guest-profiles.mjs`, `tests/verify-guest-profiles-db.sql`, six existing suites (dues, captain notifications, lineup export, referee card, score privacy and strategy animation), `supabase/migrations/20261025000902_add_guest_profiles_and_participation_dues.sql`, `docs/GUEST-PROFILES.md`, `docs/sql/GUEST-PROFILES.sql`, `docs/TEAM-DUES.md`, `docs/PROJECT-HANDBOOK.md` and this note. Captain and Player Portal v58.25 are live; public homepage stays v58.15.
- **Pre-approval verification:** All 18 local suites pass. New tests execute 600 proration boundary cases; fee attendance/date/duplicate/promotion eligibility; collection caps/reversals; individual-charge preservation in shared-assignment previews; actual controller concurrency, account changes, stale/error/permission states; loading-order guards; SQL boundary contracts; document nesting and inline script parsing. Actual captain/guest portal SELECT shapes pass read-only PostgreSQL planning against typed empty new-table CTEs. The new balance function's actual SELECT body passes six read-only fixtures (opening paid, shared partial, guest partial, waiver, consolidation and credit). No fixture rows or DDL were written. Browser visual/signed-in interaction remains unverified.
- **Approved database deployment:** On 2026-10-25 the user approved the exact migration. `docs/sql/GUEST-PROFILES.sql` SHA-256 **`297d620a73f7883087ebfd9f76310434717e7df7463b05231cec9ee537109ee7`** is applied as **`20261025000902 add_guest_profiles_and_participation_dues`**; the checked-in server-version migration is byte-identical. All 20 stored function bodies match approved source. Five new private tables have RLS and no direct anon/authenticated SELECT; internal helpers and anonymous new RPC execution are revoked. Guarded own/captain APIs intentionally have authenticated execution and empty search paths.
- **Database verification:** The new rollback-only real-role fixture passes guest creation/retry, verified identity claim, unknown jersey, exact TEMP stats, unnumbered event-participant attendance/waiver, game access boundaries, fee defaults/eligibility/duplicates, mixed partial receipts, proration/consolidation, promotion with preserved login/history/receipts, shared-assignment preservation and anonymous/private-table denials. Existing ledger and Final-event-content rollback fixtures also pass. Five original table-data digests (roster normalized for the new flag, original opening memberships normalized for allocation mode, matches, lineups and events) and baseline counts match. All 20 Fall paid memberships and 21 existing roster identities are unchanged. All new guest tables remain empty; no profiles, charges, settings, receipts or links were seeded. No additional DDL or Edge Function change.
- **Advisors:** No new feature-related ERROR or missing FK index. Seven intentionally authenticated guarded RPCs produce [SECURITY DEFINER warnings](https://supabase.com/docs/guides/database/database-linter?lint=0029_authenticated_security_definer_function_executable); real-role denial tests and empty search paths are verified. Five new private tables produce expected [default-deny RLS INFO](https://supabase.com/docs/guides/database/database-linter?lint=0008_rls_enabled_no_policy); unused new-index INFO is expected. Existing unrelated project view/auth/RLS notices remain outside this release. The prior event-share covering-index notice is resolved.
- **Live frontend:** Cloudflare build `72f15b5c-05dc-42a1-9db3-9186249197c9` succeeded for source commit [`28db5868872aa55a0ab8628bbcfe9e6d41f9da37`](https://github.com/skorsolutions/skor-fc-site/commit/28db5868872aa55a0ab8628bbcfe9e6d41f9da37); version `a39b4760-36a9-4ad5-8d0c-a2d3bc1b688f`, deployment `4c2d4660-9c5f-4acf-ac40-ac0811c4491c`, is verified at 100% production traffic. All 21 source blob hashes and the exact release file set match the checked source. Build completed at 2026-10-25 00:13:13 UTC. No deployment retry or follow-up DDL was required. All three real-role fixture suites rolled back; no fixture data persists. Browser visual/signed-in interaction and connected commit-comment creation remain unavailable. A documentation-only follow-up records this verification.

Release summary (same as chat handoff; commit-comment creation is unavailable):

Deployed **v58.25** to the Captain and Player Portals.

- Guest/TEMP and tournament profiles support match jerseys, game history and promotion to the regular roster.
- Payments includes optional attendance-based guest fees and a late-joiner calculator, synced with player balances.
- All **20 Fall 2026 paid records** are preserved. Guest fees start **off**.

The approved migration, 18 local test suites and database access/payment checks passed. Production is verified at 100% traffic.

Open **Roster → Guest / TEMP directory** or **Payments → Participation & guest fees**.

[Captain Portal](https://skorfc.net/admin.html) · [Release](https://github.com/skorsolutions/skor-fc-site/commit/28db5868872aa55a0ab8628bbcfe9e6d41f9da37)

Browser interaction remains unverified. Release notes are saved; the connector cannot post commit comments.

# v58.24 — Team dues ledger and event participation (deployed)

- Replaces the Payments placeholder with participant balances, itemized budgets, private Run Numbers scenarios, side-by-side comparison and an explicit old/new dues review before assignment. Redistributed percentage discounts and deterministic cent rounding cover the full participant budget. Later assignments append adjustments without losing receipts.
- Records multiple confirmed external installments across Venmo, Zelle, Cash App, Cash and Check, with dates/methods/recorder. Refunds and reasoned void corrections retain audit history; retry IDs prevent duplicate receipts. No money is transferred through the app.
- Roster badges, Dashboard current-season owing count and Player Portal balances read the same ledger. Event groups/tags select participants, including unclaimed profiles, and link published games. Final / Production lineups appear for tagged players regardless of payment status. Reviewed player-ready animation shares exclude captain notes/AI context and support read-only step/play/local GIF export. Existing Strategy AI publication remains separate.
- Fall 2026 is initialized for the privately reviewed 20 active roster identities, confirmed paid without fabricated amounts/methods. The atomic initialization checked the exact roster identity list and is recorded as an approved administrative action, without impersonating a named captain. Initial private payment instructions are supplied only to the database, never the public repository. Future arrivals do not inherit paid status.
- **Affected files (18):** `admin.html`, `player-portal.html`, `team-dues.js`, `team-dues.css`, `event-animation.js`, `package.json`, `tests/verify-team-dues.mjs`, `tests/verify-team-dues-db.sql`, `tests/verify-team-dues-events-db.sql`, `supabase/migrations/20261024215244_add_team_dues_ledger.sql`, the four existing build-marker suites (`verify-captain-notifications`, `verify-lineup-export`, `verify-ref-game-card`, `verify-strategy-animation`), `docs/TEAM-DUES.md`, `docs/sql/TEAM-DUES.sql`, `docs/PROJECT-HANDBOOK.md` and this note. Captain and Player build v58.24; public homepage stays v58.15.
- **Verification:** All 17 local suites passed (dues, strategy reuse/animation, keeper, referee/gameplan export, player record, captain notifications, equipment, activity, clock/alarm, score privacy, saved variations, ribbon, TEMP directory and jersey custody). The new suite includes 800 randomized exact-cent allocations and retry-ID behavior, validation/display/keeper/escaping/animation and actual controller concurrency/account-isolation/error paths. Static HTML IDs/script paths pass. Read-only PostgreSQL validates actual captain/self snapshot and balance SELECT bodies, discount examples, six balance/void/refund/adjustment fixtures and animation privacy allowlisting. Original sources match the fixed GitHub baseline. Approved real-role rollback tests also pass for allocation/finalization, partial mixed payments, refunds/voids, retries, credits, actor/privacy/anonymous denials and tagged Final-content visibility. Only the approved opening group, 20 memberships, one administrative audit and private instructions persist; no assessments, receipts, scenarios or event shares were invented. All 12 linked player profiles agree and seven original source-table digests are unchanged; rendered browser, signed-in browser persistence and binary GIF download remain unavailable.
- **SQL/deployment status:** The user explicitly approved database deployment. Exact `docs/sql/TEAM-DUES.sql` SHA-256 `c0dc8289fb5e6b9c0826da65d9f617e603be9454ca6e79fab8730a7002c41245` is applied as migration `20261024215244 add_team_dues_ledger`; the server-generated migration file is byte-identical. Seven stored function bodies, all ten table RLS flags and client revocations are verified. No feature-related security ERROR is present. Four intended authenticated guarded-RPC WARN findings (empty search paths and actual role-denial tests), expected private default-deny INFO, one missing event-share composite covering-index INFO and unused new-index INFO are documented. No follow-up DDL or Edge Function changes. Release [`4eb3aadc58cd9cd154a68fc45a612f8f25638bbb`](https://github.com/skorsolutions/skor-fc-site/commit/4eb3aadc58cd9cd154a68fc45a612f8f25638bbb) has all 18 blob hashes and the exact file set verified. Cloudflare build `b5ba2d43-ad27-4bdd-a2eb-c9216657810d` succeeded for this exact commit; version `721ec2dd-9b6b-42ba-8a4f-8f510ac75a06`, deployment `694d1073-85b0-414b-9954-bb86bbe0893d`, is verified at 100% production traffic. Captain and Player Portal v58.24 are live; public homepage remains v58.15.

Release summary (same as chat handoff; commit-comment creation is unavailable):

Deployed **v58.24** to the Captain and Player Portals.

- Payments includes Run Numbers, discount comparisons, partial payments and event tags, synced with Roster and Player Portal balances.
- All 20 current Fall 2026 players show **paid**, without invented historical amounts or receipts.
- The approved database migration and real-role checks passed, along with 17 local test suites. Cloudflare production is verified at 100% traffic.

Open **Captain Portal → Payments**. Create a new season/event to use Run Numbers. Browser visual/GIF download checks remain unverified.

[Captain Portal](https://skorfc.net/admin.html) · [Release](https://github.com/skorsolutions/skor-fc-site/commit/4eb3aadc58cd9cd154a68fc45a612f8f25638bbb). Release notes are saved; the connector cannot post commit comments.

# v58.23 — Reuse strategies and bundles with same-formation lineups (deployed)

- Adds Clone strategy to lineup and Clone bundle to lineup for the current editor and saved libraries. Whole strategies retain all bundles/steps; a bundle can start a new one-bundle draft or be added to the current strategy. A native dialog shows source/target formations, a new copy name, bundle/step counts and every position-to-player replacement before applying.
- Fixed formation roles map source players to target players, including target TEMP/keeper identity and jersey metadata. Movement, opponents, ball, marks and ordering are deep-copied. Fresh scene/step IDs and cleared library links keep copies independent. Coaching notes/text remain unchanged, with a reminder to review names and player strengths. Preview target changes require another confirmation of the refreshed mapping.
- Mismatched/unknown/custom formations, empty/duplicate positions, unavailable target roster details and inconsistent step actors block copying. Both snapshots and every step must contain the full formation. Existing eleven-step saved bundle shape was inspected read-only: all eleven actors are present in every frame and source slots match; partial older snapshots correctly require a complete source before reuse.
- First saves of copied strategies/bundles are insert-only and never update an original on name conflicts; copy guards persist in local recovery. Existing ordinary name-based save/update behavior remains after a new copy is first saved. Clones are drafts and do not publish for AI. Explicit Tinker copies retain Tinker identity on reload. Edit original loads the saved bundle's original lineup after confirmation, while Add to current now maps to current players instead of blindly inserting old actors. Clone dialogs close on logout and reject account changes.
- **Affected files (14):** `admin.html`, `strategy.js`, `strategy.css`, `strategy-reuse.js`, `package.json`, `tests/verify-strategy-reuse.mjs`, `tests/verify-strategy-animation.mjs`, `tests/verify-captain-notifications.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `docs/STRATEGY-REUSE.md`, `docs/STRATEGY-ANIMATION.md`, `docs/PROJECT-HANDBOOK.md`, and this note. Captain v58.23; Player Portal v58.18 and homepage v58.15 are preserved.
- **Verification:** Strategy reuse and existing animation tests pass. The reuse suite executes real role mapping for all eight formations, 11-step/two-bundle copies, role swaps, keeper/TEMP replacement, deep-copy/original preservation, compatibility mirrors, source/target guards, dialog preview/apply, changed-target review, new strategy/bundle inserts, duplicate conflicts, original bundle editing, save/reload, Tinker identity and SVG actor rendering. Ten suites passed: strategy reuse, Strategy animation, keepers, lineup export, referee card, score privacy, captain notifications, persistent clock, substitution alarm and ribbon order. All inline scripts parse and page IDs are unique. Source/hash/file-set and Cloudflare production verification passed. Real rendered phone/desktop, browser GIF download and a signed-in production copy/save remain unverified in this environment.
- **SQL/backend:** No migration, table/grant/RLS/RPC/Edge Function changes. Existing strategy/bundle tables and publication RPC are reused. Only aggregate, read-only shape checks of existing records and Supabase insert documentation retrieval were performed; no production strategy, bundle, lineup, publication, feedback or equipment data was edited.
- **Live status:** Source release [`95e7c05d1ebaa4834fd6a6a65f2d8851ac831d6b`](https://github.com/skorsolutions/skor-fc-site/commit/95e7c05d1ebaa4834fd6a6a65f2d8851ac831d6b) published from `715679246c9e8ff1f428c0a0a16db8b4060853ba`. Cloudflare build `95e7fb31-7297-4c94-b89a-c4e4bbe73324` succeeded; version `e2053d6a-3606-4fc4-a22b-465af40c6aac`, deployment `b6efb814-6332-4d48-99aa-7b704dabc6d3`, verified at 100% production traffic. All 14 source hashes and the exact release file set match checked sources. Build completed at 2026-10-24 20:44:03 UTC. A documentation-only follow-up records verification. Future AI-generated GIFs are not implemented. Connected tools cannot post commit comments; no comment was posted.

## v58.23 release summary

Deployed **v58.23**.

- Clone a **whole strategy or individual bundle** to another lineup.
- Players map by **position**, preserving every step and movement.
- Different formations or incomplete player tracks block copying.
- Copies start as **separate drafts**, leaving saved originals untouched.

In **Strategy**, choose **Clone to lineup → target lineup → review replacements → Create draft copy**. Then tweak, save and export the GIF.

Review copied coaching text for player names. AI-generated GIFs remain future work.

Ten test suites passed; no database migration. Browser copy/save/GIF download remains unverified here.

[Captain Portal](https://skorfc.net/admin.html) · [Release](https://github.com/skorsolutions/skor-fc-site/commit/95e7c05d1ebaa4834fd6a6a65f2d8851ac831d6b). Release notes saved; connected tools cannot post commit comments.

# v58.22 — Compact RSVP & Player Feedback dashboard in Game Day (deployed)

- Implements the corrected approved preview directly under Man of the Match in Game Day. RSVP counts, reactions and player feedback remain visible within one unified full-width dashboard; no new page, navigation item or match selector.
- Full Roster RSVP and Match Attendance use independent native disclosures closed by default. The attendance reminder stays in the visible summary: “Remember to fill out the match attendance before or after the game.” Attendance metrics/list/edit actions live inside its expandable body. Current disclosure choices survive list refreshes/saves.
- Existing roster/attendance/feedback IDs and all data/access/save/reply/AI/inbox-link logic are retained. Viewer visibility still applies to the containing dashboard. Native keyboard/touch summaries have visible focus, chevrons and wrapping headings; feedback stays outside both disclosures.
- **Affected files (7):** `admin.html`, `tests/verify-captain-notifications.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/PROJECT-HANDBOOK.md`, and this note. Captain v58.22; Player Portal remains v58.18 and homepage v58.15.
- **Verification:** Seven suites passed: persistent clock, substitution alarm, captain notifications, score privacy, lineup export, referee card and Strategy animation. HTML structure checks confirm the unified dashboard directly follows Man of the Match, both native disclosures default closed, reminder belongs to the visible attendance summary, and feedback/counts are outside disclosures. All original inline JavaScript is byte-identical except the ready-build label, retaining attendance persistence, private replies, AI selection and inbox links. No production records were edited for verification. Rendered browser/phone visual verification remains unavailable; the user approved the corrected screenshot-based draft.
- **SQL/backend:** No database query/write, migration, RPC, permission, Edge Function or Realtime change. Existing attendance records, inbox receipts, alarms, lineups/keepers and exports are unchanged.
- **Live status:** Source release [`f6f2fd56473df6d3384be05ac3fe513fb568c8fb`](https://github.com/skorsolutions/skor-fc-site/commit/f6f2fd56473df6d3384be05ac3fe513fb568c8fb) published from `40d62c31d9b22fc30940339980452abed707c193`. Cloudflare build `df4c3d2c-21d1-42e1-af36-5088bfd53332` succeeded; version `70180640-8eba-4944-8f5c-c94694ab2547`, deployment `7f2a7a83-a480-49d2-8a04-8f7ce8002ea9`, verified at 100% production traffic. All seven source hashes and the exact release file set match checked sources. Build completed at 2026-10-24 19:47:04 UTC. This documentation-only follow-up records deployment results. Connected tools cannot post commit comments; no comment was posted.

## v58.22 release summary

Deployed **v58.22**. The **RSVP & Player Feedback** dashboard is directly below **Man of the Match** in Game Day.

- **Full Roster RSVP** and **Match Attendance** start collapsed.
- The attendance reminder stays visible.
- Summary counts and player feedback stay visible.

Seven checks passed; no database changes. Browser visual review remains unavailable.

Refresh the [Captain Portal](https://skorfc.net/admin.html). [Release](https://github.com/skorsolutions/skor-fc-site/commit/f6f2fd56473df6d3384be05ac3fe513fb568c8fb). Release notes saved; connected tools cannot post commit comments.

# v58.21 — Local Game Day substitution alarm (deployed)

- Adds a configurable audible sub alarm beside the captain clock: every 10/15/20 minutes within each half, 3/5/10-second rings, Off/30s/1m/2m automatic snooze with one/two repeats, selected match-minute cutoff, independent 10–180-minute elapsed safety stop. Snoozes never shift the regular schedule. No lineup is required.
- Settings are collapsed by default. Start alarm requires a user gesture on the designated phone; Preview checks sound/phone volume. Active status, Stop alarm and “Keep this phone unlocked with Game Day open for substitution alarms to sound” stay visible. Background/locked-phone alerts are identified as future Iskra Sports app functionality. Same-browser tabs share a renewable local lease; other phones must stay off. Preferences persist locally per account, with no persisted enabled state. Optional screen wake lock is best effort.
- Pauses/halftime cancel sound/snoozes; resume targets the next upcoming boundary. Full Time/reset/restart, selected cutoff, safety deadline, hidden page, leaving Game Day, account/match/role change or stale clock data stop alarms. Finite Web Audio oscillator stop times prevent a continuous ring if JavaScript is delayed. Missed intervals/snoozes are not replayed.
- Existing Game Day snapshot refresh supplies the clock. Delayed clock replies for a different selected match are ignored. Existing official clock writes/event stamps and planned wave cadence are preserved; the latter is relabeled Planned wave cadence to distinguish it from the audible alarm interval.
- **Affected files (13):** `admin.html`, `substitution-alarm.js`, `substitution-alarm.css`, `package.json`, `tests/verify-substitution-alarm.mjs`, `tests/verify-captain-notifications.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/SUBSTITUTION-ALARM.md`, `docs/GAME-DAY-CLOCK.md`, `docs/PROJECT-HANDBOOK.md`, and this note. Captain build v58.21; Player Portal remains v58.18 and homepage v58.15.
- **Verification:** New deterministic tests cover interval/ring presets, repeat limits, independent cadence, pre-kickoff/mid-half arming, pause/resume/halftime, selected/hard stops, remote reset/restart, stale-clock/no-catch-up behavior, match/account/role/visibility changes, audio failure, finite oscillator schedules, device-tab lease, gesture/stop races, warning visibility, wake-lock denial and cleanup. Nine suites passed: substitution alarm, persistent clock, captain notifications, equipment, score privacy, lineup export, referee card, Strategy animation and ribbon order. Inline scripts parse and page IDs remain unique. Source/hash/file-set and Cloudflare production verification passed. Real rendered/browser/phone sound, system volume and lock/background behavior remain unverified in this environment; users must use Preview on the intended phone.
- **SQL/backend:** No migration, database query/write, RPC, permissions, Edge Function or Realtime changes. New code consumes the existing clock feed. No actual production match clock, lineup, feedback receipt or equipment record was edited while preparing this release.
- **Live status:** Source release [`5cdfcebe22039b07adf8ddbaa64907890091033c`](https://github.com/skorsolutions/skor-fc-site/commit/5cdfcebe22039b07adf8ddbaa64907890091033c) published from `152582a73b0bdfc83a05557b569b52a9750538e5`. Cloudflare build `87565d8f-579d-455b-b9a8-6c092bddeea8` succeeded; version `ee68d574-6d17-4557-8b25-a1d392849749`, deployment `38dd390d-9331-49ca-bb26-5bc7617dc7ff`, verified at 100% production traffic. All 13 source hashes and the exact release file set match checked sources. Build completed 2026-10-24 19:12:54 UTC. A documentation-only follow-up records results. Connected tools cannot post commit comments; no comment was posted.

## v58.21 release summary

Deployed **v58.21** in **Captain Portal → Game Day**.

- **10/15/20-minute alarms**, short rings and limited automatic snoozes.
- Silence during pauses/halftime, plus automatic time and safety stops.
- **Keep-phone-unlocked note** beside the clock.

Open **Substitution alarm → Preview sound → Start alarm on this phone**. Keep Game Day open on one unlocked phone.

Nine test suites passed; no database changes. Physical phone audio and browser visuals remain unverified here.

[Captain Portal](https://skorfc.net/admin.html) · [Release](https://github.com/skorsolutions/skor-fc-site/commit/5cdfcebe22039b07adf8ddbaa64907890091033c). Release notes saved; commit comments are unavailable through connected tools.

# v58.20 — Captain inbox collapsed by default (deployed)

- Captain inbox is now a compact native disclosure, closed by default. Its title, personal unread count and chevron stay visible; tap the header to expand/collapse. The list, filters and actions stay inside the body. Polling/read/equipment refreshes preserve the current choice, and sign-out/account changes reset it to closed.
- **Affected files (10):** `admin.html`, `captain-notifications.js`, `captain-notifications.css`, `tests/verify-captain-notifications.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/CAPTAIN-NOTIFICATIONS.md`, `docs/PROJECT-HANDBOOK.md`, and this note. Captain v58.20; Player Portal remains v58.18 and homepage v58.15.
- **Verification:** Captain notification tests now exercise default-closed markup, expanded/collapsed state retention across refresh/equipment signals, unread summary updates while closed, and sign-out reset. Existing independent read receipts, all-game feedback and equipment behavior remain covered. Six relevant suites passed: captain notifications, equipment, score privacy, lineup export, referee card and Strategy animation. Inline scripts parse. Production deployment verified. Browser visual review remains unavailable.
- **SQL/backend:** No database query/write, migration, permission, RPC or Edge Function changes. Existing equipment/feedback receipts and their synchronization are unchanged; the controller and server contracts are untouched.
- **Live status:** Source release [`32f85d296c4edb5ac24b08c8610a1fbd03a6142b`](https://github.com/skorsolutions/skor-fc-site/commit/32f85d296c4edb5ac24b08c8610a1fbd03a6142b) published from `1d0047d3f96da3f341cc9ec490298740aec0f713`. Cloudflare build `062e9f27-92e4-4494-923b-083dd099a6fb` succeeded; version `bd2d2b10-50c4-4a55-ae82-3c1ac33e5471`, deployment `99e0d6df-97ed-4970-b083-6c9dacff29e7`, verified at 100% production traffic. All ten source hashes and the exact release file set match checked sources. Build completed at 2026-10-24 18:31:46 UTC. This documentation-only follow-up records the result. Commit comments are unavailable through connected tools; no comment was posted.

## v58.20 release summary

Deployed **v58.20**. Captain inbox now starts **collapsed**, with its unread count visible. Tap the header to expand; refreshes preserve your choice.

Six checks passed; no database changes. Browser visual review remains unavailable.

Refresh the [Captain Portal](https://skorfc.net/admin.html). [Release](https://github.com/skorsolutions/skor-fc-site/commit/32f85d296c4edb5ac24b08c8610a1fbd03a6142b).

Release notes saved; commit comments are unavailable through connected tools.

# v58.19 — Captain dashboard notifications and personal read status (deployed)

- Adds a prominent Dashboard inbox for equipment requests/updates and player feedback (team/private comments plus reactions) from any game. Personal total/equipment badges appear on the existing navigation. Separate unread counts, Unread/All updates filters, ten-item paging, full message text and direct destination links replace the old twelve-comment/six-visible recent-feedback list.
- Equipment retains its existing per-user notification receipts; Dashboard and Equipment use the same records. New private versioned feedback receipts belong only to the signed-in captain. Mark read for me is explicit; opening Dashboard or a destination does not mark anything read. One captain never clears another captain's unread state. Edited comments/reactions become unread again. Existing feedback is initially unread for each captain; existing equipment receipts are preserved.
- Visible-page polling runs every 30 seconds; manual/foreground refresh and equipment changes refresh the inbox. Errors show unavailable/stale state. Sign-out/account changes clear private data and invalidate pending requests. Mounted equipment read synchronization preserves borrowing drafts. Explicit old/unpublished match links resolve that match while the ordinary Game Day schedule remains published-only.
- **Affected files (18):** `admin.html`, `equipment.js`, `player-portal.html` (equipment script cache version only), `captain-notifications.js`, `captain-notifications.css`, `package.json`, `tests/verify-captain-notifications.mjs`, `tests/fixtures/captain-notifications.sql`, `tests/verify-captain-notifications-db.sql`, `tests/verify-equipment.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/sql/CAPTAIN-NOTIFICATIONS.sql`, `supabase/migrations/20261024182232_add_captain_notifications.sql`, `docs/CAPTAIN-NOTIFICATIONS.md`, `docs/PROJECT-HANDBOOK.md`, and this note. Captain build v58.19 is deployed; Player Portal v58.18/homepage v58.15 are preserved.
- **Verification:** Nine suites pass: captain notifications, equipment, match record, portal activity, score privacy, lineup export, referee card, Strategy animation and ribbon order. Actual inbox controller/renderer/DOM adapter cover personal receipts, explicit acknowledgments, older-game paging, edited versions, failed reads/writes, stale state, foreground polling, concurrency, account changes, escaping, destination actions and badges. Equipment tests cover cross-surface read updates/events and retained form drafts. Inline scripts parse and HTML IDs are unique. The exact proposed item-source SELECT runs as read-only CTE fixtures on PostgreSQL for two distinct principals: existing receipts stay personal, stale feedback receipts do not hide edits, recipient-only equipment messages stay private, and historical/unpublished-game feedback remains included. No production tables/functions were created or mutated by these fixtures. Live rollback-only tests passed: two captains retain independent equipment/feedback status, stale revisions are denied, edits become unread, and ordinary-player/anonymous/private-table/helper access is denied. Existing application-table counts/digests match before/after; both receipt tables remain empty. Revoked captain access also clears cached private inbox data. Browser visual verification remains unavailable.
- **SQL/backend status:** User explicitly approved deployment. Applied `20261024182232 add_captain_notifications`; approved SQL and migration copy share SHA-256 `135ccbf80da35b412f3a7302706544b082496efefe84219cff4a0709efa05d36`. All three function bodies, empty search paths and EXECUTE ACLs match source. One private RLS-enabled feedback-receipt table, one private source helper and two guarded captain RPCs were added. Source counts/digests are unchanged: comments 12, reactions 17, equipment items 5, loan/request 1, notification 1, matches 10, lineups 37. Existing equipment reads and new feedback reads remain zero after rollback verification. No stock/request/comment/reaction/lineup rewrite, Edge Function, Realtime publication or public grant changes.
- **Advisor review:** New notices are the intentional RLS-with-no-policies private receipt table (all client table/schema access denied) and the two authenticated SECURITY DEFINER RPCs (captain/self guards, no identity input, empty paths and ACLs checked). No new security error/performance group; rationale and remediation links in `docs/CAPTAIN-NOTIFICATIONS.md`.
- **Live status:** Source release [`b572643e7aad218f82aaf6f123ffcc3e95576357`](https://github.com/skorsolutions/skor-fc-site/commit/b572643e7aad218f82aaf6f123ffcc3e95576357) published from `10440e6efdd695eefdd1f596543e758ec672040a`. All 18 source hashes and the exact release file set match checked sources. Cloudflare build `d7d3b241-aab8-4921-ad79-e70714ae2da9` succeeded at 2026-10-24 18:26:33 UTC; version `c23a0c87-ec01-4a9f-a29a-5ad250e268c0`, deployment `23658075-3dab-4a11-a0c8-1448801b9f1c`, verified at 100% production traffic. Database verification passed before frontend deployment. This documentation-only follow-up records deployment results. Supabase project is healthy. Connected GitHub tools cannot create commit comments; no comment was posted.

## v58.19 release summary

Deployed **v58.19**.

- Equipment notifications now appear on **Dashboard and Equipment**.
- Feedback from **any game** appears in the dashboard inbox.
- **Read status stays independent for each captain**, with automatic unread badges.

The approved database update is applied. Nine test suites and live two-captain checks passed. Existing feedback starts unread for each captain.

Refresh the [Captain Portal](https://skorfc.net/admin.html). [Release](https://github.com/skorsolutions/skor-fc-site/commit/b572643e7aad218f82aaf6f123ffcc3e95576357). Browser visual review remains unavailable.

Release notes saved; connected tools cannot post commit comments.

# v58.18 — Player Portal expandable sections (deployed)

- Implements the approved draft: My Next Matches, My Match History, Equipment & Lost + Found and Match Feedback start collapsed and expand independently. My Match Record remains a fully visible dashboard. Existing card styling, responsive match grid, calendar/RSVP, equipment and feedback controls are retained.
- Native details/summary headers support keyboard and touch with wrapping titles, focus outlines and chevrons. Content refreshes preserve disclosure state and form drafts. The equipment renderer mounts inside the disclosure; its duplicate inner title is hidden only here.
- Initial feedback selection no longer scrolls or opens the section. Open Match Feedback from history opens it before scrolling; a user's later close is preserved while requests finish.
- **Affected files (3):** `player-portal.html`, `docs/PROJECT-HANDBOOK.md`, and this note. Player Portal v58.18; Captain Portal v58.17 and homepage v58.15 remain unchanged.
- **Verification:** Match-record, equipment, portal-activity and score-privacy suites pass. HTML parser confirms balanced structure, unique IDs, exactly four default-closed disclosures, dashboard outside disclosures and controls in the correct bodies. Executed feedback selector verifies initial closed/no-scroll behavior, explicit open/scroll and closing during a pending load. Inline JavaScript parses; all other portal JavaScript is byte-for-byte unchanged. Rendered browser review remains unavailable.
- **SQL/backend status:** No database query/write, migration, RPC, permission or Edge Function change performed for this release. Existing data, captain console, homepage, lineups, keeper numbers and exports are unchanged.
- **Live status:** Published source release [`0a6b259b0c9d11277ed239965a4ba77a6b8f1486`](https://github.com/skorsolutions/skor-fc-site/commit/0a6b259b0c9d11277ed239965a4ba77a6b8f1486) from `1c985599ac16704d61a31b87d0ce4f3f0bfea7f1`. Cloudflare build `1e18a485-26fd-468a-bad9-f9bfc2740878` succeeded at 2026-10-24 18:02:17 UTC; version `57993916-619d-4843-a682-65563c454def`, deployment `cad77164-c763-4b4c-85ce-7a646e6bccde`, verified at 100% production traffic. All three source hashes and exact release files match checked sources. This documentation-only follow-up records deployment verification. Commit-comment creation remains unavailable through connected tools; no comment was posted.

## v58.18 release summary

Deployed **v58.18**.

**My Match Record stays visible.** Next Matches, Match History, Equipment & Lost + Found, and Match Feedback now start collapsed and expand when tapped.

Four test suites and structure/interaction checks passed. No database changes. Browser visual verification remains unavailable.

Refresh the [Player Portal](https://skorfc.net/player-portal.html). [Release](https://github.com/skorsolutions/skor-fc-site/commit/0a6b259b0c9d11277ed239965a4ba77a6b8f1486).

Release notes saved; commit comments are unavailable through connected tools.

# v58.17 — My Match Record and shared attendance rules (deployed)

- Replaces Player Portal Milestones / SKOR Career with My Match Record, games attended, explicit attendance breakdown, official contributions, compact awards/cards, completed-match history, Refresh and last-refreshed status. No fabricated badges or failed-request zeros.
- Approved database update adds an authenticated self-only snapshot RPC and private, client-inaccessible helpers. Backward-compatible player stats/recent/attendance and captain attendance report functions share completed/published/past match rules. Stable roster keys replace jersey fallbacks. No application data rows are edited.
- Record-only refresh occurs on initial load, manual refresh, foreground return and every 30 seconds while visible. Last-known data is labeled stale if refresh fails. Pending requests are invalidated at logout; RSVP and feedback drafts remain untouched.
- **Affected files (17):** `player-portal.html`, `player-match-record.js`, `admin.html`, `package.json`, `tests/verify-player-match-record.mjs`, `tests/fixtures/player-match-record.sql`, `tests/verify-player-match-record-db.sql`, `tests/verify-score-privacy.mjs`, `tests/verify-equipment.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/sql/PLAYER-MATCH-RECORD.sql`, `supabase/migrations/20261024164008_sync_player_match_record.sql`, `docs/PLAYER-MATCH-RECORD.md`, `docs/PROJECT-HANDBOOK.md`, and this note.
- **Verification:** Seven suites pass: player match record, score privacy, portal activity, equipment, lineup export, referee card and Strategy animation. Synthetic read-only SQL fixtures execute the actual helper SELECT bodies without creating functions or writing rows; all expected present/absent/excused/unmarked counts, roster-key credits, spare-number exclusion, applicable-history rules and future/cancelled/unpublished exclusions match. The equipment source check now verifies cleanup within sign-out without assuming it is the first statement. Record totals/history consistency, explicit errors and stale data, visible-page polling, session invalidation, retry/concurrency, rendering and escaping are covered. All nine deployed function bodies match approved SQL. Rolled-back database role tests pass for all 12 linked players (3 captains): self-only source totals, legacy RPC agreement, captain guards, private-helper access denial, unlinked/anonymous rejection and attendance math. Seven application-table counts/digests remain unchanged. Security/performance advisors reviewed; the sole new security notice is the intentional, guarded authenticated SECURITY DEFINER self-RPC (review and remediation reference in `docs/PLAYER-MATCH-RECORD.md`). Rendered browser verification remains unavailable.
- **SQL/backend status:** User explicitly approved application and deployment on 2026-10-24. Applied and read back migration `20261024164008 sync_player_match_record`; exact approved SQL is committed under that actual migration version. Source SHA-256 `c11af2c952f28f8aeeeab8865af13f9115e6e9c29d59ae64d0d1c161ce2dd700`. No application data rows changed: roster/access 21 each, matches 10, events 72, attendance 164, lineups 37, TEMP players 10. Completed summaries use 161 marks and exclude 3 future marks. No Edge Function, Realtime publication, RLS or public score permission changes.
- **Live status:** Source release [`20d8f324e1f5918476d34c406482dced46c15dfe`](https://github.com/skorsolutions/skor-fc-site/commit/20d8f324e1f5918476d34c406482dced46c15dfe) published to main from `18891794ac9cd8cb56cf34e2b5ebd4a93db00f38`. Initial push build `b58c998f-6deb-4a6d-933b-f24945f4a60c` failed with Cloudflare asset-upload API error 10013. Manual retry `6cf4bcd6-cfbb-4ac0-aede-8bbb0308fb01` deployed the exact same commit successfully: version `e49e884d-eca3-4177-ab16-f7fd9e09b24b`, confirmed at 100% production traffic. The original GitHub check may remain failed; Cloudflare API/logs and deployment readback verify success. All 17 hashes and the exact release file set match checked sources. Migration and role verification passed before client deployment. A documentation-only follow-up records these results. Public homepage remains v58.15. Commit-comment creation is unavailable; no comment was posted.

## v58.17 release summary

Deployed **v58.17**.

- **My Match Record** replaces Milestones.
- Games attended, clear attendance breakdown and completed-match history.
- Official goals, assists, awards and cards, with refresh and last-updated status.

The approved database update is applied; existing records are preserved. Seven test suites and live access checks passed. Browser visual review remains unavailable.

Reload the [Player Portal](https://skorfc.net/player-portal.html). [Release](https://github.com/skorsolutions/skor-fc-site/commit/20d8f324e1f5918476d34c406482dced46c15dfe).

Release notes are saved; connected tools cannot post commit comments.

# v58.16 — Captain console Homepage button (deployed)

- Adds the approved compact Homepage button to the shared captain-console header beside Ribbon locked. Opens the existing public homepage in the same tab, matching the player portal, and remains available from every console section.
- Header actions have their own wrapping row with keyboard focus and a 44px minimum target. Mobile title/account layout can shrink/wrap to avoid crowding. The existing ribbon lock control retains its identity, visibility and permissions; the new link is outside the feature ribbon.
- **Affected files (6):** `admin.html`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/PROJECT-HANDBOOK.md`, and this note. Captain build is v58.16; public homepage remains v58.15.
- **Verification:** Four affected suites passed: ribbon order, lineup export, referee card and Strategy animation. HTML checks confirm one link in the shared header outside section views, the same current-tab destination as the player portal, preserved ribbon lock ID/default visibility and a wrapping 44px action row. Feature-navigation markup and all application/auth scripts are byte-for-byte unchanged except the ready-build message. Rendered browser verification remains unavailable in this environment.
- **SQL/backend status:** No database query/write, migration, permission or Edge Function change. Native link only; existing auth/logout, lineup/keeper/export, saved-variation and homepage data logic are unchanged.
- **Live status:** Source release [`e792ce30b54c95ce6d0fe7ddddc624a076ba17db`](https://github.com/skorsolutions/skor-fc-site/commit/e792ce30b54c95ce6d0fe7ddddc624a076ba17db) published to main from `e0ce23338b481e084ad314ff6909cad1b8969c41`. Workers Builds succeeded: build `d9d6f0dc-8a22-406f-8884-38d2a5e89448`, production version `4d9bc514-98ef-4061-a9f9-4b1e3d7a1198`. All six hashes and the exact release file set match checked local sources. Documentation-only follow-up records verified deployment. Commit-comment creation is unavailable through connected tools; no comment was posted.

## v58.16 release summary

Deployed **v58.16**. **Homepage** now appears beside **Ribbon locked** in the captain console header, available from every section. It opens the public homepage in the same tab.

Four checks passed; no database or backend changes. Production deployment is verified; browser visual review remains unavailable.

Reload the [Captain Console](https://skorfc.net/admin.html). [Release](https://github.com/skorsolutions/skor-fc-site/commit/e792ce30b54c95ce6d0fe7ddddc624a076ba17db).

Release notes are saved; connected tools cannot post commit comments.

# v58.15 — Homepage kit labels and spacing (deployed)

- Implements the approved homepage draft: removes the duplicate large Maroon Kit / White Kit captions and retains each image's existing label. Descriptive alt text is retained. Original PNG assets are unchanged.
- Removes the 320px minimum card height, fixed mobile height and reserved caption padding. Cards now fit their images with balanced padding, reducing unused space while keeping the same side-by-side layout, gradients, borders, header and join panel.
- **Affected files (3):** `index.html`, `docs/PROJECT-HANDBOOK.md`, and this note. Public homepage metadata is v58.15; Captain Portal stays v58.14.
- **Verification:** Score-privacy and persistent-clock suites passed. Homepage source checks confirm two original image paths and descriptive alt text, no duplicate visible captions, content-sized cards with balanced padding and retained two-column layout. All homepage data scripts are byte-for-byte unchanged. Rendered browser verification remains unavailable in this environment.
- **SQL/backend status:** No database query/write, migration, permission or Edge Function change. Captain, inventory, saved lineups, keeper logic, exports and homepage data scripts are unchanged.
- **Live status:** Source release [`07f2ef6d2ccc4838f767abda719b24603da8ca2a`](https://github.com/skorsolutions/skor-fc-site/commit/07f2ef6d2ccc4838f767abda719b24603da8ca2a) published to main from `a681e24967e15e32592544645e1be29989513f99`. Workers Builds succeeded: build `4d78c3dd-da3b-421b-9cda-e4eec107ed75`, production version `f3742920-052e-4a9d-8831-0ed6e2dc97a3`. All three file hashes and the exact release file set match checked local source. Documentation-only follow-up records deployment verification. Commit-comment creation is unavailable through connected tools; no comment was posted.

## v58.15 release summary

Deployed **v58.15**: each kit name appears once, and the cards fit the shirts without the extra empty space.

Homepage checks and two test suites passed. No database or backend changes. Production deployment is verified; rendered browser review remains unavailable.

Refresh the [homepage](https://skorfc.net/). [Release](https://github.com/skorsolutions/skor-fc-site/commit/07f2ef6d2ccc4838f767abda719b24603da8ca2a).

Release notes are saved; connected tools cannot post commit comments.

# v58.14 — Separate saved game and Tinker variations (deployed)

- Implements the approved mock using the current site's card and button styles. Saved Game Variations is first and visible, with only game-linked groups. Saved Tinker Variations is a separate native disclosure below it, collapsed by default; tap its heading to expand or hide it. Each section has its own count and refresh button.
- Full-width Tinker cards retain loading, Copy to Game and Delete. Existing game actions retain Production / Final. Both lists use the original action handlers and write checks; viewer delete controls are hidden in both lists. Rerenders preserve the disclosure's current open/closed state.
- **Affected files (9):** `admin.html`, `keeper-plan.css`, `package.json`, `tests/verify-saved-variations.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/PROJECT-HANDBOOK.md`, and this note.
- **Verification:** Five affected suites passed: saved variations, keepers, lineup export, referee card and Strategy animation. The actual renderer is exercised with mixed game/Tinker fixtures, separate counts and empty states, load/copy/delete actions in both lists, game-only publication, viewer write guards, escaping and preserved keeper snapshots. Default-closed markup, disclosure state retention, refresh wiring and wrapping/mobile CSS are checked. Save/overwrite handler, saved-record query functions, board loading and gameplan SVG source are byte-for-byte unchanged from v58.13. Rendered browser verification remains unavailable in this environment.
- **SQL/backend status:** No database query/write, migration, permission or Edge Function change performed. Existing save/overwrite/query code, saved records, publication flags, keeper numbers and exports are preserved.
- **Live status:** Source release [`b12f341e090e8e428dc588a84faeaa66373acdc4`](https://github.com/skorsolutions/skor-fc-site/commit/b12f341e090e8e428dc588a84faeaa66373acdc4) published to main from `9d998b43fdd62480b781888eba421fafff54af69`. Workers Builds succeeded: build `57e75020-1305-416f-ad9c-8146ea7f8604`, production version `b318fc1d-a516-4e08-80d7-1a21d81152a8`. All nine source hashes and the exact release file set match checked local files. A documentation-only follow-up records verification. Commit-comment creation is unavailable through connected tools; no comment was posted.

## v58.14 release summary

Deployed **v58.14**.

- **Saved Game Variations** stays visible first.
- **Saved Tinker Variations** sits below, collapsed by default. Tap its heading to expand or hide it.

Existing boards, keeper numbers and exports are preserved. Five test suites passed; no database or backend changes.

Production deployment is verified. Browser visual review remains unavailable.

Reload the [Captain Portal](https://skorfc.net/admin.html). [Release](https://github.com/skorsolutions/skor-fc-site/commit/b12f341e090e8e428dc588a84faeaa66373acdc4).

Release notes are saved; connected tools cannot post commit comments.

# v58.13 — Contain the mobile player picker (deployed)

- Fixes the player rail overlapping Match Fill-ins and Keeper assignments on mobile. The panel now has explicit 100% height and max-height, border-box sizing, stretch alignment and its own vertical scrolling. The rail wrapper clips overflow and isolates painting. This overrides legacy mobile start alignment, which let the auto-height absolute panel size itself to the full roster.
- Keeps the approved compact field left, players right and bench directly below the field. Keeper-number emphasis, notes, gameplan/referee exports, drag/tap controls and saved lineup state are unchanged.
- **Affected files (8):** `admin.html`, `keeper-plan.css`, `tests/verify-keeper-plan.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/PROJECT-HANDBOOK.md`, and this note.
- **Verification:** Four affected suites passed: keepers, lineup export, referee card and Strategy animation. CSS checks cover explicit panel height/max-height, border-box sizing, stretch alignment and wrapper clipping/isolation. Existing formation bounds, primary/spare keeper rendering and export behavior checks pass. Browser launch remains blocked; an additional-permissions browser attempt did not complete and was aborted. No rendered mobile verification is claimed.
- **SQL/backend status:** No database query/write, migration, permission or Edge Function change.
- **Live status:** Source release [`3ff1e3bd2978ce035226df9a5c08bdbd3c87f594`](https://github.com/skorsolutions/skor-fc-site/commit/3ff1e3bd2978ce035226df9a5c08bdbd3c87f594) published to main from `ce9a800e86cb2d5d9bb6fd5edbc70cee501bf07c`. Workers Builds succeeded: build `4634e9aa-0f4e-4362-957a-c02fceb0ac29`, production version `f22346ee-92ea-4a78-be11-6f127690de6d`. All eight hashes and the exact release file set match checked local sources. Documentation-only follow-up records verification. Commit-comment creation is unavailable; no comment was posted.

## v58.13 release summary

Deployed **v58.13**. The player list now scrolls within the field-and-bench area, with overflow contained above Match Fill-ins and Keeper assignments.

Keeper numbers and exports are preserved. Four test suites passed; no database changes. Production deployment succeeded. Mobile browser visual verification remains unavailable.

Reload the [Captain Portal](https://skorfc.net/admin.html). [Release](https://github.com/skorsolutions/skor-fc-site/commit/3ff1e3bd2978ce035226df9a5c08bdbd3c87f594).

Release notes are saved; connected tools cannot post commit comments.

# v58.12 — Approved compact lineup workspace (deployed)

- Implements the approved layout draft: compact 6:7 field left, two-column scrolling Players immediately right, and Substitutes directly beneath the field. Workspace width is capped at 760px, with side-by-side columns retained on phones. Saved Variations moves outside the workspace. Match Fill-ins and Keeper assignments become closed native disclosures alongside the existing closed Potential Positions.
- Replaces automatic pitch-height growth with measured marker scaling and display-only row bands. Position tags remain above jerseys and clear of numbers. Drag/tap controls and all original IDs are preserved. Invalid keeper input opens its disclosure before validation.
- Preserves primary/spare emphasis and keeper notes on the field. Off-field cards keep primary numbers, short names and a single TEMP tag. Gameplan SVG, referee PDF/Excel, public/Game Day/Strategy, saved formation coordinates and keeper assignments are unchanged.
- **Affected files (12):** `admin.html`, `keeper-plan.css`, `lineup-marker.js`, `tests/verify-keeper-plan.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/LINEUP-EXPORT.md`, `docs/MATCH-KEEPERS.md`, and this note.
- **Verification:** Seven suites passed: keepers, lineup export, referee card, Strategy animation, clock, score privacy and saved TEMP directory. All six formations fit conservative marker envelopes inside fixed 6:7 fields at five widths (175–600px), without overlaps or edge clipping. Tests cover unchanged canonical coordinates, responsive side-by-side columns, closed disclosures and opening invalid keeper input before validation. HTML parsing verifies unique controls, bench directly beneath pitch, the shared workspace and saved plans outside it. The actual restored-keeper gameplan SVG is byte-for-byte identical to v58.11; referee and public/Game Day/Strategy adapters pass. Browser rendering remains unverified because Chromium is blocked by sandbox socket restrictions.
- **SQL/backend status:** No database query/write, migration, schema/permission or Edge Function change. Pregame function remains version 15.
- **Live status:** Source release [`bf9ab879fb78e5a14dd1f7410e4d9ef9d895c835`](https://github.com/skorsolutions/skor-fc-site/commit/bf9ab879fb78e5a14dd1f7410e4d9ef9d895c835) published to main from `28e41220ef5d4d6f5e3b5f4aa9e10c2ac7e0cdab`. Workers Builds succeeded: build `b685904d-bed4-4fd1-84ff-ade96ad1a3eb`, production version `29614121-d922-40af-8f8d-6b519d9f876c`. All 11 hashes and the exact release file set match checked local sources. A documentation-only follow-up records verification. Connected tools cannot create commit comments; no comment was posted.

## v58.12 release summary

Deployed **v58.12** with the approved layout.

- Compact field left; scrolling players right beside the field and bench.
- Bench directly below the field.
- **18 / 30**, keeper notes and referee/gameplan exports preserved.

Seven test suites passed. No database or backend changes. Production deployment succeeded; browser visual review remains unverified.

Reload the [Captain Portal](https://skorfc.net/admin.html).

[Release](https://github.com/skorsolutions/skor-fc-site/commit/bf9ab879fb78e5a14dd1f7410e4d9ef9d895c835)

The release summary is saved in deployment notes; commit comments are unavailable through the connected tools.

# v58.11 — Export number readability and builder spacing (deployed)

- Enlarges only the small number in the gameplan keeper pair from 12 to 18 SVG pixels; large number remains 32 and slash 12. Before/after SVG equality, after normalizing that font, verifies the rest of the export is unchanged.
- Separates builder position tags into their own row above the jersey, removing absolute overlay/z-index that obscured numbers. Pure display coordinates spread crowded formation rows and leave space between defenders and GK. Canonical formation maps, saved slots, freeform and exported coordinates are unchanged.
- Adds vertical room and measures actual marker sizes after rendering to grow the builder pitch if labels require it. A width-only ResizeObserver recalculates for responsive changes. Narrow phones use a full-width pitch with the compact player picker above it. The primary-only picker and hidden Potential Positions remain intact.
- **Affected files (12):** `admin.html`, `keeper-plan.css`, `lineup-marker.js`, `tests/verify-keeper-plan.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/LINEUP-EXPORT.md`, `docs/MATCH-KEEPERS.md`, and this note.
- **Verification:** Tests check all six standard formations at narrow-phone, narrow-desktop and wide field sizes with conservative marker envelopes; no overlaps or clipped edge bounds. Actual measured-height math handles larger labels, hidden builders and bottom clearance; canonical formation arrays are unchanged. SVG scope comparison verifies the requested export-only font change. Six affected suites pass: keepers, lineup export, referee card, Strategy animation, clock and score privacy. Chromium remains blocked by sandbox `setsockopt: Operation not permitted`, so rendered browser review is unverified.
- **SQL/backend status:** No database query/write, migration, schema/permission or Edge Function change. Existing keeper assignments and referee details are retained; pregame function remains version 15.
- **Live status:** Source release [`08d7dfffe51e3414399ffcd4de2a49031f23295c`](https://github.com/skorsolutions/skor-fc-site/commit/08d7dfffe51e3414399ffcd4de2a49031f23295c) was published to main from `a7e7a6ed803f9bb6e74d47dd11443fa4e00ea484`. Its Workers Builds check succeeded: build `1c4b0d0f-dc4f-4ab4-932b-effe2f24f399`, production version `5be24081-33bf-4192-ad01-7780b8a4800d`. All 11 hashes and exact file set match the checked local sources. A documentation-only follow-up records verification. Commit-comment creation is unavailable through connected GitHub tools; no comment was posted.

## v58.11 release summary

Deployed **v58.11**.

- Export: the smaller **18** in **18 / 30** is 50% larger; the rest is unchanged.
- Builder: position tags sit above jerseys, with more space between formation markers.
- Phones: full-width field with the player picker above it.

Saved positions, keeper assignments and referee sheets are unchanged. Six test suites passed; browser visual review remains unavailable.

Reload the [Captain Portal](https://skorfc.net/admin.html).

[Release](https://github.com/skorsolutions/skor-fc-site/commit/08d7dfffe51e3414399ffcd4de2a49031f23295c)

The connector cannot create commit comments. This matching summary is recorded in documentation and chat; no commit comment was posted.

# v58.10 — Restore legacy keeper numbers and referee notes (deployed)

- Fixes an unhandled older-board path: a saved GK slot without `keeperPlan` was labeled as a regular starting keeper, so neither the field image nor referee export had a spare number or temporary-keeper note. The new pure hydration helper supplies the configured first spare (default 30) for a known outfield starter, preserving explicit choices, genuine keepers and unknown positions.
- Runs restoration before editor/draft rendering and saves, current-board/referee export, public/Crowd rendering, Strategy import and protected AI lineup context. The field retains large keeper/small primary sizing; the referee PDF/Excel retain full names, both numbers and parenthesized duty. The player picker stays short-name/primary-only.
- **Affected files (15):** `admin.html`, `matches.html`, `gameday.html`, `strategy.js`, `keeper-plan.js`, `ref-game-card.js`, `supabase/functions/generate-pregame-talk/index.ts`, `supabase/functions/generate-pregame-talk/keeper-plan.js`, `tests/verify-keeper-plan.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-strategy-animation.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/MATCH-KEEPERS.md`, and this note.
- **Verification:** Exact legacy #18 GK fixture with a Midfield roster position restores 18 / 30, large 30/small 18, and `(starting temp keeper)` in the SVG and referee markup. Tests cover custom spare 31, explicit regular-keeper override, real Keeper position, unknown position, pure non-mutating reads, full referee identity and unchanged primary-only picker behavior. Seven affected suites passed: keepers, lineup export, referee card, Strategy animation, TEMP directory, clock and score privacy. Browser visual checks remain blocked by sandbox socket restrictions.
- **SQL/data status:** No migration, schema or permission change. One user-identified upcoming Balanced variation received only `keeperPlan` for #18 / 30 starting temp keeper and an update timestamp. Independent UPDATE return verifies all non-keeper state and publication status preserved; preserved-state digest `b4d5830e3724b8b08f7f24ed9aec6e5a`. No other lineup was changed or published. Independent readback confirms the repaired assignment, preserved-state digest and unchanged publication status; total saved lineups remains 37. The authenticated pregame Edge Function also packages the same helper; JWT/captain checks remain enabled.
- **Live status:** Source release [`1c4b2c45d51fabb265e2db7ffe877d48cf490b75`](https://github.com/skorsolutions/skor-fc-site/commit/1c4b2c45d51fabb265e2db7ffe877d48cf490b75) was published to main from `271ca99c6044df3e4fdacbf57f8d42a380bbf41f`. Its Workers Builds check succeeded: build `7f8b4f15-e118-4f27-a7a0-8899e68fc302`, production version `0adeb322-190a-4a38-bc18-0626b18dc3ac`. All 15 source hashes and exact file set match checked sources. `generate-pregame-talk` version 15 is ACTIVE, JWT verification remains enabled, and both deployed source files match. The targeted saved assignment is repaired and independently read back. A documentation-only follow-up records these results. Connected GitHub tools cannot create commit comments; no commit comment was posted.

## v58.10 release summary

Restored and deployed **v58.10**.

- Field and lineup image: **18 / 30**, with large **30**, small **18**, and **(starting temp keeper)**.
- Referee PDF/Excel: full name, both numbers, and the keeper note.
- Player picker stays primary-number-only.

Jason’s saved Balanced assignment is repaired; the rest of the lineup is preserved. Seven test suites passed and deployment is verified. Browser visual review remains unavailable.

Reload the [Captain Portal](https://skorfc.net/admin.html) before exporting.

[Release](https://github.com/skorsolutions/skor-fc-site/commit/1c4b2c45d51fabb265e2db7ffe877d48cf490b75)

The connector cannot create commit comments. This matching summary is recorded in documentation and chat; no commit comment was posted.

# v58.9 — Clean player selection and mobile match setup (deployed)

- Simplifies Players beside the field: primary number, short name, one TEMP indication. Dual-number and keeper-duty captions remain on field markers and the referee sheet; bench/depth/substitution labels use primary numbers. Removes the legacy CSS-generated duplicate TEMP and avoids a second badge for an unnumbered TEMP shirt.
- Keeps complete identities for referee PDF/Excel and the clearly labeled full-name entry/edit field. Previous-name selection displays short labels but preserves the complete selected value. Editing an existing fill-in restores its complete stored name; no player name or saved lineup is rewritten.
- Moves Match Fill-ins and Keepers below the field/player workspace into two panels. They stack at full width on phones, with single-column forms, 44-pixel controls, wrapped row content and actions on separate rows. Removes the keeper editor's redundant preview caption.
- Potential Positions is closed by default in a native keyboard-accessible disclosure. Saved positions and the export checkbox remain independent of visibility.
- **Affected files (14):** `admin.html`, `matches.html`, `gameday.html`, `keeper-plan.css`, `keeper-editor.js`, `lineup-marker.js`, `tests/verify-keeper-plan.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/LINEUP-EXPORT.md`, `docs/MATCH-KEEPERS.md`, and this note.
- **Verification:** Keeper/HTML/SVG behavior checks cover primary-only off-field cards, on-field emphasis, one TEMP for numbered/unnumbered players, short/full identity separation, full referee names, no repeated keeper preview, and closed Potential Positions. HTML structure checks verify both setup forms are outside the narrow rail and IDs remain unique. Seven affected suites pass: keepers, lineup export, referee card, Strategy animation, saved TEMP directory, clock and score privacy. Edit-handler verification restores the complete referee name from the short-label roster. Browser rendering remains unavailable because Chromium exits with sandbox `setsockopt: Operation not permitted`; mobile CSS/DOM checks do not establish rendered browser verification.
- **SQL/database status:** No migration, query, production data write, permission or Edge Function change. Existing full-name validation, saved identity reuse, match-specific jersey choice and referee output remain intact.
- **Live status:** Implementation release [`6ab72d06a4a7e80e10066952dc47c4593a4434bb`](https://github.com/skorsolutions/skor-fc-site/commit/6ab72d06a4a7e80e10066952dc47c4593a4434bb) was published to main from `390454e9c5cbde3dbaec0fb2ca7b82ac0ba618f6`. Workers Builds succeeded: build `00edd3a0-8bba-4c72-b4d4-09824d162f1e`, production version `5a897dbd-bd67-47ca-984b-9d1c46e969d5`. All 14 hashes and the exact release diff match the checked local source. A documentation-only follow-up records verification. Commit-comment creation is unavailable in the connected GitHub tools; no commit comment was posted.

## v58.9 release summary

Deployed **v58.9**.

- Player picker: short names, primary numbers, one TEMP marker.
- Dual numbers and keeper notes stay on the field and referee sheet.
- Fill-in and keeper panels now stack at full width on phones.
- Potential Positions stays hidden until clicked.

Full names are preserved for the referee sheet. Seven test suites passed; no database changes. Browser visual checks remain unavailable.

Reload the [Captain Portal](https://skorfc.net/admin.html).

[Release](https://github.com/skorsolutions/skor-fc-site/commit/6ab72d06a4a7e80e10066952dc47c4593a4434bb)

The connector cannot create commit comments. This matching summary is recorded in documentation and chat; no commit comment was posted.

# v58.8 — Readable keeper numbers and TEMP names (deployed)

- Implements the approved visual draft: outfield cover has a large primary number and smaller spare; the starting keeper has a large keeper number and smaller primary. Both retain primary / spare order. Normal single numbers retain their size.
- Fixes cut-off TEMP names including `Anton- TEMP` and `Malik - TEMP`. Names wrap and TEMP appears once as a separate badge. This is display cleanup only; no saved name is edited. SVG name plates and substitute rows grow, with extra clearance before subsequent export cards.
- Applies to Lineup Builder markers, PNG/JPG, public Matches, Crowd Game Day and Strategy circles/PNG/GIF. Bench/list chips allow wrapping. Referee PDF/Excel, published JSON, roster numbers, AI context and backend rules are unchanged.
- **Affected files (14):** `admin.html`, `matches.html`, `gameday.html`, `strategy.js`, `keeper-plan.css`, new `lineup-marker.js`, `tests/verify-keeper-plan.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-strategy-animation.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/LINEUP-EXPORT.md`, `docs/MATCH-KEEPERS.md`, and this note.
- **Verification:** Six affected suites pass: keepers, lineup export, referee card, Strategy animation, clock and score privacy. Tests execute the actual editor/public/Crowd HTML and SVG renderers, check large/small keeper-number hierarchy, Anton/Malik TEMP badge cleanup, long-name wrapping, name-plate bounds, HTML escaping and existing role/persistence behavior. Browser visual verification remains unavailable: Chromium exits with sandbox `setsockopt: Operation not permitted`; the approved generated picture is a design draft, not an application screenshot.
- **SQL/database status:** No migration, query, persistent data write, schema/RLS or Edge Function change. The active pregame function remains version 14. Display behavior derives from existing saved keeper duties and TEMP identity flags.
- **Live status:** Implementation release [`2d21e048ec13788350ca223667d5dbd681c4aba8`](https://github.com/skorsolutions/skor-fc-site/commit/2d21e048ec13788350ca223667d5dbd681c4aba8) was published to main from `38c5ed633f9d09c2a398eea3558d98ac2a53a04f`. Its Workers Builds check succeeded: production build `d6253897-f2df-4251-b08b-5fac1d024f3c`, version `d6711af8-65ff-4359-bdce-3ec680f9cccb`. All 14 source hashes and the exact release file set match the checked local sources. A documentation-only follow-up records verification. GitHub commit-comment creation is unavailable through the connected tools; no commit comment was posted.

## v58.8 release summary

Deployed **v58.8**.

- Outfield cover: large primary number, smaller spare.
- Starting keeper: large keeper number, smaller primary.
- Anton/Malik TEMP labels wrap with a separate TEMP badge.

Updated across lineup views, image exports, Game Day and Strategy. Six test suites passed; no database changes. Browser visual verification remains unavailable.

Reload the [Captain Portal](https://skorfc.net/admin.html).

[Release](https://github.com/skorsolutions/skor-fc-site/commit/2d21e048ec13788350ca223667d5dbd681c4aba8)

GitHub commit comments are unavailable through the connected tools. This matching summary is recorded in documentation and chat; no commit comment was posted.

# v58.7 — Match keepers and spare jerseys (deployed)

- Adds **Keepers for this match** in Lineups. Choose a regular/temporary starter and potential cover, with an editable spare-number list (initially 30) and a select-or-type jersey field for each keeper. Players may share one spare or receive distinct numbers. Changing the starter moves him to GK and preserves the displaced standard-formation player on the bench.
- Keeps primary roster/TEMP numbers intact and displays `12 / 30` beside the player's parenthesized duty. Regular starter: **starting keeper / backup keeper**. Temporary starter: **starting temp keeper / secondary temp keeper**. Cover does not promise keeper minutes. Removing an assignment removes its spare number/label; cross-match copies clear assignments while retaining spare suggestions.
- Integrates current-board PNG/JPG and referee preview/PDF/Excel, saved variations/Final updates, Captain/Crowd Game Day, public Matches, Strategy snapshots/exports and protected pregame AI lineup context. The shared rule module is packaged with the updated JWT-protected `generate-pregame-talk` function. PDF/Excel keep the existing 26-row, one-page form; keeper names/duties use compact two-line cells and dual-number Excel cells are text.
- **Affected files (22):** `admin.html`, `matches.html`, `gameday.html`, `keeper-plan.js`, `keeper-editor.js`, `keeper-plan.css`, `ref-game-card.js`, `ref-game-card.css`, `strategy.js`, `supabase/functions/generate-pregame-talk/index.ts`, `supabase/functions/generate-pregame-talk/keeper-plan.js`, `package.json`, `tests/verify-keeper-plan.mjs`, `tests/verify-ref-game-card.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-strategy-animation.mjs`, `tests/verify-portal-activity.mjs`, `docs/MATCH-KEEPERS.md`, `docs/REF-GAME-CARD.md`, `docs/LINEUP-EXPORT.md`, `docs/PROJECT-HANDBOOK.md`, and this note.
- **Verification:** Ten relevant suites pass: keepers, referee card, lineup image, Strategy animation, persistent clock, score privacy, ribbon order, TEMP directory, bulk jerseys and portal activity. Tests execute actual editor handlers, viewer protection, shared/distinct numbers, starter swaps, freeform, validation, JSON roundtrip/copy isolation, public/Crowd/captain adapters, SVG rendering and Excel name/number/style generation. Stale build assertions were refreshed; the activity report fixture now supplies its existing fixed test clock to the helper, and workbook inspection uses built-in ZIP decompression instead of a blocked subprocess. An additional Equipment suite reaches a pre-existing stale sign-out-source assertion in unchanged `player-portal.html`; Equipment code is unchanged by this release.
- **Database verification:** Approved captain RLS context inserted a transient fixture, checked shared spare persistence, marked it Final, changed the secondary spare to 31 through `update_production_lineup_state`, and checked both captain and anonymous published projection. All operations rolled back. Before/after: 37 saved variations, 21 roster rows, identical complete lineup digest `274942cf0c9ec54af5876901291de521`. No real lineup or jersey assignment was changed.
- **SQL/database status:** No migration, schema, RLS, grants or physical jersey-inventory change. New fields live in existing lineup JSON. An authenticated Edge Function update is part of this release; its authorization, origin restrictions, identity minimization and `store: false` behavior are retained.
- **Live status:** User explicitly requested coding and deployment. Implementation release [`86ba17a67880f0207dccdf97d95bac5dae21c4db`](https://github.com/skorsolutions/skor-fc-site/commit/86ba17a67880f0207dccdf97d95bac5dae21c4db) was published to `main` from base `2c5cbd3de1b71c428a9128bd11638ef00a80a39c`. Its **Workers Builds: skor-fc-site** check succeeded on 2026-10-24 at 08:07:24 UTC: build `b37a06f2-d25d-4505-920c-110541be0bb5`, deployed version `0fa935f8-9ab0-4a2e-9b4a-7d85028b5298`. The exact 22-file diff and every blob hash match the checked local sources. `generate-pregame-talk` version 14 is ACTIVE with `verify_jwt: true`; independent source readback matches both packaged files. A documentation-only follow-up records these results. Direct live HTTP and rendered desktop/phone/PDF/Excel checks remain unavailable: the executor proxy cannot be reached and Chromium exits with `setsockopt: Operation not permitted`. These limitations do not constitute visual/browser verification. The connected GitHub tools expose no commit-comment creation operation; no comment was posted.
- Workflow/data contract: `docs/MATCH-KEEPERS.md`. Reload the Captain Portal after deployment, open Lineups → **Keepers for this match**, then save/publish the chosen assignments.

## v58.7 release summary

v58.7 is deployed. Lineups now support starting, temporary and backup keepers with shared or separate spare jerseys. Numbers and labels carry through lineup images, referee PDF/Excel, Game Day, public Matches, Strategy and AI context.

Ten relevant test suites and rollback-only database checks passed. Cloudflare and the pregame function deployments are verified. No migration or real lineup changes were made. Browser visual checks remain unavailable.

Reload the [Captain Portal](https://skorfc.net/admin.html) and open **Lineups → Keepers for this match**.

[Release](https://github.com/skorsolutions/skor-fc-site/commit/86ba17a67880f0207dccdf97d95bac5dae21c4db)

The connector cannot create GitHub commit comments. This matching summary is recorded in repository documentation and chat; no commit comment was posted.

# v58.6 — Player and captain activity repair (deployed)

- Fixes missing Captain Portal recording, missing foreground/return updates in the Player Portal, and an activity report that displayed session start instead of latest activity.
- Includes approved console accounts without player profiles, avoids duplicating linked captains, labels each portal, and uses last seen for sorting and the seven-day filter. Records only authorized foreground/recent use, throttled to five minutes; hidden/idle pages do not keep someone active indefinitely.
- Refreshes the visible report every minute and on return; refresh errors retain loaded results and sign-out/account changes invalidate stale responses. Existing events/legacy history remain intact; previously unrecorded visits are not invented.
- **Affected files (10):** `admin.html`, `player-portal.html`, `portal-activity.js`, `package.json`, `tests/verify-portal-activity.mjs`, `tests/verify-portal-activity-db.sql`, `docs/sql/PORTAL-ACTIVITY.sql`, `docs/PORTAL-ACTIVITY.md`, `docs/PROJECT-HANDBOOK.md`, and this note.
- **Verification:** Portal-activity, score-privacy and ribbon-order suites passed. Covers restored sessions, visibility/focus, idle/heartbeat throttling, retry, duplicate suppression, account isolation, stale auth/report responses, source labels, captain-only entries, last-seen display/filtering, escaping, script syntax and IDs. Existing CSS/navigation remain unchanged. Actual rollback-only production role/persistence tests passed: player/captain recording, console-only account readback, session reuse/idle rollover, old-recorder compatibility, and player/viewer/unlinked/anonymous restrictions. Independent before/after activity digest and legacy/unrelated row counts are unchanged. RLS remains on, direct table grants are zero and anonymous RPC execution is revoked. Security advisors flag the two intentionally authenticated SECURITY DEFINER activity RPCs; their server-side identity/role checks, empty search paths, revoked anonymous execution and denied direct table access were verified. These are expected API notices ([advisor reference](https://supabase.com/docs/guides/database/database-linter?lint=0029_authenticated_security_definer_function_executable)); the new player/last-seen index has an informational [unused-index notice](https://supabase.com/docs/guides/database/database-linter?lint=0005_unused_index). Browser control and a signed-in browser session are unavailable; rendered use remains unverified.
- **SQL/database status:** Explicitly approved and applied on 2026-10-19 as migration `20261019065353 repair_portal_activity`. Exact executed SQL: `docs/sql/PORTAL-ACTIVITY.sql`, SHA-256 `08ad288a7c4ee5a3b971dddfe19f5fba453ade13649049ea5e7ebda95f0df250`; only the source audit header was updated afterward. Extends the existing activity table with source/account-only support and indexes, adds guarded authenticated RPCs, and preserves the old recorder as a compatibility wrapper. No existing event/access claim or unrelated feature data changes. No Edge Function deployment. Rollback-only post-migration role/persistence verification passed and no test write persists.
- **Live status:** User approved the exact migration and complete publication file set on 2026-10-19. Database is applied and verified. Frontend release [`1ab0a7c329367e87b9f1ee025d5e3235e3f3736c`](https://github.com/skorsolutions/skor-fc-site/commit/1ab0a7c329367e87b9f1ee025d5e3235e3f3736c) was published to `main` from base `88bf9d8f7b259240fcad01c117008e7e9ba86df2`. Cloudflare production build `04a9f078-d6cf-4247-bed8-06606fbf0b90` succeeded; deployed version `35561a6e-8e15-4605-8b75-0f26ee7de33e`. Exact ten-file release diff and all Git blob hashes match checked sources. Direct live-source HTTP verification is unavailable because the environment cannot connect to its proxy. Open portals need one reload to receive the tracker.
- Exact scope and deployment sequence: `docs/PORTAL-ACTIVITY.md`. The available GitHub connector cannot create commit comments; a release summary must not claim that one was posted.

## v58.6 release summary

Done—v58.6 is deployed. Player Activity now tracks both captain and player portals and shows the latest activity instead of session start.

The approved database update is applied. Recording, permissions, and three regression suites passed; Cloudflare deployment succeeded. Existing history was preserved. Browser visual testing remains unavailable.

Refresh your portal once to activate the fix. Previously missed visits cannot be reconstructed.

[Release](https://github.com/skorsolutions/skor-fc-site/commit/1ab0a7c329367e87b9f1ee025d5e3235e3f3736c)

The connector cannot create a GitHub commit comment. This matching summary is recorded in repository documentation and chat; no commit comment was posted.

# v58.5 — Equipment and Lost & Found (deployed)

- Implements a new Captain Equipment tab and shared Equipment Store, borrowing, Lost & Found and notifications in both captain/player portals. Tracks ball bags, ball entries/quantities, cone sets/cone quantities and other equipment. Captain inventory includes add/edit/retire/restore, individual/batch custody and history.
- Players request gear and return dates; captains approve/reserve and separately confirm physical handoff. Returned gear stays allocated until a captain confirms receipt/condition. Whole-bag approvals/handoffs include contents; child reservations/missing stock block whole-bag availability. Custody never changes team ownership.
- Missing/found reports support personal and team items, private photos, location/date, known/unknown owners, finder/owner messages with captain assistance, and resolved archives. Captain-reviewed inventory links mark missing quantities unavailable; sightings do not restore stock. Captain **Announce to team** creates a team-only in-app notification, never a public homepage announcement. No emails/SMS/WhatsApp/background push are implemented or sent.
- Preserves existing navigation geometry, original buttons and handlers, and personal ribbon ordering. New cards/forms stack on phones, controls are at least 44 pixels, and native dialogs scroll inside a bounded viewport. Failed drafts remain retryable, duplicate clicks are blocked, account changes clear private state, and mutation receipts prevent duplicate saves after transport retries.
- **Affected files (12):** `admin.html`, `player-portal.html`, `equipment.js`, `equipment.css`, `package.json`, `tests/verify-equipment.mjs`, `tests/verify-equipment-db.sql`, `docs/sql/EQUIPMENT.sql`, `docs/EQUIPMENT.md`, `docs/PROJECT-HANDBOOK.md`, `docs/deployment-notes.md`.
- **Verification:** Six local suites pass: Equipment controller/SQL contracts, ribbon-order, jersey-bulk, TEMP-directory, persistent-clock and score-privacy. Inline scripts parse, IDs are unique and original Captain Portal CSS/navigation/line endings are preserved. Rollback-only tests against the applied production SQL pass for captain, two players, viewer, unlinked-login and anonymous roles: approval/pickup/return gates, competing reservations, bag contents, reserved custody protection, missing-stock/recovery, team announcements, private finder messages, idempotent retry, batch custody and photo read/upload/immutability boundaries. Existing roster/jersey/TEMP/public-announcement counts are preserved. All feature tables and photo objects are empty after rollback. Post-migration checks confirm nine RLS tables, zero direct browser table grants, private bucket and correct MIME/5 MB limits. Advisors add only expected default-deny/unused-index and eight informational foreign-key-index findings; no new security ERROR/WARN. Rendered phone/tablet/desktop, binary Storage HTTP upload and actual signed-in browser roundtrips remain unverified due sandbox socket restrictions. Local PostgreSQL/Docker are unavailable; the real production rollback test replaces the unrun disposable fixture check. The reconstructed snapshot lacks older lineup-export/referee-card/Strategy test files; those suites were not verified.
- **SQL/database status:** Explicitly approved and applied on 2026-10-14 as migration `20261014011026 add_equipment_and_lost_found`. Exact execution SHA-256: `c068ec79bffe8e5c520adc2c788108054c4a7014efbda227357695ae9b1c5d11`. `docs/sql/EQUIPMENT.sql` retains the executed statements with an updated audit-comment header. Creates private `skor_equipment` records/RLS/guarded RPCs/idempotency/history and private Storage bucket/policies. No real inventory, loan, custody, report, announcement or message is seeded; existing roster/access/matches/clock/jerseys/TEMP/lineups/AI/public announcements are preserved. No Edge Function change.
- **Live status / authorization:** User explicitly approved the exact migration and instructed deployment, superseding the earlier publishing hold. Backend is applied and verified. Frontend release [`b35bcd22f1b4a8d5c9f8f2dfa7c84c602b894225`](https://github.com/skorsolutions/skor-fc-site/commit/b35bcd22f1b4a8d5c9f8f2dfa7c84c602b894225) was pushed to `main`; its `Workers Builds: skor-fc-site` production check succeeded on 2026-10-14 at 01:14:44 UTC. Cloudflare build `16b47caf-6290-4a31-a2f5-8f87a56f7f8d`, deployed version `e58d7a3b-75a6-4319-af1a-d4640336dbd2`. The exact eleven-file release diff and every source hash match the checked local files. Direct live-source HTTP remains unavailable; rendered/browser checks remain unverified. Multi-team Lost & Found remains recorded as a future feature, with no cross-team sharing in this release.

- **Release summary:** v58.5 is deployed at https://skorfc.net/admin.html. Equipment is available in the Captain Portal, with a lending store in both portals, batch custody assignment, captain-approved borrowing, and confirmed pickup/returns. Lost & Found supports private photos/messages and team-only in-app announcements. Captains can add the team's actual gear in Equipment → Inventory. Approved database migration `20261014011026 add_equipment_and_lost_found` is applied. Six local suites and rollback-only production role/stock/privacy tests passed; all sample records were removed by rollback. Cloudflare production deployment succeeded. Rendered browser and binary Storage HTTP checks remain unverified. Release: [b35bcd22f1b4a8d5c9f8f2dfa7c84c602b894225](https://github.com/skorsolutions/skor-fc-site/commit/b35bcd22f1b4a8d5c9f8f2dfa7c84c602b894225). The connector cannot post GitHub commit comments; this matching release summary is recorded in the repository notes and chat.

# v58.4 — Bulk jersey custody handoffs (deployed)

- Adds per-jersey selection checkboxes, a select-matching header checkbox, Select all matching, Clear selection, a receiving-captain dropdown and Transfer selected. Captains can hand off a whole bag or a subset in one operation.
- Select all follows current inventory filters; selection persists across filter changes and the count/confirmation explicitly identifies selected rows outside those filters. The default active view excludes retired items, while an explicit All statuses selection can include them.
- Loads all active captains/super-admins from the existing protected directory. Refreshes that directory before the transfer, changes only Held By in one filtered UPDATE, independently reads back holders and reports partial or unverified results accurately. Repeated clicks are blocked and cancelled confirmations do not write.
- Reloads shared inventory after each attempt, preserves an open individual edit's new holder, and refreshes TEMP jersey labels. Numbers, kit, size, availability, notes, TEMP bindings, lineup identities and referee numbers are preserved.
- Adds touch-sized checkboxes/buttons and stacked phone controls. Keeps the existing individual jersey editor and intentional table scrolling. Ribbon and desktop/tablet/phone navigation layouts are unchanged.
- **Affected files:** `admin.html`, `jerseys.js`, `jerseys.css`, `jerseys-bulk.js`, `tests/verify-jersey-bulk.mjs`, `package.json`, `docs/PROJECT-HANDBOOK.md`, `docs/deployment-notes.md`.
- **Verification:** Bulk-jersey, ribbon-order, TEMP-directory, persistent-clock and score-privacy suites pass. New coverage includes recipient validation, filtered/hidden selections, cancellation, one custody-only write, independent readback, partial failures, reload persistence, preserved TEMP eligibility/numbers, open edit synchronization, duplicate clicks, view-only protection, captain-directory failure/retry and responsive/markup contracts. JavaScript parses and HTML IDs remain unique. Production RLS/grants, captain-directory guards and inventory triggers were inspected read-only; inventory count remains unchanged. Browser control and a signed-in captain session are unavailable, so rendered phone/desktop and real authenticated bulk transfer remain unverified.
- **SQL/database status:** No migration, schema, RLS/grant change or Edge Function change is required or performed. No actual jersey handoff, inventory-row mutation or production data change was made during development/testing. The existing custody field and timestamp trigger are reused; the number-sync trigger does not run for a custody-only update.
- **Live status:** Release [`3e6562e8d0d672e861932f417a2f9e14347bc8af`](https://github.com/skorsolutions/skor-fc-site/commit/3e6562e8d0d672e861932f417a2f9e14347bc8af) was pushed to `main` after the user's instruction to continue. The `Workers Builds: skor-fc-site` production check completed successfully on 2026-10-13 at 23:10 UTC. Cloudflare build `3b31e197-8848-41ef-977f-5d06cbb57c6c`, deployed version `a268f00a-a123-49cd-b0c7-c5d31c8ffc7d`. The exact eight-file release diff and every source hash matched the checked files. No actual jersey handoff was performed by publishing this feature. Direct live-source, rendered browser and real authenticated transfer verification remain unavailable in this environment.
- **Release summary:** v58.4 is deployed at https://skorfc.net/admin.html. In Jerseys → Inventory, captains can select individual jerseys or Select all matching, choose a receiving captain and transfer Held By together. Individual editing remains available, with touch-sized checkboxes and stacked phone controls. Jersey numbers, kits, sizes, availability, notes and TEMP assignments are preserved. Bulk-jersey, ribbon-order, TEMP-directory, persistent-clock and score-privacy checks passed. No migration or Edge Function change; deployment itself reassigned no live jerseys. Cloudflare production deployment succeeded for the linked release commit. Visual and signed-in transfer checks remain unverified. The connector cannot create commit comments, so this summary is recorded in the repository notes and chat; the required commit comment could not be posted.

# v58.3 — Personal ribbon order and saved TEMP names (deployed)

- Adds Ribbon locked / Unlock controls and a separate modal editor. Captains can move features with phone-sized arrows or desktop drag handles, preview the order, Lock & save, Cancel, or Reset to default.
- Saves each captain's own feature order to their authenticated account for reuse across devices. Preferences contain only feature IDs and do not grant access. Unknown/duplicate IDs are ignored and new features append in default order. Failed saves stay open for retry; account changes and sign-out clear old state.
- Preserves the existing desktop sidebar, tablet rail and phone scrolling ribbon. Original navigation buttons, route handlers, role restrictions, active states and responsive CSS are retained. Dragging exists only inside the modal, which has a scrolling list and visible action area.
- Completes the locally prepared TEMP-name dropdown using protected historic records. Four confirmed full names are available in the database; incomplete historical names are omitted. Selecting a name creates a new match-specific TEMP identity through the existing save flow, with a separate jersey choice for each game. Newly entered full names become reusable through their saved match record.
- **Affected files:** `admin.html`, `ribbon-order.js`, `ribbon-order.css`, `temp-player-directory.js`, `tests/verify-ribbon-order.mjs`, `tests/verify-temp-player-directory.mjs`, `package.json`, `docs/PROJECT-HANDBOOK.md`, `docs/deployment-notes.md`.
- **Integrations/surfaces:** Captain Portal navigation, personal Auth metadata preference, TEMP history/name entry, match-specific jersey assignments and the existing referee PDF/Excel full-name mapping. Existing match, clock, score privacy, lineup publishing, public pages, AI and permanent-roster workflows are preserved.
- **Verification:** Ribbon-order, TEMP-directory, persistent-clock and score-privacy npm suites pass. Coverage includes per-captain account isolation and cross-client preference reads, save failure/readback validation, cancel/reset, phone arrows, desktop drag, preserved original buttons, auth refreshes and sign-out races; TEMP history pagination/deduplication, new match identity creation, full-name validation, separate jerseys, view-only write protection and referee rendering. Inline JavaScript parses and HTML IDs are unique. Source comparison confirms original navigation markup, route handlers and existing responsive CSS match production. Browser control and a signed-in captain session are unavailable, so rendered phone/tablet/desktop and live authenticated save/reload checks remain pending.
- **SQL/database status:** No migration, schema, RLS, grant or Edge Function change required or applied. Prior user-approved data corrections updated two TEMP names and one misspelled event entry; independent readback confirmed four complete saved names, seven total TEMP records and preserved match/jersey values. This frontend preparation performs no additional production writes. Personal order is written only when a captain explicitly uses Lock & save after the feature is available.
- **Live status:** The user explicitly authorized deployment on 2026-10-13. Release [`e54702002a7c7a10bdd81dbc152c2c020689f1ed`](https://github.com/skorsolutions/skor-fc-site/commit/e54702002a7c7a10bdd81dbc152c2c020689f1ed) was pushed to `main`; `Workers Builds: skor-fc-site` completed successfully at 17:09 UTC. Cloudflare production build `03124c41-1cb7-497b-ab47-0b6a5b83226e`, deployed version `0560fee8-169e-4e69-8650-650928b3fa4d`. The exact nine-file release diff and every published source hash were verified against the checked local files. Direct live-source HTTP remains blocked by the unreachable executor proxy and the web tool cannot access the admin page; rendered and signed-in browser checks remain unverified.
- **Release summary:** v58.3 is deployed at https://skorfc.net/admin.html. Captains can Unlock, reorder and Lock & save their personal ribbon across devices. The TEMP dropdown reuses four confirmed full names for referee forms, with jerseys selected per game. Existing phone/tablet/desktop navigation layouts and handlers are preserved. Ribbon, TEMP-directory, persistent-clock and score-privacy checks passed. No migration or Edge Function deployment; approved name corrections are already saved. Cloudflare's production deployment succeeded for the linked release commit. Visual and signed-in browser verification remain unavailable. The connector cannot create commit comments, so the same release summary is recorded here and in the chat; the required commit comment could not be posted.

# v58.3 — Second user-confirmed TEMP full name (data only)

- On 2026-10-13, the user clarified the second historical TEMP player's full name, explicitly resumed work after a pause, and instructed that the earlier mistaken additional name be ignored.
- Updated one existing `match_temp_players.display_name` using exact row ID, match ID and original-name guards. No related game-event entries needed renaming.
- **Affected files:** This local deployment note and `docs/PROJECT-HANDBOOK.md`; no application-source change.
- **Database work:** One existing TEMP row updated through guarded DML. ID, match link, jersey number, null inventory assignment and active status were preserved. No new player record, migration, schema, policy, permission or Edge Function change. Private player names and IDs remain in the database/conversation, not public-repository documentation.
- **Verification:** Independent readback confirmed the corrected identity, unchanged jersey/match data, four complete saved names, seven total TEMP rows and no record for the ignored name.
- **Live status:** Data correction only. The UI draft remains local; no GitHub push or website deployment.

# v58.3 — User-confirmed historical TEMP name correction (data only)

- On 2026-10-13, the user supplied the correct full spelling for one historical TEMP identity. Updated that existing `match_temp_players.display_name` and the matching game's misspelled `match_events.player_name` using exact row IDs, match ID and original-name guards.
- **Affected files:** This local deployment note and `docs/PROJECT-HANDBOOK.md`; no application-source change.
- **Database work:** Two existing rows updated through guarded DML. No migration, schema, policy, permission or Edge Function change. Jersey assignments/numbers, match links, IDs and active status were preserved. Private player names/IDs are retained in the database and conversation, not this public-repository documentation.
- **Verification:** Independent readback confirmed both corrected names, unchanged match links/jersey values and active TEMP status, seven total TEMP rows, three distinct complete saved TEMP names and zero event rows with the original misspelling.
- **Live status:** Database spelling correction performed under the user's data-population/correction instructions. The v58.3 UI draft remains local, not pushed or deployed; production application remains v58.2. A second supplied name is awaiting identity clarification before any old record is renamed.

# v58.3 — Saved TEMP full names (local draft, not deployed)

- Prepares a native Previous TEMP players dropdown using the existing protected database history, including archived match fill-ins. Full names are deduplicated; first-name-only records remain unchanged and are not suggested as complete names.
- Picking a name clears the jersey choice, and the existing save flow creates a new match-specific identity. New/edited records require a first and last name so the referee form receives the complete display name.
- The ribbon remains unchanged. The reordering proposal preserves phone scrolling, tablet navigation and the desktop sidebar, with a separate panel opened by Unlock; the proposal is recorded in the handbook.
- **Affected files:** `admin.html`, `temp-player-directory.js`, `tests/verify-temp-player-directory.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/deployment-notes.md`.
- **Integrations/surfaces:** TEMP player management, match-specific identity/jersey assignment and existing referee PDF/Excel name mapping. No permanent-roster, public-page, AI, clock or navigation behavior change.
- **Verification:** Focused local checks passed for history pagination/deduplication, full-name validation, reused identities creating new match records, clearing old jerseys, view-only write protection, referee-name rendering, inline JavaScript syntax and unique HTML IDs. Desktop/tablet/phone ribbon markup and all existing responsive CSS were compared with current production source and are identical. Production schema/RLS and historical names were inspected read-only; ambiguous/unlinked historical event identities were not merged. Browser control and a signed-in captain session are unavailable, so rendered mobile/desktop review and authenticated browser save/reload remain unverified.
- **SQL/database status:** No migration, production row mutation, or Edge Function change required or performed. Historic full names already exist in `match_temp_players`; the draft loads them dynamically rather than duplicating them in a new table or public source file.
- **Live status:** Local draft only. No GitHub push, release or deployment. Production remains v58.2.

# v58.2 — Scoring beside the official timer (deployed)

- Places the Captain Portal Game Day scoreboard and Record Event controls directly below the official clock, before the full Official Gameplan and Crowd Scoring sections.
- Makes phones follow the same panel order so lineup, Crowd, RSVP and attendance cannot push scoring down the page. Retains the sticky phone scoreboard, two-column touch buttons and event-entry bottom sheet.
- **Affected files:** `admin.html`, `docs/PROJECT-HANDBOOK.md`, `docs/deployment-notes.md`.
- **Integrations/surfaces:** Captain Portal layout only. Existing clock/goal handlers, timestamps, Supabase persistence, score privacy, Player Portal, public pages, Crowd, exports and AI behavior are unchanged.
- **Verification:** Persistent-clock and score-privacy regression suites passed, including inline JavaScript syntax and unique IDs. Desktop/phone document order and responsive CSS checks passed. All inline scripts and moved panel contents exactly match v58.1. Browser control and a signed-in captain session are unavailable, so rendered desktop/phone review and authenticated persistence checks remain unverified.
- **SQL/database status:** No SQL, database, migration, or Edge Function change is required or was performed.
- **Live status:** Release [`d0a4778d3eb6d484b6393a51868adedfede2d262`](https://github.com/skorsolutions/skor-fc-site/commit/d0a4778d3eb6d484b6393a51868adedfede2d262) was pushed to `main` and the connected `Workers Builds: skor-fc-site` production check completed successfully on 2026-10-12. Cloudflare build `2d5e9801-596e-41ba-a6d6-3fc9dc0e4e1a`, deployed version `718bca75-4ec5-4618-ab24-92d3557cd102`. The GitHub release diff contains only the three documented files and inline JavaScript remains identical. Direct live-source HTTP verification could not be performed because the executor proxy is unreachable and the web fetch tool cannot access `admin.html`.
- **Release summary:** The connector has no commit-comment creation operation. Release details are included here and in the chat handoff; a GitHub commit comment cannot be posted through the available connector.

# v58.1 — Private match scores (live)

- Removes scores and scorer summaries from public Home and Match Center, and removes squad W/D/L, GF, GA and GD records so temporary/prospective players can browse the team without seeing negative match results.
- Preserves fixtures, field information, calendar actions, the public official clock, published lineups, discipline, MOTM identity, roster, and individual player season highlights.
- Keeps score access in the authorized Player Profile and Captain Portal. Crowd event submission remains available; the Crowd scoreboard, pending goal counts, goal feed and goal confirmation/dispute controls are omitted.
- Replaces public per-match goal loading for season highlights with the safe no-argument `get_public_player_season_stats()` aggregate projection. Public MOTM captions omit stored free-text explanations that may mention a score.
- **SQL needed:** Yes. Applied `docs/sql/SCORE-PRIVACY.sql`, migration `restrict_public_match_scores`, adds restrictive read policies for official/Crowd goals and goal reports, preserves approved portal reads, and adds the narrow public aggregate RPC. The policies use the existing active claimed-player and approved portal checks, never user-editable metadata or mere login status.
- **Database changes performed:** The user approved the SQL and publication on 2026-10-03. Applied migration `20261003225430 restrict_public_match_scores`. Anonymous and unlinked logins see zero goal records; approved players and captains retain all official goals and the player recent-match RPC. Existing match/player/event/report row counts are unchanged. No Edge Function change is required.
- **Verification:** Frontend privacy tests, inline JavaScript/unique-ID checks, persistent-clock tests and lineup-export tests passed. Read-only production schema, aggregate output, role-predicate and existing protected player-score function checks passed. The current published announcements contain no numeric score pattern. Real anonymous, unlinked, linked-player and captain role queries passed after migration. The safe aggregate remains anonymously available. Security advisors report the intentionally public definer aggregate, whose narrow output/search path/grants were verified; other findings concern existing objects. Chromium could not be downloaded in this environment, so rendered desktop/phone visual review remains pending.
- **Live status:** Production release [`4eb58c932756e36908db1d4ef076b51501cfc496`](https://github.com/skorsolutions/skor-fc-site/commit/4eb58c932756e36908db1d4ef076b51501cfc496), merged through PR #1, is live on `skorfc.net`. Cloudflare's Workers build succeeded (build `5d6c69a3-2161-4a31-9643-0652d9c9abfd`, version `1814304f-0dc4-40b2-b66d-4fff984e92ac`). Home, Matches, Players, Squad, Crowd Game Day and Captain Portal serve v58.1 markers and exactly match approved source. Anonymous production HTTP requests return zero goal rows and the safe season-stat/clock projections. All unrelated repository files and existing GitHub/Cloudflare hosting settings were preserved.
- **Release summary:** Recorded in chat and on merged PR #1 with the production commit link. This GitHub connector supports PR comments but cannot create the commit comment requested by the repository instructions.
- **Affected files:** `admin.html`, `gameday.html`, `index.html`, `matches.html`, `players.html`, `squad.html`, `package.json`, `tests/verify-score-privacy.mjs`, `tests/verify-lineup-export.mjs`, `docs/sql/SCORE-PRIVACY.sql`, `docs/SCORE-PRIVACY.md`, `docs/GAME-DAY-CLOCK.md`, `docs/PROJECT-HANDBOOK.md`, and this deployment note.
- Complete access rules, approval scope and release sequence: `docs/SCORE-PRIVACY.md`.

# v58.0 — Strategy Scene Bundles and local GIF animation

- Upgrades each Strategy scene into a parent **Scene Bundle** with ordered animation sub-scenes such as 1.1 ball right, 1.2 ball center, and 1.3 ball left.
- Adds bundle and sub-scene creation, duplication, reordering, renaming/editing, and removal while automatically renumbering the visible hierarchy.
- Adds Slow, Normal, and Fast preview for the selected bundle only. Unrelated tactical bundles never play as one continuous animation.
- Adds a browser-local looping GIF export for each Scene Bundle and keeps a high-resolution PNG export for the selected sub-scene. Tactical images are not uploaded for rendering.
- Adds a shared captain Scene Bundle library grouped by game/Tinker and tactical category, with same-name overwrite, Edit/update/rename, Add copy, delete, direct GIF export, and snapshot-based reuse.
- Preserves all existing saved Strategy rows. A legacy flat scene becomes a one-step bundle at load time, and new saves retain a first-frame compatibility mirror.
- Extends the explicitly published Pregame Talk context with ordered bundle sub-scenes, set pieces, player/opponent movement, ball movement, and tactical marks. Drafts, Tinker bundles, and library-only bundles remain excluded from AI.
- Adds responsive phone controls, focused regression coverage, a vendored MIT-licensed `gifenc` 1.0.3 encoder, and `docs/STRATEGY-ANIMATION.md`.
- **SQL needed:** Yes. The approved local migration `20260927220904_add_strategy_scene_bundles.sql` was applied as Supabase migration `20260927223330 add_strategy_scene_bundles`.
- **Database changes performed:** Created the empty captain-only `strategy_scene_bundles` table with RLS, least-privilege grants, event/category/name uniqueness, JSON keyframe limits, audit fields, and supporting indexes. Existing `match_strategies` and all other tables and rows were preserved. Policy, grant, constraint, and index checks passed; Supabase advisors found no new security issue, with only expected unused-index notices for the new empty table.
- **Edge Function deployment:** The approved `generate-pregame-talk` update was deployed as active version 13 with JWT verification enabled. The deployed source was checked for ordered `sub_scenes`, animation step counts, and the separation rule for unrelated bundles. The function sends the approved match/captain context to OpenAI with `store: false` only after an authenticated captain deliberately generates a Pregame Talk.
- **Live status:** Production release commit `a3f912637a3f0e1153906bb9397c3da29aab3708` was verified on `skorfc.net` on 2026-09-27. Captain Portal served `captain-portal-v58.0-strategy-animation-bundles` with `strategy.js?v=58.0` and `strategy.css?v=58.0`. The live HTML, Strategy JavaScript/CSS, all browser-required `gifenc` runtime modules, and the vendored license exactly matched the repository files.
- Affected assets: `admin.html`, `strategy.css`, `strategy.js`, `vendor/gifenc/*`, `supabase/migrations/20260927220904_add_strategy_scene_bundles.sql`, `supabase/functions/generate-pregame-talk/index.ts`, `package.json`, `tests/verify-strategy-animation.mjs`, `docs/STRATEGY-ANIMATION.md`, `docs/PROJECT-HANDBOOK.md`, and this deployment note.

## v57.0 — Public official match clock and timestamped Match Center

- Shows the captain-controlled official clock on the public Home featured match and current-game schedule row while the match is in the first half, halftime, or second half.
- Shows the same official clock prominently on the selected Match Center scoreboard and on the current-game list row.
- Reconstructs running time every second from the Supabase server anchor, so viewers see smooth persistent time without making a database request every second.
- Refreshes the safe public clock projection every five seconds and public match status, score, and timestamped events every 30 seconds.
- Labels Match Center goals, cards, and fouls with explicit **Official MM:SS · Half** timestamps; historical events remain labeled **Official time not recorded** instead of receiving guessed minutes.
- Keeps the existing database trigger as the timestamp authority. Captain Game Day now blocks a new live event until the official clock is in the first or second half, while edits preserve the event's original timestamp.
- Adds `get_public_match_clocks()`, a narrow read-only RPC for published matches. It exposes only clock calculation fields and no Crowd access, invite, participant, voting, captain, or write data.
- Verification: JavaScript syntax, duplicate-ID checks, public clock calculations, migration security/grants, direct anonymous RPC execution, persistent-clock suite, and lineup/referee-card regression suites all passed. Production browser/DOM checks then confirmed the released page structures and build markers.
- **SQL needed:** Yes. The approved migration `20260927134927_expose_public_match_clock.sql` was applied as Supabase migration `20260927134927 expose_public_match_clock`.
- **Database changes performed:** Added only the read-only `get_public_match_clocks()` function and its least-privilege execute grants. The migration contains no table or row mutation; existing match, session, and event data was preserved. Anonymous execution returned only the seven documented clock fields and zero unpublished rows. Supabase advisors correctly report the intentionally public `SECURITY DEFINER` endpoint; the projection, published-match filter, empty search path, explicit qualification, and revoked `PUBLIC` grant were validated. No Edge Function deployment was required.
- **Live status:** Production release commit `8dbc56e4aa071f4580d5ae414c5c36c3ce7e6ab9` was verified on `skorfc.net` on 2026-09-27. Home served `public-home-v57.0-official-live-match-clock`, Match Center served `public-match-center-v57.0-live-official-clock`, Captain Portal served `captain-portal-v57.0-public-official-match-clock`, and the deployed `public-match-clock.js?v=57.0` exactly matched the repository asset. The anonymous production RPC returned only the documented seven fields. Its returned sessions were already at full time, so no clock was expected to be visible during the verification window.
- Affected assets: `index.html`, `matches.html`, `admin.html`, `public-match-clock.js`, `tests/verify-match-clock.mjs`, `tests/verify-lineup-export.mjs`, `tests/verify-ref-game-card.mjs`, `supabase/migrations/20260927134927_expose_public_match_clock.sql`, `docs/GAME-DAY-CLOCK.md`, `docs/PROJECT-HANDBOOK.md`, and this deployment note.

## v56.3 — Referee-card Excel one-page layout repair

- Fixes Excel player rows whose names and jersey numbers could be vertically cut off.
- Narrows the roster sequence and jersey-number columns, gives the player-name column the useful remaining width, and centers the sequence numbers.
- Uses 18.5-point roster rows to preserve readability without pushing the referee signatures below the page.
- Removes the competing fixed Excel scale percentage and explicitly enables one-page-wide/one-page-tall fit with automatic page breaks disabled.
- Uses 0.18-inch print margins so the right-side referee fields and the final **Linesman 2** row remain inside one US Letter landscape page.
- Preserves the existing 26 player rows, full-name/TEMP ordering, missing-cell repair, editable header mapping, PDF layout, and read-only integration boundaries.
- Verification: referee-card, lineup-export, and persistent-clock suites; JavaScript syntax; Excel archive integrity and print metadata; and a generated one-page Letter landscape render confirming the complete right edge and **Linesman 2** line.
- Documentation: updates `docs/REF-GAME-CARD.md` and the durable project handbook with the Excel sizing and print rules.
- **SQL needed:** No.
- **Database changes performed:** None. No Supabase migration or Edge Function deployment is required.
- **Live status:** Published to GitHub `main` in release commit `27f20c7`. The connected Cloudflare production deployment is live; the public Captain Portal v56.3 build marker, visible v56.3 label, and v56.3 `ref-game-card.css` / `ref-game-card.js` asset references were verified from `skorfc.net`.
- Affected assets: `admin.html`, `ref-game-card.js`, `tests/verify-ref-game-card.mjs`, `tests/verify-lineup-export.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/REF-GAME-CARD.md`, and this deployment note.

## v56.2 — Referee-card PDF layout repair

- Rebalances the one-page US Letter landscape layout so the referee header, Weather/Field row, and Sportsmanship section no longer overlap.
- Increases roster text legibility while preserving all 26 printed player rows and the one-page output.
- Centers populated team, coach, opponent, league, field, date, and scheduled-time values horizontally and vertically within their underlined form fields; roster player names remain left-aligned for readability.
- Keeps the Excel export and all v56.1 missing-cell handling unchanged.
- Adds regression checks for the print-grid spacing, centered field rules, larger roster type, and v56.2 asset versions.
- Documentation: updates `docs/REF-GAME-CARD.md` and the durable project handbook with the approved PDF layout rules.
- **SQL needed:** No.
- **Database changes performed:** None. No Supabase migration or Edge Function deployment is required.
- **Live status:** Published to GitHub `main` in release commit `eb632c2` and deployed through the connected Cloudflare production build. The live Captain Portal v56.2 marker and exact `ref-game-card.css`/`ref-game-card.js` assets were verified from `skorfc.net`.
- Affected assets: `admin.html`, `ref-game-card.css`, `ref-game-card.js`, `tests/verify-ref-game-card.mjs`, `tests/verify-lineup-export.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/REF-GAME-CARD.md`, and this deployment note.

## v56.1 — Referee-card blank Excel cell repair

- Fixes **Download Excel** failing with `Excel template cell B31 is missing` when the sanitized organization workbook omits XML nodes for completely blank handwriting rows.
- Missing cells that will remain blank are now left untouched. If a selected squad is large enough to need an omitted cell, the exporter creates it in the correct worksheet row and column and inherits the nearest same-column template style.
- Keeps all v56.0 roster rules unchanged: starters plus Substitutes only, full permanent-player names, TEMP players last, duplicate/missing-number validation, and all 26 physical rows available for printing or handwriting.
- Adds a regression fixture that confirms `B31` is absent from the template and verifies that the exporter contains both safe missing-blank handling and missing-populated-cell creation.
- Documentation: updates `docs/REF-GAME-CARD.md` and the durable project handbook with the blank-cell rule.
- **SQL needed:** No.
- **Database changes performed:** None. No Supabase migration or Edge Function deployment is required.
- **Live status:** Published to GitHub `main` in release commit `9ca552a` and deployed through the connected Cloudflare production build. The live Captain Portal v56.1 marker and the exact repaired `ref-game-card.js` asset were verified from `skorfc.net`.
- Affected assets: `admin.html`, `ref-game-card.js`, `tests/verify-ref-game-card.mjs`, `tests/verify-lineup-export.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/REF-GAME-CARD.md`, and this deployment note.

## v56.0 — Referee game-card print and Excel export

- Adds a separate **Ref Game Card** action beside lineup PNG/JPG export.
- Uses the current selected scheduled game and current Lineup Builder board, including only starters and the named Substitutes bench.
- Uses permanent players' full roster names, sorts permanent players by jersey number, and appends match-specific TEMP players with their assigned jersey numbers.
- Preserves all 26 physical player rows from the supplied organization layout; unused rows remain blank for handwritten, last-minute additions.
- Auto-fills opponent, date, field, scheduled kickoff, coach, and team colors. The export preview allows one-time header corrections without changing Supabase.
- Blocks output for Tinker/no-game boards, an empty squad, more than 26 players, stale identities, missing jersey numbers, or duplicate jersey numbers.
- Adds a phone-capable preview and one-page US Letter landscape **Print / Save PDF** flow.
- Adds a match-specific **Download Excel** flow that preserves the official styling and applies the `A1:L36` one-page print area.
- Sanitizes the committed Excel template so no historical opponent or player list is stored in the public repository; current roster data is inserted only in the captain's browser.
- Connected behavior: reads existing `matches`, current lineup state, `team_roster`, `match_temp_players`, and TEMP jersey assignments. It does not modify Production / Final, attendance, Game Day, Crowd Scoring, public Matches, Notebook, Strategy, or AI context.
- Verification: focused data/ordering/validation/template tests, Captain Portal inline-JavaScript parsing, existing lineup-export and persistent-clock suites, generated Excel inspection/rendering, and responsive-layout contract checks. Live desktop/phone review remains part of post-deployment verification.
- Documentation: adds `docs/REF-GAME-CARD.md` and updates the durable project handbook.
- **SQL needed:** No.
- **Database changes performed:** None. No Supabase migration or Edge Function deployment is required.
- **Live status:** Published to GitHub `main` in release commit `bf25c69` and deployed through the connected Cloudflare production build. The live Captain Portal v56.0 marker, Ref Game Card control, JavaScript, responsive print CSS, and valid Excel template archive were verified from `skorfc.net`.
- Affected assets: `admin.html`, `ref-game-card.js`, `ref-game-card.css`, `assets/SKOR-Ref-Game-Card-Template.xlsx`, `package.json`, `tests/verify-ref-game-card.mjs`, `tests/verify-lineup-export.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/REF-GAME-CARD.md`, and this deployment note.

## v55.2 — Opponent-18 Gameplan crop and larger jerseys

- Crops the Shareable Gameplan Export at the opponent's 18-yard line, removing the opponent goal, goal area, and penalty area from the picture.
- Widens the visible pitch from 720 to 800 pixels and uses the real cropped proportion of `68:88.5` instead of rendering the complete 105-metre field.
- Enlarges on-field jerseys from `68 × 60` to `100 × 88` pixels and scales their numbers, role labels, player names, TEMP labels, and captain badge for better phone readability.
- Remaps canonical full-pitch vertical positions into the cropped field without changing saved lineup coordinates. Adds a small export-only goalkeeper adjustment to avoid a center-back/goalkeeper label collision at the larger size.
- Keeps the in-portal preview and PNG/JPG download on the same SVG renderer. Bench, Potential Positions, every enabled substitution wave, quote, notes, Crowd Game Day, public Matches, saved lineups, and AI context are unchanged.
- Verification: all Captain Portal inline JavaScript parses; the renderer-contract test validates the crop dimensions, coordinate transformation, opponent-box removal, larger jerseys, goalkeeper spacing, shared preview/download renderer, and documentation; the persistent-clock suite still passes. An actual `3-2-3-2` export fixture with eleven starters, a captain, and three substitutes was rendered and visually checked after user approval.
- **SQL needed:** No.
- **Database changes performed:** None. No Supabase migration or Edge Function deployment was required.
- Affected assets: `admin.html`, `tests/verify-lineup-export.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/LINEUP-EXPORT.md`, and this deployment note.

## v55.1 — Lineup-style Gameplan picture

- Rebuilds the Shareable Gameplan Export around the same vertical `68:105` field proportion used by the Lineup Builder, Crowd Game Day, and public Matches.
- Replaces the old circular on-field markers with maroon jersey/shirt silhouettes containing the saved jersey number, plus role, optional player name, TEMP label, and captain badge.
- Uses the exact canonical saved formation coordinates instead of rescaling the occupied players to fill a wide landscape field.
- Matches the lineup presentation with striped grass and proportionally placed halfway line, center circle, penalty areas, and six-yard boxes.
- Keeps one renderer for the live preview and PNG/JPG downloads, so the preview is the exported picture.
- Preserves the existing named bench, optional Potential Positions, every enabled substitution wave, quote, notes, dynamic-height reflow, and WhatsApp-ready download workflow.
- Verification: all Captain Portal inline JavaScript parses; `test:lineup-export` validates the pitch ratio, canonical-coordinate mapping, jersey marker, shared preview/download renderer, and removal of the old circular on-field marker; the existing persistent-clock suite still passes. A rendered `3-2-3-2` fixture was visually checked for pitch proportions, jersey spacing, labels, captain badge, bench flow, and clipping.
- Documentation: adds `docs/LINEUP-EXPORT.md` and updates the durable project handbook.
- **SQL needed:** No.
- **Database changes performed:** None.
- Affected assets: `admin.html`, `package.json`, `tests/verify-lineup-export.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/LINEUP-EXPORT.md`, and this deployment note.

## v55.0 — Persistent official match clock

- Adds a captain-authoritative match clock that persists through refreshes and closed apps by storing a Supabase elapsed-time anchor and server start timestamp.
- Adds 40/45-minute halves, pause/resume, an explicit Halftime action with a separate break timer, second-half continuation from exactly 40:00/45:00, and explicit Full Time.
- Synchronizes clock phase changes with the existing Scheduled → 1st Half → Halftime → 2nd Half → Final match status flow.
- Adds visual/vibration warnings when the regulation halftime/full-time threshold is reached; the referee remains authoritative and the phase never changes automatically.
- Adds score-neutral **SKOR Foul** and **Opponent Foul** actions to captain scoring, plus server-derived official timestamps on new captain goals/cards/fouls, Crowd goals/cards, and Crowd referee/foul reviews. Captain, Crowd, and public event feeds display the captured time; historical events are not assigned guessed minutes.
- Adds 10/15-minute substitution cadence, Defense/Midfield/Strikers/Mixed wave groups, optional exact absolute match minutes, two-minute **GET READY** reminders, and **SUB NOW** alerts.
- Carries wave group/timing metadata through saved lineup JSON, exports, Production / Final, Captain Game Day, and Crowd Game Day while preserving older saved lineups.
- Separates official clock state from Crowd access: configuring or running the clock does not automatically open Crowd Scoring.
- Documentation: adds `docs/GAME-DAY-CLOCK.md` and updates the durable project handbook with the state machine, data contract, security boundary, deployment order, and operational checklist.
- Verification: the automated clock test passes; all inline JavaScript in `admin.html`, `gameday.html`, and `matches.html` parses; shared JavaScript modules parse; HTML IDs are unique; and whitespace/error checks pass. Live schema checks confirmed all clock/event timestamp columns, constraints, the supporting foreign-key index, the enabled event-stamping trigger, and authenticated-only grants for the new/updated RPCs. Supabase security/performance advisors were rerun: the clock changes add no new warning/error, while the fresh supporting index has the expected initial unused-index informational notice; unrelated pre-existing project findings remain.
- **SQL needed:** Yes — `supabase/migrations/20260926203049_add_persistent_match_clock.sql`.
- **Database changes performed:** The approved migration was applied successfully as `20260927001357 add_persistent_match_clock`. Existing Game Day sessions and match events were preserved; historical event times were not backfilled or guessed. No Edge Function deployment was required.
- **Live status:** Published to GitHub `main` and deployed through the connected Cloudflare production build; production asset markers and representative desktop/phone layouts were checked after deployment.
- Affected assets: `admin.html`, `gameday.html`, `matches.html`, `package.json`, `tests/verify-match-clock.mjs`, `docs/PROJECT-HANDBOOK.md`, `docs/GAME-DAY-CLOCK.md`, this deployment note, and `supabase/migrations/20260926203049_add_persistent_match_clock.sql`.

## v54.3 — 3-2-3-2 lineup formation and project handbook

- Adds **3-2-3-2** with `LB, CB, RB / LDM, RDM / LAM, CAM, RAM / LCF, RCF`, plus the goalkeeper.
- Makes the formation available in the Lineup Builder and as an opponent shape in Strategy.
- Carries the exact role names through Potential Positions, saved lineup variations, lineup exports, Strategy imports, Game Day, Production / Final, public Matches, and AI strategy context.
- Repairs the existing **4-5-1** public Game Day and Matches renderers so published lineups do not fall back to the 4-2-3-1 coordinates.
- Adds `docs/PROJECT-HANDBOOK.md` as the living cross-chat system reference and `AGENTS.md` as the permanent requirement to read and update it after every build.
- Records one consolidated upfront authorization step for public full-source publishing so future chats do not interrupt a release with repeated file-specific confirmations.
- Establishes a two-location release summary rule: every production release must be summarized in the chat handoff and in a GitHub comment on the release commit.
- Verification: JavaScript syntax passed for the shared modules and every inline script; automated consistency checks confirmed the exact 11-player role sequence in the builder, Strategy, Crowd Game Day, public Matches, and Production / Final role ordering.
- **SQL needed:** No.
- **Database changes performed:** None.
- Affected assets: `admin.html`, `strategy.js`, `gameday.html`, `matches.html`, `AGENTS.md`, `docs/PROJECT-HANDBOOK.md`, and this deployment note.

## v54.2 — Shared named Strategy library

- Adds a shared **Saved Strategies** library that every approved captain can load from any device.
- Groups strategies by scheduled game and **Tinker / No Game**, with Load, Publish for AI, and Delete controls.
- Saving the same strategy name again within the same game or Tinker group overwrites the existing strategy using a trimmed, case-insensitive name match.
- Allows multiple named strategies per game while enforcing one published AI strategy per scheduled game.
- Keeps browser storage only as a recovery copy; **Save Strategy** is now the persistent captain workflow.
- Captain Notebook and Pregame Talk continue to use only the explicitly published strategy, never drafts or Tinker strategies.
- **SQL needed:** Yes.
- **Approved database changes:** Expanded `match_strategies` with game/Tinker grouping fields, normalized unique names, a one-published-strategy index, and the captain-only `publish_match_strategy(uuid)` transaction. Existing strategy data was preserved.
- Strategy migration filenames now match the exact versions recorded by Supabase so future CLI migration checks stay in sync.
- Affected assets: `admin.html`, `strategy.css`, `strategy.js`, `captain-notebook.js`, and `supabase/migrations/20260926181753_expand_match_strategy_library.sql`.

## v54.1 — Strategy scene controls and phone repair

- Adds clear **Rename selected** and **Remove selected** actions beside the strategy scene tabs.
- Keeps the editable selected-scene name field for quick inline changes and disables removal when only one scene remains.
- Rebuilds the Strategy workspace at phone widths so scene tabs, scene actions, drawing tools, pitch, and coaching controls remain inside the viewport.
- Adds larger invisible touch targets around players, opponent placeholders, and the ball without changing the exported tactic image.
- **SQL needed:** No.
- **Database changes performed:** None.
- Affected assets: `admin.html`, `strategy.css`, and `strategy.js`.

## v53.2 — Optional depth chart and named export bench

- Adds an export-only option to include or omit **Potential Positions / Depth Chart** without changing the saved lineup.
- Adds an **Available Substitutes** section that lists the actual players currently assigned to the lineup bench, including jersey numbers and TEMP labels.
- Reflows the export dynamically so the bench, optional depth chart, planned waves, quote, and notes cannot overlap as their contents grow.
- Expands Planned Substitution rows when names wrap instead of allowing text to collide or hiding later waves.
- **SQL needed:** No.
- **Database changes performed:** None.
- Affected file: `admin.html`.

## v53.1 — 4-5-1 lineup formation

- Adds **4-5-1** to the Lineup Builder formation choices.
- Uses a back four, four midfielders across, one advanced central midfielder, and one striker.
- The formation is supported by the tactical board, Potential Positions depth chart, saved variations, exports, and the published Game Day lineup.
- **SQL needed:** No.
- **Database changes performed:** None.
- Affected file: `admin.html`.

## v53.0 — Jersey inventory and TEMP assignments

- Adds a dedicated **Jerseys** area to the Captain Portal for physical walk-on/TEMP kit inventory.
- Captains can manage configurable kits, starting with **Maroon** and **White**, including kit names, color labels, display colors, and archived status.
- Every physical jersey records its kit, number, size, availability, captain custodian, and optional condition/storage notes.
- Jersey choices in Lineup Builder now come only from active kits and inventory marked **On Hand**.
- One inventory jersey can be assigned to each TEMP player for a match; the physical jersey number automatically becomes the TEMP player's lineup and Game Day number.
- The same physical jersey—or another kit jersey with the same number—cannot be assigned to two active TEMP players in the same match.
- Existing TEMP players and historical manual jersey numbers remain compatible.
- View-only portal users can review inventory; only captains and super admins can add or change kits and jerseys.
- **SQL needed:** Yes.
- **Approved database changes:** Added `team_kits`, `jersey_inventory`, and nullable `match_temp_players.jersey_inventory_id`, with indexes, synchronization triggers, captain-only write policies, approved-portal read policies, and least-privilege grants.
- Affected assets: `admin.html`, `jerseys.css`, `jerseys.js`, and `supabase/migrations/20260923171652_add_jersey_inventory.sql`.

## v52.10 — Match-squad-only planned substitutions

- Planned-substitution choices now include only players currently assigned to the field or the **Substitutes** area.
- Moving a player onto the field or bench immediately makes that player available in every wave.
- Removing a player from both areas automatically removes stale selections for that player from first- and second-half waves.
- The existing **Absent** action now removes the player from the wave selections and, because the player is no longer in the match squad, from all wave choices.
- Clearing the field and substitutes keeps wave names but clears their player selections.
- **SQL needed:** No.
- **Database changes performed:** None.
- Affected file: `admin.html`.

## v52.6 — Captain-confirmed player nickname memory

- Notes and debriefs now run a player-name check when a captain saves them.
- Unfamiliar likely player names open a confirmation dialog where the captain can match the name to an active roster player or mark it as not a player.
- Confirmed mappings are shared captain memory, so later AI requests can understand nicknames consistently.
- Historical WhatsApp organization and Pregame Talk generation receive only active-player first/preferred names, jersey numbers, and captain-confirmed aliases.
- The name checker sends only the current saved text plus that limited identity guide to OpenAI with `store: false`.
- The authenticated `check-player-names` Edge Function requires JWT verification and confirms captain access inside the function.
- **SQL needed:** Yes.
- **Database changes performed:** Added `captain_player_name_aliases` with normalized unique aliases, optional remembered non-player terms, roster and confirmer foreign keys, indexes, captain-only RLS, and least-privilege grants. No existing roster, notes, comments, or debriefs were changed.
- Updated assets: `admin.html`, `captain-notebook.css`, `captain-notebook.js`, `generate-pregame-talk`, `organize-whatsapp-note`, the new `check-player-names` function, and the alias migration.

## v52.5 — Useful player identity in AI context

- Captain-selected player comments now include the player's jersey number and first/preferred name in the protected AI context.
- Full names, email addresses, and other roster contact information remain excluded.
- Team-visible input may support constructive player-specific coaching when relevant.
- Private-to-captains input retains its protection: the generated team talk must not identify or imply who authored it.
- **SQL needed:** No.
- **Database changes performed:** None. Persistent nickname matching remains pending separate database approval.
- Updated assets: `admin.html` and `generate-pregame-talk`.

## v52.4 — Game context for selected player comments

- Every team or private player comment selected with **Use with AI** now shows its related matchup and game date in the Captain Notebook.
- The protected AI payload includes a structured `related_game` object with the match ID, kickoff date, home team, and away team for each selected comment.
- The AI is explicitly instructed to keep each player suggestion tied to that historical game and not confuse it with the upcoming target match.
- Player names and jersey numbers remain excluded from the AI payload.
- **SQL needed:** No.
- **Database changes performed:** None.
- Updated assets: `admin.html`, `captain-notebook.css`, `captain-notebook.js`, and `generate-pregame-talk`.

## v52.3 — Captain dropdown and player-input AI controls

- Replaces the unreliable captain-name datalist with a true dropdown populated from the active captain and super-admin list.
- The new get_notebook_captain_directory() RPC exposes display names only, requires an authenticated approved captain, and does not expose captain emails or roles.
- Adds **Use with AI** to team-visible and private-to-captains player comments in Game Day.
- Player comments are included only when a captain selects them, remain selected only for the current browser session, and are re-fetched server-side before AI use.
- The AI receives those entries explicitly as player input—not captain conclusions—without the player's name or jersey number.
- Private player comments are generalized so the generated talk cannot reveal the author or that the source was private.
- **SQL needed:** Yes.
- **Database changes performed:** Added one restricted, names-only captain-directory RPC. No tables, existing notes, player comments, or other data were changed.
- Updated assets: `admin.html`, `captain-notebook.css`, `captain-notebook.js`, and `generate-pregame-talk`.

## v52.2 — Historical WhatsApp note imports

- Adds an **Import WhatsApp Note** workflow to the Captain Notebook for older game discussions.
- Records the original captain name and original message date/time separately from the authenticated user who performs the import.
- Requires every WhatsApp import to be attached to a game and clearly labels imported entries in the Notebook feed.
- Adds a WhatsApp-only feed filter plus visible **WhatsApp** and **AI organized** labels.
- Captain names are suggested from existing Notebook and debrief history while still allowing an older or unlisted captain name.
- The optional **Organize with AI** action runs only after an authorized captain deliberately presses the button. It sends only the selected pasted text to OpenAI, uses `store: false`, and is instructed to preserve the captain's meaning without inventing tactical claims.
- The authenticated `organize-whatsapp-note` Supabase Edge Function requires JWT verification and checks `is_skor_captain()` again inside the function.
- **SQL needed:** Yes.
- **Database changes performed:** Added `source`, `attributed_captain_name`, `source_occurred_at`, and `ai_organized` to `captain_notebook_entries`, with constraints requiring game, captain, and timestamp attribution for WhatsApp imports. Existing notes were preserved and default to `source = 'manual'`.
- Affected files: `admin.html`, `captain-notebook.css`, `captain-notebook.js`, `supabase/functions/organize-whatsapp-note/index.ts`, `supabase/migrations/20260920124706_add_whatsapp_notebook_attribution.sql`, and this deployment note.

## v52.1 — AI Pregame Talk and improved debriefs

- Adds an editable **Pregame Talk** generator to the Captain Notebook for a selected upcoming match, with tone, length, formation context, and captain-priority controls.
- Grounds suggestions in completed captain-shared debriefs, selected-game attendance/availability, the current generator inputs, and general soccer strategy.
- Private Notebook notes, debrief drafts, RSVP notes, and individual player assessments are not sent to OpenAI.
- AI requests run through the authenticated `generate-pregame-talk` Supabase Edge Function. The OpenAI key remains server-side, JWT verification is enabled, captain access is checked again inside the function, and model output uses a strict JSON schema.
- Generated talks remain editable and can be copied, printed, or saved into the existing Captain Notebook.
- Adds the debrief question **What improved from the previous match, and what caused it?**
- **SQL needed:** Yes.
- **Database changes performed:** Added the nullable `captain_match_debriefs.improvements_since_last_game` text column with a 3,000-character check constraint. No existing debrief rows were changed or backfilled.
- Affected files: `admin.html`, `captain-notebook.css`, `captain-notebook.js`, `supabase/functions/generate-pregame-talk/index.ts`, `supabase/migrations/20260920050804_add_debrief_improvements_since_last_game.sql`, and this deployment note.

## v52.0 — Captain Notebook

- Adds an isolated **Captain Notebook** view to the Captain Portal without rewriting the existing Lineups, Game Day, Announcements, Roster, or Player Portal engines.
- Captains can record private or captain-shared notes and associate them with a match, player, and coaching category.
- Adds guided post-game debriefs covering overall performance, standout players, tactical observations, issues, position changes, and practice priorities.
- Adds a Captain Dashboard prompt for the newest past/final match that the signed-in captain has not completed a debrief for; private drafts can be resumed directly.
- Adds structured player-by-player observations with quick coaching tags and optional written detail. Confirmed match attendees are shown first when attendance is available.
- Each captain drafts independently. Drafts remain private to their author; completed reviews become readable by other approved captains.
- The portal detects a missing Notebook schema and shows a safe setup-pending state instead of affecting other live portal features.
- New isolated assets: `captain-notebook.css` and `captain-notebook.js`.
- SQL applied: `create_captain_notebook` plus `tighten_captain_notebook_grants`. The three new tables use RLS, author ownership checks, captain-only sharing, and least-privilege authenticated grants.

## v51.40 — Create announcements from scheduled games

- Each scheduled game now includes a **Create Announcement** action.
- The action opens the existing announcement editor and prefills the match type, current publish date, matchup, kickoff, arrival time, location, home/away status, and the reminder to bring both kits.
- The message ends with an **Additional notes** area and remains fully editable before publication.
- Creating the draft does not publish anything; the captain must still review it and press **Publish Announcement**.
- The scheduled match's saved arrival time is used when available, with the existing 45-minute fallback otherwise.
- **SQL needed:** No.
- **Database changes performed:** None.
- Affected file: `admin.html`.

## v51.39 — Reorder substitution waves

- Every first-half and second-half substitution wave now has **↑ Up** and **↓ Down** controls.
- Captains can add a new wave at the end and move it between existing waves.
- Reordering stays within the selected half and immediately renumbers all waves.
- The **Bench after this wave** calculations and lineup export order update immediately after a move.
- First and last waves disable unavailable move directions.
- Existing saved lineup data remains compatible because waves were already stored as ordered arrays.
- **SQL needed:** No.
- **Database changes performed:** None.
- Affected file: `admin.html`.

## v51.38 — Show every substitution wave on export

- The lineup image export no longer limits each half to four substitution waves.
- Every first-half wave is rendered in full; every second-half wave is also rendered when second-half export visibility is enabled.
- The substitutions card and total image height now grow dynamically so additional waves do not overlap the quote or gameplan notes.
- The previous `+ N more ... planned` summary is removed.
- The existing second-half export visibility toggle is preserved.
- **SQL needed:** No.
- **Database changes performed:** None.
- Affected file: `admin.html`.

## v51.37 — Overwrite same-name lineup variations

- Saving a lineup now updates the newest existing variation when the selected game and trimmed lineup name match.
- Name matching is case-insensitive, so `Balanced` and `balanced` are treated as the same lineup within one game.
- The same lineup name can still exist independently under different games.
- The rule applies to both **Save Variation** and **Copy Current to Game**.
- Existing historical duplicate rows are preserved; this change prevents new duplicates during normal captain saves.
- No Supabase schema, policy, or direct data changes were made.
- Affected file: `admin.html`.

## v51.36 — Bench tracker beneath substitution waves

- Each planned substitution wave now shows a compact **Bench after this wave** panel directly beneath it.
- The bench is calculated cumulatively: players entering are removed from the bench, players leaving are added, and each later wave starts from the prior wave's result.
- Second-half wave calculations continue from the completed first-half plan.
- Bench chips include the same player labels and jersey numbers used elsewhere in the lineup builder.
- This is a lineup-planning UI change only; no Supabase schema or saved-state changes are required.
- Affected file: `admin.html`.

## v51.35 — Restore Potential Positions in saved lineups

- The Potential Positions panel now redraws immediately after a player is assigned or moved on the formation board.
- Existing saved lineups with empty Potential Positions are automatically backfilled from their named field-slot assignments when loaded.
- Backfill merges with manually entered Potential Positions and prevents duplicate player entries.
- Freeform lineups remain unchanged because they do not have named formation slots to infer.
- Affected file: `admin.html`.

## v51.34 — Auto-fill Potential Positions

- Assigning a player to a named formation slot now immediately adds that player to the matching row in **Potential Positions**.
- Automatic additions are deduplicated. Reassigning a player to the same slot does not create duplicate entries.
- Moving a player to another field position adds the new potential position without removing previously recorded positions.
- Occupied field slots retain their tactical label (for example, `LB`, `CAM`, or `ST`) so the position remains visible beside the player.
- Freeform placement is unchanged because the custom board does not use named formation slots.
- Affected file: `admin.html`.






