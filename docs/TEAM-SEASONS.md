# Seasons and historical rosters — v58.44 (deployed)

The approved production migration `20261211182746_team_seasons_rosters_and_member_access.sql` was applied on 2026-12-11. Production verification found 20 current Fall 2026 members, 20 publicly listed players and zero private Spring 2027 members. Counts for accounts (21), profiles (23) and match events (103) matched before and after deployment.

## Captain workflow

Roster now has Seasons & season rosters, ahead of All Player Profiles. Fall 2026 is labeled explicitly and retains its existing payment memberships. Spring 2027 is prepared with zero members; captains select players individually. Add new season creates another empty group. Membership uses the existing dues membership table, so Roster and Payments agree without duplicating a player profile, assigning fees, fabricating payments or changing login state.

Save season details sets name, dates and optional public-roster visibility. Make current season & publish roster requires selected players, archives the prior current roster, and changes the current payment-season badge. Prior public roster names/numbers/positions/photos are captured and frozen. An explicit confirmation explains this action; archived roster selection is frozen. Shared financial groups can also be created through Payments; triggers register their season metadata and keep match links synchronized. Financial receipts/assessments remain untouched.

Schedule has an explicit Season selector; no season is inferred from the year. New and edited match saves persist season_id. Existing non-event fixtures are attributed to the existing current season during migration; existing event-linked games remain separate. Normal season links and Payments match links synchronize in both directions and reject assigning one match to two seasons. Repeated match creation and announcement posting retain the selected season/audience.

Announcements choose Public homepage/general or a named season. Season announcements are member/captain-only, enforced by an additional restrictive RLS policy. Homepage queries additionally exclude season announcements even if the browser is signed in as a captain. Publication date/active gates remain.

## Player access and history

Login/profile approval and season membership remain independent. Not carrying a player into Spring does not disable or recreate their login. Only selected members receive that season area, announcements, roster and published fixtures. Member access is independent of payment balance. An archived season remains visible to its earlier members. Current access checks use the approved linked regular/guest identity, never caller-provided player IDs or user_metadata claims.

My seasons shows only the caller's memberships and season-specific personal goals/assists/attendance/MOTM. Their original My Match Record remains an uncollapsed personal dashboard. Disabled access clears cached season data; account changes stop late reads/writes; visible sessions refresh season information every 30 seconds and on foreground. Guest users retain their separate guest portal and explicit match assignments.

Membership is enforced on upcoming-match, RSVP, team feedback, captain-chat and reaction APIs as well as direct personal match tables. Completed-match records preserve old memberships and actual participation while excluding unrelated new seasons. Public fixture/Final lineup publication remains the existing explicit public gate; season membership does not turn already-public match information into private information.

Lineup available-player choices and the Game Day regular-player picker follow selected season membership. Match TEMP players remain available and original saved identities, event records, match jerseys and old lineup renderers continue to resolve players after membership changes. Profiles, portal access controls and equipment/ledger history remain distinct.

## Public site

Homepage, Squad and Players label the selected roster, e.g. Fall 2026 roster. A season selector and default-closed Historical teams area expose only deliberately published season rosters. New private seasons never appear anonymously. Historical public names/numbers are frozen; selected-season stats derive from official events, including canonical guest identities, without public cards or private financial/contact fields. Successful empty catalogs clear an old public roster; transient failures retain the last verified view. Public season aggregate RPCs are intentionally narrow privilege-backed projections; all helper tables have RLS and no direct client grants.

## Data and mutation guarantees

Existing dues_groups/dues_members remain the season identity/membership source. New private team_seasons, season_roster_snapshots and season_requests add lifecycle, public snapshots and exact request receipts. Only captain edit roles can write; view-only captains can read. A single existing ledger advisory lock serializes season changes with money operations. Expected group revisions reject stale changes; unchanged uncertain retries return the original receipt, while changed payload/actor reuse is rejected. No opening paid markers, assessments, payment receipts, profile numbers, access states, attendance or match events are invented or overwritten.

## Validation

New tests execute controller retries, permissions, account changes, public selectors, disabled-access clearing and TEMP/TBD identity behavior. Disposable Postgres verifies empty Spring, only-selected access via both RPC/RLS, real receipt replay and conflicts, current/archive switching, frozen historical identity, unchanged login and opening payments. Native phone/desktop coverage checks selection, uncertain saves, current-season switching, private player areas, archives, new-season creation and mobile overflow. Existing suites remain required. All 35 suites pass locally and in [CI 48846524833](https://github.com/skorsolutions/skor-fc-site/actions/runs/48846524833), including native phone/desktop season, homepage and existing result/clock flows, and disposable Postgres 17 role/replay/archive tests. Per-season goals and MOTM are checked against another season. Source `a51b45b3848e342bc569fbf269d68a729d8ec9c1` is prepared on `feature/team-seasons`; the approved migration is applied. Exact SQL SHA-256 `c190b62636452ce701180a915f139302eea85ce2439d0c80191617809f22865f`. Read-only production checks confirm 20 public players match all 20 current Fall memberships.
