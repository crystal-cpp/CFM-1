# CFM-1 Development Status & Engineering Handoff

**Last Updated**: 2026-12-25

**Verification Policy (user-directed)**: Phases 1–4 retain their historical skipped-verification status. On 2026-12-18, the user confirmed that **all Phase 5 work is complete and has been verified with no errors**, superseding the earlier Phase 5A–5I skip instruction. This is recorded as user-confirmed verification, not as an assistant-run test claim. Verification requirements for Phase 6 onward remain active.

**Reviewed Source Baseline**: Latest corrective source baseline reviewed on 2026-12-25: `4eb98f2ef4dca48254037f33a7dca5d522d55580` (dirty-tracking regression coverage). Phase 5 completion/verification remains user-confirmed (2026-12-18); the 2026-12-25 debug pass is static inspection only and does not claim a local build or runtime test.

**Current Phase**: Phase 6A — Club Management, Finances & Board

**Current Milestone**: **Phase 6A — Club Management, Finances & Board (active).** Phase 5A–5N is complete and user-confirmed verified with no errors (2026-12-18). Latest commit `95167e2` includes CSV-backed youth-coach recruitment and persistence, field-specific academy training, 2006/07 UCL group standings/knockout progression, authoritative match events, dedicated MatchConclusion/POTM, schedule and squad refinements, shared UI theme foundations, and Phase5M/Phase5N regression test scripts. Phase 6A remains the active implementation milestone: separated financial ledgers, Board confidence/objectives and facility upgrades. Its exit gate now explicitly includes recovery and verification of the Windows UCRT64 build; the current godot-cpp static-library link stall is BLOCKED and unresolved. Phase 6B–6D remain scheduled. Phases 1–4 retain their prior skipped-verification record; Phase 6 verification remains active.



### Phase 6A Exit Gate — Build/Toolchain Recovery (Antigravity handoff; BLOCKED)

**Do not close Phase 6A or begin Phase 6B until this section's exit criteria are met.**

- **Earlier failure**: the extension DLL link failed with `cannot find -lgodot-cpp.windows.template_debug.x86_64`, indicating the expected static library was unavailable at the extension link step.
- **Attempted correction**: `SConstruct` was changed to capture the `godot-cpp` static-library target and make the extension depend on it (commit `a173c2f436783239a012124172fb1547c6582dce`, as previously reported). This change has not yet been validated by a successful local build.
- **Latest user observation (2026-12-25)**: SCons reaches `Linking Static Library godot-cpp\\bin\\libgodot-cpp.windows.template_debug.x86_64.a ...` and then appears frozen. The user reports 0% CPU and approximately 41 MB RAM. This is evidence of a stalled process, but does not identify whether the archiver, linker, SCons process, or another child process is responsible.
- **Current diagnosis**: ROOT CAUSE UNKNOWN. Do not record the dependency-order fix as successful and do not claim that the build is merely taking a long time.
- **Antigravity tasks**:
  1. Inspect current `SConstruct`, pinned `godot-cpp` revision, generated SCons scripts and target dependency graph. Verify the static-library target's actual output path/name matches the library requested by the extension linker.
  2. Reproduce with verbose SCons output; capture the exact command and identify the stalled child process (`g++`, `ld`, `ar`, `ranlib`, etc.). Check process state and whether the archive file exists, grows, or is locked.
  3. Determine and fix the real cause (build graph, command invocation, toolchain compatibility, archive corruption, stale artifacts, or another evidence-backed cause). Avoid arbitrary sleeps, manual renames, deleting `godot-cpp`, or changing its pinned revision without proof.
  4. Perform a clean Windows MSYS2 UCRT64 build with GCC 16.1.0, Godot 4.7 and `api_version=4.7`. Confirm successful creation of the `godot-cpp` static archive and `demo/bin/libfootball.windows.template_debug.x86_64.dll`; confirm no missing-library or undefined-reference errors.
  5. Run Godot project import/script validation and applicable regression tests. Verify Phase 6A finance/Board/objective/facility behavior and persistence, plus dirty-state tracking, managed-away full-time audio, match-result persistence and Save/Load.
  6. Append exact commands, environment/tool versions, outputs, test results, warnings and fixing commit(s) below. Distinguish automated results from manual checks.
- **Phase 6A exit criteria**: clean reproducible SCons build; static archive and GDExtension DLL produced; Godot validation and relevant regression tests pass; manual Phase 6A acceptance and Save/Load parity pass. Phase 6B remains scheduled until all criteria pass.
- **Status**: BLOCKED — no successful local build or runtime/regression run has yet been reported.

## Repository Audit — 2026-12-18 (latest source review)

### Phase 5 completion and Phase 6 handoff

- Latest `main` commit: `95167e2ac469f49e7b8fbf23c3c8abdb42f8b6eb` (`Expand career, match, and academy systems`). It updates the career shell, CompetitionView, MatchScene, CareerState, MatchEngine, player metadata and YouthAcademy; adds `MatchConclusion.gd`, `Phase5MRegressionTest.gd`, `Phase5NRegressionTest.gd` and `UITheme.gd`; and refines ScheduleView, SquadView and YouthView.
- Phase 5M additions include CSV candidate loading/hiring/releasing, affordability and duplicate checks, coach persistence, field-specific academy training, 2006/07 calendar/UCL scheduling, 8-group/32-club UCL standings and bracket structure, Schedule/Squad UI refinements and shared theme foundations.
- Phase 5N additions include authoritative match-event capture, dedicated MatchConclusion with POTM/scorers/cards/injuries/statistics, friendly history-only handling, domestic result accounting, UCL group/knockout progression and exactly-once/persistence regression coverage.
- Regression scripts `Phase5MRegressionTest.gd` and `Phase5NRegressionTest.gd` are present. The user explicitly confirms all Phase 5 work has been verified and reports no errors. This audit does not claim to have independently run those tests or a build.
- **Phase 5 is closed. Phase 6A is the active milestone.**

### Phase 6 starting point

- Phase 6A owns separated financial ledgers, Board confidence/objectives, objective rewards and tiered facility upgrades. Phase 6B senior positional training, 6C typography/player-card overhaul and 6D match-control/three-Playstyle presentation remain scheduled.

---

### Repository Debug Follow-up — 2026-12-25

**Reviewed source baseline**: `main` commit `4eb98f2ef4dca48254037f33a7dca5d522d55580` plus the immediately preceding corrective commits listed below. This was a GitHub source, configuration and CSV audit. No local Godot runtime, MinGW build, or automated regression suite was executed.

- **Build standard corrected**: `SConstruct` previously passed `-std=c++17`, while `src/CareerState.cpp` uses `std::string::contains()` (C++23) and `std::string::ends_with()` (C++20). The project now compiles its extension with `-std=c++23`. The pinned `godot-cpp` SCons/platform scripts were inspected and do not replace this flag. This resolves the source/configuration mismatch; it is not a claim that a build has passed.
- **Unsaved progress tracking corrected**: `demo/AppRoot.gd::_connect_dirty_tracking()` now listens to `balance_changed`, `inbox_updated`, and `standings_updated` in addition to date, squad, tactics and youth signals. `CareerState::commit_match_result()` emits the standings and balance signals, while `push_inbox_message()` emits the inbox signal; previously these mutations could bypass the Main Menu unsaved-progress prompt.
- **Away-side full-time reaction corrected**: `AudioManager.play_fulltime_reaction()` now compares the managed team's score with the opponent's score using `user_is_home`, rather than always interpreting the fixture from the home team's perspective.
- **Regression coverage added**: `Phase5KRegressionTest.gd` now checks victory/defeat audio outcomes for both managed HOME and AWAY fixtures. `CareerRegressionTest.gd` now checks that financial, inbox and standings mutations set AppRoot's dirty flag.
- **CSV/data checks**: the active club registry has 156 unique club rows; the 2006 player dataset has 1,716 rows with all club names resolving to the registry; all checked CSV rows have consistent widths. The formation dataset contains 38 formations, each with 11 slots and exactly one GK. These were static checks, not historical-data accuracy checks.
- **CI availability**: no `.github/workflows` files were present in the inspected repository tree, and no push-triggered Actions run was available for the source baseline. There is therefore no CI build/test result to report.
- **Remaining verification**: resolve the Phase 6A UCRT64 static-library linking stall, then run a clean Windows UCRT64 SCons build and Godot 4.7 regression/runtime checks locally. In particular, verify the managed-away win/loss sound, match result persistence, and that returning to the Main Menu after a match prompts to save.

**Corrective commits**:
- `df7357536985f43be503b04cfd0f28a6fd947e7b` — C++23 build flag.
- `10c90344f148b136cec93638d72989d57167e1ee` — AppRoot dirty tracking.
- `bf488086ae843f71477d98d3d886707de766f427` — away-side full-time result audio.
- `9d6d56682a6c8435610257dc95136071a03fcf3d` — away-side audio regression tests.
- `4eb98f2ef4dca48254037f33a7dca5d522d55580` — dirty-tracking regression tests.

---


## Historical Phase 5K Audit — 2026-12-18

### Phase 5K handoff to Phase 5M

- Latest commit: `20c44dda08b4ffd842f01619103ba982478f50f4` (2026-12-18), touching `demo/AudioManager.gd`, `demo/CareerShell.gd`, `demo/MatchHUD.gd`, `demo/Phase5KRegressionTest.gd` and `src/CareerState.cpp`.
- Dynamic stadium ambience is now driven by MatchHUD polling ball position, active-chance state and match minute. The importance classifier no longer treats every cup competition as a final; knockout-round labels are separated from actual finals.
- CareerShell now provides a header mute toggle and Manager-modal Master, Music, Atmosphere, SFX and Commentary volume sliders plus mute. MatchHUD now pulses the full scoreboard on goals. Regression coverage was expanded for dynamic ambience gain, home/away goal reaction tags, full-time result reactions, commentary event tags, cup-round classification, Manager audio controls and scoreboard pulse wiring.
- Phase 5K is handed off as implementation-complete for milestone sequencing, but verification is pending: the regression suite has not been run and no build or Godot runtime test is claimed. The away-goal home-crowd layer currently reuses `crowd_foul.wav`; a dedicated home-crowd groan/murmur asset remains a known polish gap.

### Phase 5M current source findings

- `demo/data/youth_coaches.csv` exists with header `Name,Age,Skill,Field,Wage` and 40 candidate rows, but `YouthView.gd` still hires a hard-coded coach. Candidate parsing/recruitment, field-specific Skill-scaled development, wage affordability/deduction and Save/Load persistence are not integrated.
- `ScheduleView.gd` still displays `XI ~` fitness badges and projected Starting XI fitness details. `SquadView.gd` still contains `Manage your squad here.` and has no Formation action button.
- Schedule chronology still needs exactly two July friendlies, late-August domestic league start and first UCL fixture after approximately 3–4 domestic matchdays. Real-world league formats and the 2006/07 UCL lifecycle remain incomplete. Shared restrained palette/theme and cross-screen visual acceptance remain open.

### Phase 5N current source findings

- Domestic standings recalculation and exactly-once result-commit foundations exist. Goal attribution remains synthesized rather than copied from authoritative MatchEngine events; UCL standings/knockout progression and the dedicated MatchConclusion/POTM/event timeline remain incomplete.
- No build, regression suite or runtime verification was run during this audit.

---

## Historical Repository Audit — 2026-12-10

### Repository baseline

- `main` is 378 commits ahead of `v0.4.0-alpha`, with 0 commits behind and 182 changed files in the GitHub compare.
- The newest commit at audit time is `553bfa5` (2026-12-08). No later gameplay implementation commits were present in the checked history.
- The repository remains in **Phase 5**. **Phase 5K is the active implementation milestone**; Phase 5J is user-confirmed complete. Do not label all of Phase 5 complete.

### Phase 5J source findings — HISTORICAL AUDIT SNAPSHOT (2026-12-10; superseded by user completion confirmation on 2026-12-11)

- **Player data**: `demo/data/players_2006_with_price.csv` contains 1,716 player records and the `Wage` and `Contract` columns. The wage value is assigned to the player model and CareerState exports `wage` and `contract_years`. `PlayerProfileModal.gd` displays both values. However, the current career-loading path assigns `SetContractYears(3)` rather than using the CSV `Contract` value; canonical contract parsing/write-back and expiry progression are not complete. The initial managed-club weekly wage bill is calculated, but recurring weekly payroll deduction and full Save/Load lifecycle are not established.
- **Youth Academy**: `CareerState.cpp` still seeds the six named fixed prospects. No automatic minimum-nine roster top-up or country-aware generated-name pipeline was found in the inspected source.
- **Former Tuesday League visibility**: promo-code redemption and a club-level lock helper exist. The helper is not evidence of a complete player-record visibility filter across every browsing/search surface.
- **Captain and SquadView**: `get_club_captain()` returns `-1` when no captain has been explicitly stored; highest-OVR default selection is not implemented. Blank-area deselection is not wired to the pitch/roster surfaces. `SquadView.gd` still contains “Manage your squad here.” and has no Formation action button.
- **Historical verification note**: these findings were source inspection, not runtime proof, and described the state before the user's 2026-12-11 completion confirmation. Do not use this snapshot to reopen Phase 5J or treat its listed items as current blockers.

### Phase 5M source findings — scoped, not implemented

- `demo/data/youth_coaches.csv` is not present in the repository. `YouthView.gd` still offers a hard-coded coach hire rather than loading candidate rows from CSV; no candidate recruitment workflow or field-specific Skill-scaled recruitment system was found.
- `ScheduleView.gd` still displays `XI ~` fitness badges and its fixture Details view still includes projected Starting XI stamina / recovery information.
- `SquadView.gd` still has the helper text and lacks the requested Formation action button.
- The project has existing dark-navy / green styling foundations, but the requested shared, restrained palette and cross-screen visual acceptance are not complete.
- Season chronology and Schedule / Squad refinements remain open; do not mark Phase 5M started or complete based on existing styling alone.

### Other Phase 5 boundaries

- **5K historical audit (2026-12-10)**: no `AudioManager.gd` implementation was found in the repository at that audit point. Phase 5K is now the active milestone; re-check current source as implementation proceeds.
- **5N**: no dedicated `MatchConclusion.gd` scene/script was found. Existing `PostMatchModal` and `CareerState.commit_match_result()` are foundations only; authoritative league/UCL accounting and the complete conclusion flow remain open.
- **5G–5I**: source implementation is recorded complete, but the previously documented regression-harness, build, migration and live Godot acceptance work remains deferred.

### Build configuration discrepancy — resolved 2026-12-25

The 2026-12-10 audit correctly identified that `SConstruct` passed `-std=c++17` despite the extension using C++20/C++23 standard-library features. The flag was updated to `-std=c++23` in commit `df7357536985f43be503b04cfd0f28a6fd947e7b`. A local build is still required; see the 2026-12-25 repository debug follow-up above.

---

## Latest Match Runtime Corrective Follow-up — 2026-11-22

Source-only corrective changes have been committed after the Phase 5E implementation baseline:

- MatchEngine now seeds the controlled player from the managed fixture side (HOME slot 9 / AWAY slot 20), exposes user-side index/chance helpers to GDScript, and rejects HOME/AWAY-local index remapping in direct selection and pass targets. Player indexes passed across the GDScript/C++ boundary are now expected to be absolute simulation indexes.
- Chance-start, interactive-event and chance-end notifications are queued during native simulation and flushed after the simulation step. Full-time waits for an active chance to finish; halftime flushes pending chance notifications after its transition.
- CareerState and MatchScene reassert the managed side after loading fixture lineups/benches. MatchPitch no longer overwrites preloaded club formations with demo defaults, resets its cached chance state between matches, guards stale pointer/chance callbacks, deduplicates GUI/unhandled input processing, and disconnects MatchEngine signals on tree exit.
- MatchHUD now guards duplicate engine signal connections and disconnects them on tree exit. TacticalScreen was inspected and already consumes the engine's user-side squad/bench snapshots, so no additional ownership branch was added there. PreMatchView already writes the managed XI and formation to the fixture side selected by managed club ID.
- **Verification status: user-confirmed working.** After these source changes, the user reported that the problem was fixed. The HOME/AWAY ownership, user-side controls and match-flow issues covered by this follow-up are now recorded as resolved based on the user's test. No independent assistant-run Windows UCRT64 build or automated runtime suite is claimed.

## 1. Milestone & Subsystem Status Matrix

| Subsystem / Milestone | Layer | Implementation Status | Verification Status | Notes | 
| ----- | ----- | ----- | ----- | ----- | 
| **Phase 1: `MatchEngine` Core** | C++23 | Complete | **Skipped by user direction** | 22-player simulation, `formations.csv`, match telemetry. | 
| **Phase 2A: Chance-Gated Scoring & Physics** | C++23 | Complete | **Skipped by user direction** | Chance-only goals, tactics/stamina coupling, direct input APIs. | 
| **Phase 2B: Match HUD & In-Match Tactics** | GDScript | Complete | **Skipped by user direction** | Desktop + Android gestures, live pause `TACTIC` overlay. | 
| **Phase 2C: Match Build & Regression** | SCons / GD | Complete | **Skipped by user direction** | Windows UCRT64 DLL & match regression suite passing. | 
| **Phase 3A: `CareerState` & Atomic Save/Load** | C++23 | Complete | **Skipped by user direction** | DLL built; `CareerRegressionTest.gd` Suites 1–6 passed. | 
| **Phase 3B: `CareerShell` Global Frame** | GDScript | Complete | **Skipped by user direction** | Fixed `Label` `"normal"` StyleBoxes, centered Manager modal, `KEY_C`/`ESC`. | 
| **Phase 3C: `DashboardView`, `InboxView`, `PlayerProfileModal`** | GDScript | Complete | **Skipped by user direction** | Suites 1–8 passed; `"board"` -> `"club"` routing and `YOUTH` mode verified. | 
| **Phase 3D: Phase 3 Acceptance Suite** | Both | Complete | **Skipped by user direction** | DLL built and Suites 1–8 passing on desktop & narrow viewports. | 
| **Phase 4A: C++ Squad, Tactics, GK Stats & Youth Bindings** | C++23 | **Complete** | **Skipped by user direction** | Swaps, strict GK-only Slot `0` guard, GK 6-stat export (`Diving`, `Reflex`, `Positioning`, `Reaction`, `Kicking`, `Physical`), fit OVR, roles/numbers, tactics, youth training/aging/promo. | 
| **Phase 4B: `SquadView`, `TacticsView`, `YouthView` & GK UI** | GDScript | **Complete** | **Skipped by user direction** | Procedural views wired into `CareerShell.gd`, `SquadView` drag-and-drop/click-swap GK-only Slot `0` lock, and `PlayerProfileModal.gd` 6-stat GK display. | 
| **Phase 4C: Phase 4 Build & Acceptance Suite** | Both | **Not required** | **Skipped by user direction — do not run** | Recompile DLL + run Suites 1–12 + manual cross-viewport QA + `*_2` cleanup. Existing coach-assignment/progression foundations remain part of Phase 4; CSV-backed recruitment and its hiring UI are moved to Phase 5M. Phase 5G source implementation is complete; its separate verification work is tracked below. |
| **Phase 5A: Season Calendar & ScheduleView Foundation** | Both | **Implemented in repository; chronology correction planned in 5M** | **Verification skipped by user direction** | July–May calendar and July pre-season friendlies exist in source. Current fixture chronology needs correction: complete all friendlies before competitive play, begin domestic league fixtures in late August, and delay the first UCL fixture until approximately 3–4 domestic league matches have been played. Phase 5M owns this schedule-generation correction and cross-view chronological consistency. Tabbed ScheduleView (`My Club Fixtures | League Matchdays | Results Archive`) and responsive layout are present. |
| **Phase 5B-1: Domestic Competition Foundation** | Both | **UI + source integration fix committed** | **Verification skipped by user direction** | `CompetitionView.gd` now prefers the active `CareerState.get_leagues_and_clubs()` registry, normalizes the canonical CSV schema for fallback loading, and calls the no-argument `get_league_standings()` API while adapting `club_name` / `played` / `points` fields to the view schema. Verify that clubs render for the managed league and other selected leagues after a fresh career. UCL fixture generation remains separate/deferred. |
| **Phase 5B-2: CompetitionsView Integration & Responsive UI** | GDScript | **Implemented in repository** | **Source inspection recorded; further verification skipped by user direction** | `CareerShell.gd` calls `_competitions_view.refresh_competitions()` when navigating to Competitions, in `refresh_all_views()`, and in `_on_standings_updated()` (commit `d43ba52`). `CompetitionView.gd` registry/standings integration follow-up is committed in `e2f9351`; commit `626f2d5` fixes the initial dropdown selection caused by the view being constructed before CareerState injection. It now selects the managed club's live league standings, preserves intentional league changes, and reselects the managed league when switching careers. `ScheduleView` responsive layout refinements are in `018eef5`. Verify match-result and AI-result updates plus desktop/narrow viewport behavior in Godot. UCL fixture generation, qualification and authoritative results remain deferred. |
| **Phase 5C: Pre-Match Center & Match-Flow Integration Foundation** | GDScript / CareerState | **Integration committed; complete result accounting not established** | **Runtime QA pending; remaining conclusion/accounting moved to 5N** | Dashboard / Schedule requests open `PreMatchView`; `MatchScene.launch_career_match()` applies match context and kit colors, defers final-whistle handling until an active chance ends, calls `CareerState.commit_match_result()`, and presents the existing `PostMatchModal` report before returning to CareerShell. This is plumbing only: do not infer that the complete dedicated conclusion, league W/D/L/points/GD accounting, UCL progression/result integration or friendly history-only rules are complete. These acceptance requirements are consolidated under Phase 5N. |
| **Phase 5C-2: Main Menu & Application Startup / Career Entry Flow** | GDScript / Scene Architecture | **Implemented in repository** | **Source inspection complete; runtime QA pending** | `demo/project.godot` starts `res://app_root.tscn`; `AppRoot.gd` owns `CareerState`, persistent `MatchScene`, `CareerShell`, `MainMenuView` and `NewCareerView`, with New / Continue / Load / Settings / Exit actions, automatic Dashboard entry, load-error handling and an unsaved-progress confirmation. Settings currently exposes fullscreen only; audio settings remain Phase 5K. Validate all transitions in Godot. |
| **Phase 5D-1: Club Registry Schema & Player CSV Metadata** | C++23 / CSV | **Implemented in source; dataset coverage complete** | **Historical/data QA pending** | Current source-level audit: 156 club rows, 13 columns (including Stadium), 28 leagues, 156 unique ClubIDs, 1,716 player rows, all player Club values matched, and all 156 clubs have at least one imported player. Historical accuracy as of 15 July 2006 remains unverified. NHHA72528 code and unlock UI are present; reward mapping still needs QA. |
| **Phase 5D: Historical Club Data & Structured Career Bootstrap** | C++23 / GDScript / CSV | **Source implementation complete** | **Build, regression, runtime and historical-data verification skipped by user direction** | Includes canonical ClubRecord/ClubID handling, all club metadata propagation, CSV parsing hardening, league-isolated fixtures/standings, bye-aware odd-team scheduling, pre-season pairing correction, career parser/test cleanup, and regression coverage for 156 clubs / 28 leagues, 11A7 ClubID 1098, 21-team La Liga, no odd-round double-booking and single-club Allsvenskan. Latest commit `0ea259c` adds stadium metadata, formation-aware XI selection, hidden youth-prospect lifecycle handling, match lineup/name integration and PreMatch formation/context synchronization. This records source implementation, not a successful local build or runtime pass. The 15 July 2006 historical-data audit remains open. |
| **Phase 5E: MatchEngine Realism, Stamina, Defensive Attributes & Movement** | C++23 / GDScript | **Implemented; user-verified** | **User testing confirmed; reported bugs resolved** | Includes stamina drain/telemetry/report handoff; attribute/OVR-weighted attacking chances; attribute-, fatigue-, role- and tactic-aware defensive tackles, duels, interceptions, blocks and clearances; defensive positioning, pressing, runner tracking, recovery runs and defensive-line behavior; movement steering; goalkeeper corridor handling; fitness-aware PreMatch selection; halftime flow; CareerState-backed lineup/bench payloads; authoritative live substitutions with five-sub/three-window limits and halftime allowance; post-match stamina/condition write-back; fixture-order club IDs/names and clash-resolved kit colors in MatchEngine; explicit user/opponent context aliases; user-relative chance triggers, opponent shooting, pass reception, scoring gates, defensive chance pacing and match telemetry; PreMatch HOME/AWAY fixture labels with user squad on the left and opponent scouting on the right; TacticalScreen user-side squad/bench/tactics/substitution handling; MatchHUD/MatchPitch labels sourced from MatchEngine. The user reports the previous match identity/control bugs are fixed and the current 5E behavior is working. No independent assistant-run build or automated simulation suite is claimed. |
| **Phase 5F: Stamina Persistence, Recovery, Injury & Match-Control Refinements** | C++23 / GDScript | **Implemented; user-verified** | **User confirms Phase 5F is finished in the repository** | Includes post-match stamina persistence and configurable daily recovery; injury generation, severity/countdown/clearance, matchday availability guards, injury-aware UI/Inbox and Save/Load; attribute/fatigue-aware dribbling balance; physical slide-tackle and loose-ball behavior; and GK Rush command-to-engine integration with responsive two-axis movement. The previously documented GK Rush blocker is superseded by the user's completion confirmation. No independent assistant-run clean build or automated regression suite is claimed. |
| **Phase 5G: Match Laws, Offside, Restarts & Disciplinary System** | C++23 / GDScript | **Complete — implementation milestone** | **All verification skipped by user direction — regression runner repair is not a blocker** | Current source includes intended-receiver offside checks at pass initiation, teammate kick-time offside flags, shared pass-flight and shot-flight active-involvement checks (ball contact/opponent interference), loose-ball advantage checks, own-half/level/restart exceptions, and _trigger_offside() which clears the active chance and awards an indirect free kick. Deliberate outfield and goalkeeper clearances reset the previous offside snapshot. Current source search shows identified offside stoppage paths funnel through _trigger_offside(...), which requests an indirect free kick; ordinary foul awards separately request direct free kicks. Goal kicks/corners/throw-ins use formal restart state/timer/signals; foul/free-kick coverage includes standing and slide challenge paths; yellow accumulation, second-yellow/direct-red, DOGSO heuristic, sent-off filtering and injury telemetry/CareerState handoff exist. Injury probability is independent of card probability; tackle injury generation currently targets non-GK managed-team players. MatchHUD/MatchScene restart labels, defensive-control gating, event commentary, injury summary handoff, pause-state/pause-icon synchronization, kit synchronization for both teams, CareerShell pause/visibility handling and [REF] commentary tagging are wired in source. demo/Phase5GRegressionTest.gd and F9 hook exist. Offside-specific tests now use bound deterministic hooks for both HOME and AWAY and assert position rules separately from active involvement (passive presence, ball contact and opponent interference); end-to-end probes drive the real BALL_IN_PASS and BALL_IN_SHOT update branches and assert the opponent receives an indirect free kick. The stoppage test uses the actual get_restart_state() enum (free kick = 4), is_restart_indirect() and is_restart_for_home() APIs. The shared involvement check now runs during both pass and shot flight. Remaining boundary/foul/injury scenarios still have unbound debug_* methods or fallback-only assertions; their restart getters and throw-in enum expectation also need correction. Deferred verification: add deterministic loose-ball advantage/no-follow-up-shot tests; repair remaining false-positive cases; verify restart sides/spots/takers/timers, card/DOGSO/dismissal behavior, injury mapping and full Phase 5F lifecycle; run MinGW UCRT64 SCons build and Godot 4.7 runtime/manual QA. These items do not change the source-implementation status above. No build or runtime tests were run in this audit. |
| **Phase 5H: Relative Team-OVR Chance Frequency & Goalkeeper Intelligence** | C++23 / GDScript | **Implementation complete; further verification skipped by user direction** | **Source milestone recorded 2026-11-29; exact bottom-text visual artifact not runtime-confirmed** | Implemented in source: active Starting XI OVR comparison with bounded symmetric chance pacing; GK Diving/Reflex/Positioning/Reaction parsing and attribute-scaled shot stopping; dynamic ball-aware goalkeeper positioning; New Career minimum-8-distinct-club selector filter; shared dark-navy/emerald styling; Tuesday League -> Premier League runtime normalization; explicit ClubID 1098 / 11A7 UCL registration; and offside-aware AI movement/pass target selection. The obsolete bottom-anchored yellow `_toast_label` and timer were removed from `MatchHUD.gd`; `show_toast()` remains a compatibility no-op. Legacy-save migration, equal/small/large OVR chance comparisons, GK behavior, 7/8/9-club selector cases, exact reported yellow artifact and desktop/narrow visual acceptance remain unverified. No clean build or Godot runtime test is claimed. |
| **Phase 5I: Match Clock, Stoppage Time, Knockout Extra Time, Kickoff Selection & Automatic Kit Resolution** | C++23 / GDScript | **Implemented in source; further verification skipped by user direction** | **Source fixes committed 2026-12-06; verification intentionally skipped by user direction** | Added independent 2–5 minute stoppage calculations for regulation and both ET periods, event counters, active-live-ball protection (including loose balls), restart clock progression, restart/dead-ball whistle handling and a three-minute hard cap. Eligible level knockout matches play two 15-minute ET periods; the interval applies +5 stamina points once, capped at 100%. Shootouts persist their scores and continue sudden death until a winner exists without an artificial random score. Kickoff selection reset and valid controlled-player-only ring behavior already exist. Manual kit switching is absent; CareerState owns a shared deterministic fixture-side resolver and MatchScene reuses its exact resolved pair, including double-clash contrast fallback. Squad double-click inspection with second-click suppression, GK six-stat profile and CSV-backed Playstyles are wired. Build, automated regression, Save/Load and Godot runtime verification are skipped by user direction; do not run or track them as blockers. |
| **Phase 5J: Youth Academy Data Integrity, Record Visibility & Squad Defaults** | GDScript / C++ / CSV | **Complete — user-confirmed 2026-12-11** | **Completion confirmed by user; no independent assistant verification claimed** | Phase 5J is closed as complete per the user's explicit confirmation. The detailed 2026-12-10 source-audit findings above are historical and superseded; do not carry them forward as open blockers. Dedicated MatchConclusion and authoritative competition result accounting remain Phase 5N. |
| **Phase 5A–5J: Schedule, Data, Match Realism & Career Integration** | C++ / GDScript / CSV | **Complete — user-confirmed Phase 5 verification** | **Verified by user; no errors reported (2026-12-18)** | Phase 5A–5J implementation is closed. Earlier Phase 5A–5I skip notes are superseded by the user's latest explicit confirmation that all Phase 5 work has been verified. |
| **Phase 5K: Audio System, Stadium Atmosphere, Commentary & Goal Celebrations** | GDScript / C++ / Audio | **Complete — user-confirmed Phase 5 verification** | **Verified by user; no errors reported (2026-12-18)** | Dynamic MatchHUD-driven crowd ambience, cup-importance classification, CareerShell audio controls, goal scoreboard pulse, reactions/commentary and expanded regression coverage are present. Historical generic away-crowd sample note is not a Phase 5 blocker under the user's completion confirmation. |
| **Phase 5M: Main UI Visual Identity, Youth-Coach Recruitment, Season Chronology & Schedule/Squad UI Refinement** | GDScript / Godot Theme / CSV / CareerState | **Complete — source update `95167e2`; user-confirmed verification** | **Verified by user; no errors reported (2026-12-18)** | CSV-backed coach candidate loading, hire/release, affordability/duplicate checks, academy coach persistence and field-specific training are implemented. Season chronology and 2006/07 UCL groups/standings/bracket are added. Schedule and Squad UI refinements and shared UITheme foundations are present. Regression script `Phase5MRegressionTest.gd` covers these areas. |
| **Phase 5N: Dedicated MatchConclusion & Competition Result Accounting** | GDScript / C++23 / CareerState | **Complete — source update `95167e2`; user-confirmed verification** | **Verified by user; no errors reported (2026-12-18)** | Authoritative MatchEngine events, dedicated MatchConclusion/POTM/events/stats, friendly history-only behavior, domestic standings and UCL group/knockout result progression are implemented. Regression script `Phase5NRegressionTest.gd` covers event attribution, accounting, persistence and conclusion UI. |
| **Phase 6A: Club Management, Finances & Board** | Both | **Current — active next milestone** | **Implementation not yet audited in detail; verification active** | Separated financial ledgers, Board confidence/objectives and facility upgrades. Begin Phase 6 implementation here. | 
| **Phase 6B: Senior Squad Training Mechanism & `Training` Tab** | Both | **Spec Ready** | **Scheduled (Phase 6)** | Dedicated `Training` tab with 4 positional group focus programs (Attackers, Midfielders, Defenders, Goalkeepers) and potential/age-aware OVR growth. | 
| **Phase 6C: Global UI & Typography Design System** | GDScript | **Spec Ready** | **Scheduled (Phase 6)** | Custom typography hierarchy and redesigned high-clarity player cards using the shared Phase 5M natural color palette; avoid a competing color system. |\n| **Phase 6D: Match-Control Integration Polish & Three-Playstyle Attribute Display** | C++23 / GDScript | **Newly scoped** | **Scheduled (Phase 6)** | Complete any remaining input/UI integration and regression polish for the Phase 5H goalkeeper intelligence without duplicating Phase 5F gameplay; display `Playstyle 1`, `Playstyle 2`, and `Playstyle 3` in player attribute/profile views. UI display is separate from Phase 7E's gated gameplay integration. | 
| **Phase 7A–7D: Transfers, Search & Reputation** | Both | Placeholder Views | Scheduled | Valuation, fee/wage negotiations, transfer windows, six-field player search, AI transfers, loyalty, and reputation. | 
| **Phase 7E: Exclusive** $> 96$ **Base OVR Playstyles** | Both | **Spec Ready** | **Scheduled (Phase 7)** | 22 Playstyles (`PlaystylesDescription.txt`) gated strictly to `BaseOVR > 96` non-academy players. | 
| **Phase 7F: Mandatory Age-37 Retirement Pipeline** | Both | **Partially Implemented (Data/Save)** | **Scheduled (Phase 7)** | `RetirementAge = 37` normalization committed in CSV loader & saves; contract length clamping, `Age == 36` badge, July 1 rollover removal + Best-XI rebalance, and Board retirement report remain scheduled. | 

## 2. Phase 4 Implementation Summary & Phase 3 Patch Baseline

### A. Phase 4A C++23 Backend Additions (`src/mainplayer.h`, `src/CareerState.h` / `src/CareerState.cpp`)

1. **Squad Roster, Strict GK-Only Slot `0` Lock & Positional Fit Engine**:

   * Added `swap_squad_players(club_id, slot_a, slot_b)` and `set_starting_xi(club_id, xi_ids)` supporting `Starting XI (0–10)`, `Bench (11–17)`, and `Reserves (18+)` swaps while enforcing **strict Goalkeeper-only rules**:

     * Starting XI Slot `0` (`GK`) **must** hold a `Position::GK` player; any swap or drag attempt moving an outfield player into Slot `0` is rejected (`return false`).

     * Outfield Starting XI Slots (`1–10`) **cannot** hold a `GK`; `GK <-> GK` swaps between Slot `0` and Bench/Reserves are permitted.

     * Duplicate `player_id` assignments across XI, Bench, and Reserves are rejected.

   * Added positional compatibility evaluator (`NATURAL` = $1.00\times$, `COMPATIBLE` = $0.95\times$, `OUT_OF_POSITION` = $0.85\times$ effective OVR) synced to the club's active `formations.csv` slot tags.

   * Added `set_club_roles(club_id, roles_dict)` (Captain, Vice-Captain, Penalties, Free Kicks, Corners) and `set_player_jersey_number(club_id, player_id, number)` enforcing unique `1–99` kit numbers.

2. **Goalkeeper 6-Stat Profile Mapping (`src/mainplayer.h` & `src/CareerState.cpp`)**:

   * Mapped `PlayerAttributes` getters for Goalkeepers (`GetDiving() -> Pace`, `GetReflex() -> Shooting`, `GetPositioning() -> Passing`, `GetReaction() -> Dribbling`, `GetKicking() -> Defending`, `GetGKPhysical() -> Physical`) so existing 6-attribute CSV columns remain compatible without schema breakage.

   * Updated `CareerState::_player_to_dict()` to export `"is_gk": true` along with `"diving"`, `"reflex"`, `"positioning"`, `"reaction"`, `"kicking"`, and `"physical"` when `Position == Position::GK`.

3. **Permanent Club Tactics & `MatchEngine` Handoff**:

   * Added `get_club_tactics(club_id)` and `set_club_tactics(club_id, tactics_dict)` persisting `formation_id`, `mentality`, `pressing`, `defensive_line`, `passing_style`, `width`, and `tempo` on `Team` and inside atomic JSON saves—isolated from temporary in-match `TACTIC` overrides.

   * Wired `CareerState` lineup, jersey numbers, and permanent tactics directly into `MatchEngine` team initialization.

4. **Youth Academy Infrastructure, Coaching & Dual-Cycle Progression**:

   * Added `get_youth_academy_info(club_id)` and `upgrade_youth_facility(club_id, upgrade_type)` for Academy Facility Level (`1–5`) and Scouting Network Level (`1–5`), enforcing `club_balance` checks and updating weekly upkeep.

   * Added `assign_youth_coach(club_id, specialty, coach_id)` across four specialties (`Technical`, `Physical`, `Tactical`, `Goalkeeping`) that scale weekly attribute XP gains.

   * Separated **weekly training XP ticks** (executed every 7 days in `advance_day()`) from **annual season rollover** (age `+1`, debut age eligibility update, and potential range narrowing).

   * Verified `promote_youth_player(player_id)` atomically removes the prospect from `YouthAcademy`, appends to senior `Team`, assigns a senior wage/contract, and posts a `"BOARD"` (`"club"`) Inbox confirmation.


### B. Phase 4B GDScript Views & Shell Integration (`demo/`)

1. **`demo/SquadView.gd` / `demo/SquadView.tscn`**:

   * Procedural 2D pitch rendering Starting XI nodes at normalized `formations.csv` coordinates alongside a 7-slot Bench and Reserves table.

   * **Drag-and-Drop (`set_drag_forwarding`) & Two-Click/Tap Swap with Strict GK-Only Slot `0` Lock**: `_can_swap_slots(slot_a, pos_a, slot_b, pos_b)` prevents dragging or clicking any non-`GK` outfielder into Starting XI Slot `0` (`GK`) or dragging a `GK` into outfield pitch slots (`1–10`), displaying a Coral warning banner (`"Only Goalkeepers (GK) can play in the GK slot!"`) on invalid attempts while highlighting valid swap targets with color-coded positional fit indicators (Pitch-Green natural, Amber compatible, Coral out-of-position).

   * Inline Captain/Set-Piece and Jersey Number (`1–99`) controls, plus `PlayerProfileModal` (`"SQUAD"` mode) inspection.

2. **`demo/PlayerProfileModal.gd` / `demo/PlayerProfileModal.tscn` (GK 6-Stat Display)**:

   * Checks `is_gk` / `position == "GK"` and dynamically switches the 6 attribute bars and labels from outfield (`Pace`, `Shooting`, `Passing`, `Dribbling`, `Defending`, `Physical`) to Goalkeeper (`Diving`, `Reflex`, `Positioning`, `Reaction`, `Kicking`, `Physical`).

3. **`demo/TacticsView.gd` / `demo/TacticsView.tscn`**:

   * Formation selector (`4-3-3`, `4-2-3-1`, `4-4-2`, `3-5-2`, `5-3-2`, etc.) with live 2D shape preview and 6 tactical sliders/selectors (`Mentality`, `Pressing`, `Defensive Line`, `Passing Style`, `Width`, `Tempo`) displaying live stamina-drain and tactical risk tooltips.

4. **`demo/YouthView.gd` / `demo/YouthView.tscn`**:

   * Academy Infrastructure panel (Facility/Scouting tiers, weekly upkeep, balance-gated upgrade buttons), existing four-specialty coach assignment panel, Prospect Roster table (`OVR`, `Potential Range`, `Dev Progress %`, `Condition`, `Age`), `PlayerProfileModal` (`"YOUTH"` mode) trigger, and one-click promotion action.
   * **Existing foundation, recruitment UI not yet implemented:** source search identifies `CareerState.hire_youth_coach(...)` / `fire_youth_coach(...)` bindings and the existing four-specialty assignment panel. However, the repository documentation still records CSV-backed candidate loading and the club-facing recruitment/wage UI as not implemented. Move that remaining deliverable to Phase 5M. The user will create `demo/data/youth_coaches.csv` later; expected header: `Name,Age,Skill,Field,Wage`. `Field` represents the coaching specialty/area and `Wage` is the recurring weekly club cost. Phase 5M must load candidate data from CSV, display it in a Youth Coach Recruitment UI, support hiring/release, affordability and duplicate-hire checks, specialty assignment, skill-based development contribution, weekly wage deductions exactly once per weekly tick, and Save/Load persistence. Do not hard-code candidate records; handle the CSV being absent until the user supplies it.

5. **`demo/CareerShell.gd` Integration**:

   * Replaced placeholder cards for `"squad"`, `"tactics"`, and `"youth"` with live view instances refreshing on `_ready()` and `visibility_changed`.

### C. Retained Phase 3B/3C UI Conventions (Enforced Across All Views)

* **`Label` Theme Overrides**: Always use `"normal"` `StyleBoxFlat` overrides (never `"panel"`) for pills, badges, and status tags.

* **Modal Centering**: Always configure `anchor_left/top/right/bottom = 0.5` with symmetric negative/positive offsets and `GROW_DIRECTION_BOTH`.

* **Route Normalization**: `"board"` resolves to `"club"` in both `InboxView` and `CareerShell.navigate_to()`.

## 3. Upcoming Engineering Blueprints & Technical Dependencies (Phases 5–7)

> **Status Note**: Phase 5A–5C source integrations remain subject to Godot runtime QA; authoritative UCL fixture generation and progression are deferred. Phase 5C-2 is implemented in source, but runtime QA remains pending. Phase 5D source fixes include canonical club dictionary mapping, stable ClubID/metadata propagation, league isolation, odd-team bye handling, pre-season pairing correction, CareerState parser cleanup and duplicate-test cleanup. Current CSV inventory is 156 clubs across 28 league labels (13 columns including Stadium), 1,716 player rows, and 15 custom 11A7 roster entries. The 15 July 2006 historical-data audit remains open. Phase 5E source implementation is complete and user-verified. Phase 5F is now recorded as implemented and user-verified based on the user's confirmation: stamina persistence/recovery, injury lifecycle, dribbling balance, slide tackles/loose balls and GK Rush two-axis movement are complete. The earlier source-audit note identifying GK Rush as a blocker is superseded. No independent assistant-run clean build or automated regression suite is claimed for 5F. Phase 5G implementation milestone is complete; deterministic regression-harness repair, build and Godot runtime checks remain deferred.

### Phase 5A–5B — Season Calendar Cycle & UEFA Champions League Specification
1. **July–May Season Calendar (`src/CareerState.cpp` & `demo/ScheduleView.gd`)**:
   * **July Pre-Season Window**: Schedule exactly two pre-season friendlies for the managed club in July (`is_friendly = true`, excluded from league standings points). Both must finish before the first competitive fixture; generate no additional friendlies and none after domestic league kickoff.
   * **Late-August domestic season start – May finish**: Begin domestic league matchdays in late August (target the final third of August), then follow each league's real-world format for the selected historical season through May, followed by the May 31 end-of-season review/champion crowning and June summer break before the July 1 rollover.
   * **Delayed UCL start**: The domestic league must play first. Do not schedule the first Champions League fixture until the club has completed approximately 3–4 domestic league matches. After that point, place UCL fixtures in appropriate midweek slots while retaining domestic matchday order and avoiding fixture-date collisions.
2. **UEFA Champions League 2006/07 Lifecycle (`CompetitionRegistry` & `ScheduleView` / `CompetitionsView`)**:
   * Use the historical 32-team format: eight groups of four, six home/away group matches per club; top two advance to two-legged Round of 16, quarter-finals and semi-finals, followed by a single-match final. Apply historical group tie-breakers and the 2006/07 away-goals rule. Do not substitute the modern Swiss league-phase format.
   * Register eligible participants (including 11A7 as specified in Phase 5H), generate unique fixtures and advance aggregate results through the correct rounds. Integrate group tables, knockout brackets, finalists, champion and prize/results records into ScheduleView and CompetitionsView. Keep UCL fixtures in midweek slots after approximately 3–4 domestic league matches; test chronology, progression, persistence and duplicate prevention.

### Phase 5C-2 — Main Menu, Application Startup & Career Entry Flow `[IMPLEMENTED IN SOURCE; RUNTIME QA PENDING]`

- Make a dedicated application root / scene coordinator the `project.godot` main scene. F5 should open **New Career**, **Continue Career**, **Load Career**, **Settings**, and **Exit**.
- Continue is available only when a valid save exists; Load lists save slots and metadata and handles invalid/incompatible saves safely.
- New Career opens the setup wizard. Phase 5D supplies the historical 15 July 2006 club/league registry and completes `League -> Club -> Manager Name`.
- After successful career creation or save loading, automatically open the `CareerShell` Dashboard. `KEY_C` must not be required to access the primary career interface.
- The app root/coordinator owns Main Menu, CareerShell, and MatchScene transitions. It provides an explicit MatchScene reference or persistent scene lifecycle; do not rely on standalone-scene assumptions, fragile parent traversal, or a global group lookup alone.
- Preserve Dashboard / Schedule -> Pre-Match -> Match -> Post-Match -> refreshed CareerShell. Handle missing saves, failed transitions, and unsaved progress safely.
- Acceptance tests: F5 with no saves; New / Continue / Load; automatic Dashboard entry; match launch from Dashboard and Schedule; PostMatchModal return; desktop and narrow viewport transitions. Update `project.godot` only after the new coordinator and routes are implemented. Source inspection alone is not runtime QA.

### Phase 5D — Historical 15 July 2006 Club Registry, Structured Player Data, New Career Bootstrap & League Fixtures

**5D-1 — Club Registry & Player Metadata**
- Current source-level audit of demo/data/clubs.csv: **156 data rows**, **13 columns** including Stadium, **28 distinct league labels**, 156 unique ClubIDs, no duplicate club names and **12 single-club leagues**.
- Current source-level audit of demo/data/players_2006_with_price.csv: **1,716 player rows**; every non-empty player Club value matches a registry club, and all **156 clubs have at least one imported player row**. No club currently relies on a missing-roster fallback according to this CSV membership check.
- The 13-column club schema includes ClubID, Club, League, ShortCode, Country, Reputation, TotalBalance, TransferBudget, WageBudget, DefaultFormation, PrimaryColor, SecondaryColor and Stadium. Player data retains Stamina and Playstyle metadata; do not duplicate the Stamina column.
- Historical correctness of all clubs, league labels, memberships, finances, formations and kit colours as of **15 July 2006** is not yet independently verified. NHHA72528 reward mapping also remains subject to QA. The Tuesday League / 11A7 domestic and Champions League migration, including redeem-code conflict checks, is scoped under Phase 5H.

**5D-2 — Structured Bootstrap & League-Scoped Fixture Generation [IMPLEMENTED IN SOURCE; ACCEPTANCE QA PENDING]**
- **New Career league registry follow-up:** hardened `find_col()` to normalize spaces/underscores/hyphens in CSV headers and made `load_clubs_from_csv()` fail when it loads zero valid club rows. `NewCareerView.gd` now prints the playable league count/names at startup. This is a source-level fix/diagnostic; rebuild the MinGW GDExtension and confirm the real leagues appear before marking runtime QA complete.
- **Canonical ClubRecord integration:** CareerState consumes the canonical club dictionary fields (club, reputation, total_balance, transfer_budget, wage_budget, default_formation, primary_color, secondary_color) and uses normalized club-name matching.
- **Stable identity and metadata:** CSV ClubIDs are preserved through CareerState and New Career UI; club metadata is propagated into Team and career save data. NewCareerView accepts canonical club / club_name fields and does not fabricate sequential IDs.
- **Finance accessor correction:** CareerState uses Team::GetBudget() rather than directly accessing the private TransferBudget member.
- **League isolation and scheduling:** fixture and standings participants are selected from the managed club's league only. Single-club leagues do not borrow other leagues' clubs. Odd-sized round-robin scheduling uses a bye sentinel, and pre-season pairings avoid scheduling a club twice in the same round.

- **CareerState parser cleanup:** removed the orphaned duplicate career-start block and duplicate get_header_summary() / get_club_info() definitions that had caused global-scope parser errors and redefinitions.
- **Regression coverage:** CareerRegressionTest.gd includes Phase 5D checks for the 156-club / 28-league registry, 11A7 ClubID 1098, 21-team La Liga, no double-booking in the tested odd-sized league, and single-club Allsvenskan isolation. The older duplicate declarations of _test_career_initialization() and _test_subsystem_queries_and_bridges() were removed in commit c5cd7b6c44eda90581ad91b8c44363c6dd62fab6. The test suite has not yet been rerun after that parser fix.
- **Relevant source-fix commits:** 0c25cc8, 97bd023, 40fb353, 760aeaf, f363c28, 5504b33, 2204a80 and c5cd7b6. These commits establish source changes only; they do not establish a successful local build or runtime test.

**Remaining 5D acceptance steps**
1. Run the Windows MinGW/UCRT64 SCons build: scons platform=windows target=template_debug api_version=4.7.
2. Open the Godot 4.7 project, confirm scripts parse, run CareerRegressionTest.gd with F10, and fix any runtime or assertion failures.
3. Manually verify New Career League -> Club selection, displayed club metadata, player-to-club assignment, league-only standings/fixtures, odd-team byes, pre-season pairings and Save/Load persistence.
4. Complete the historical 15 July 2006 data audit. Dataset coverage is complete at the club level, but historical correctness is not yet certified.

### Phase 5E User-Side Identity & HOME/AWAY UI Integration Follow-Up [IMPLEMENTED & USER-VERIFIED]

* `CareerState::prepare_match_context()` exposes explicit `user_*` and `opponent_*` fields (club ID/name, OVR, formation, XI and bench) alongside fixture-order `home_*` / `away_*` fields.
* `CareerState::prepare_next_match_payload()` sets MatchEngine's managed-club side, fixture club IDs/names and kit colors. If primary kits clash, the away kit uses the away club's secondary color. PreMatch's selected alternate away kit is applied to MatchEngine and the pitch.
* MatchEngine's live-position chance trigger, opponent auto-shoot check, manual-dribble ownership, pass reception chance trigger, interception/tackle/clearance chance cancellation, scoring gate, chance expiry, defensive chance time scale and match-stat identity fields now follow `user_is_home`, not a fixed home-team assumption.
* PreMatchView keeps the fixture banner in strict fixture order: left = `home_club` with `HOME`, right = `away_club` with `AWAY`; the stadium is displayed explicitly. Its left panel is always the managed user's squad and tactics; its right panel is opponent scouting with expected XI, formation and OVR. A primary-kit clash forces the alternate away kit and disables toggling back to the clashing color.
* TacticalScreen uses `get_user_squad_snapshot()`, `get_user_bench_snapshot()`, `can_make_user_substitution()`, `is_user_home()` and `apply_substitution(is_user_home(), ...)`. Its pitch preview and tactical controls also follow the user's side when the managed club is away.
* MatchHUD and MatchPitch read club display names from MatchEngine rather than placeholder team labels.
* The standalone non-career Next Match route explicitly resets MatchEngine's user side and club names before kickoff, preventing a prior away-user career match from leaking into the default HOME/AWAY fixture.

**QA status:** the user has now confirmed the reported HOME/AWAY ownership and match-control problems are fixed and the behavior is working. Treat the 5E identity follow-up as user-verified. This is based on the user's own successful test; it does not imply an independent build or automated regression run by the assistant.

### Phase 5E — MatchEngine Simulation Realism, Attribute-Coupled Defense, Stamina, Movement & Match Identity [IMPLEMENTED & USER-VERIFIED]

**Implementation snapshot (reviewed through c31f7007, b6078a95 and 041b2865):**

* Stamina drain is scaled using each simulation player's imported `starting_stamina`; end-match home/away/combined stamina arrays are exported and passed to the stamina report.
* Attacking chance trigger probability and wide-chance xG use player attributes and team OVR.
* Defensive contests couple individual attributes, fatigue, role/position and tactical context across tackles, duels, interceptions, shot blocks and dedicated clearances. Role-aware bonuses distinguish CB, fullback, CDM, CM, goalkeeper and attacking roles; defensive positioning/awareness proxies influence shape and decisions.
* Defensive AI includes improved positioning, pressing selection, runner tracking, recovery runs, tackle cooldowns, probabilistic tackle/interception/block/loose-ball contests and tuned defensive-line behavior.
* Steering includes acceleration/deceleration/turn response; goalkeeper near-ball handling is restricted to the goal corridor.
* PreMatchView splits the CareerState roster into the configured Starting XI and actual bench, displays fitness/OVR, and supports player swaps. CareerState prepares both lineups and bench payloads for MatchEngine.
* TacticalScreen synchronizes live squad and bench snapshots from MatchEngine. MatchEngine exposes authoritative substitution APIs and enforces five substitutions across three stoppage windows, with halftime substitutions allowed. Subbed-on/off identity, final XI and stamina/condition are synchronized into career result handling.
* MatchPitch displays role + surname labels and club-specific goal banners from MatchScene context. Halftime flow, HUD refresh hooks and post-match stamina write-back are present.
* The redundant bench state removed in 041b286 does not remove the operative live-substitution APIs or their underlying bench storage.

**Implementation and verification status:** the agreed Phase 5E feature scope is complete, and the user has confirmed that the previously reported match bugs are resolved and the current match behavior is working. Record 5E as user-verified. This status reflects the user's successful testing; no separate assistant-run clean SCons build or automated comparative simulation suite is claimed.

**Preserved behavior / integration notes:** the primary visible Skip button remains (only a duplicate hidden control was removed); skip signal/backend token logic is preserved. `KEY_R` remains the post-match Next Match shortcut, not an Advanced Dribbling binding. Preserve chance-gated scoring, tactics, direct-control APIs and career/match handoff.

**Header/source integrity:** current `src/CareerState.h` correctly declares `CareerState : public Node`, while `src/match_engine.h` owns the MatchEngine declaration. The previously reported header regression is resolved in source.

1. **Dependencies & Partial Support**:

   * Depends on Phase 5D loading the CSV `Stamina` attribute and club kit colours onto `Team` / `Player`.

   * Partially supported by Phase 2A's chance-gated state machine (`CHANCE_NONE` / `HOME_ATTACK` / `AWAY_ATTACK`), stamina/tactics coupling, and direct control bindings in `MatchEngine.cpp`.

2. **Implemented Deliverables**:

   * **CSV `Stamina`-Coupled Match Drain (`MatchEngine.cpp`)**: Scales per-tick sprint/pressing stamina depletion inversely with each player's imported CSV `Stamina` value ($1\text{--}99$) and exports exact ending `current_stamina` at full-time.

   * **Attribute & OVR-Driven Attack/Defense Chances (`MatchEngine.cpp`)**: Evaluates `Shooting`, `Pace`, `Dribbling`, `Passing`, `Defending`, `Physical`, and positional sub-weights alongside `OVR` so individual attributes shape shot selection, dribbling, interceptions, and tackles without making `OVR` deterministic.

   * **Scaled Opponent Defensive AI & Balanced Chance Probability**: Scales defensive compactness, pressing triggers, and lane coverage with opponent `OVR` and tactics while keeping weaker teams competitive.

   * **Real-Time Believable Movement**: Replaces instant point-to-point movement with continuous 2D acceleration, deceleration, turn-rate inertia, and `Pace`/stamina-scaled top speed across mouse and touchscreen inputs.

   * **Match Input Mapping Audit**: Current `MatchScene.gd` maps `KEY_R` to `_request_next_match()` after full time; it is not an Advanced Dribbling binding. Preserve the Next Match shortcut and verify it is unavailable/harmless during live play. Do not remove internal dribble boost timers as part of an input cleanup.

### Phase 5F — Stamina Persistence, $\approx 30\%$/Day Recovery, Injury System & Match-Control Refinements `[IMPLEMENTED & USER-VERIFIED]`

1. **Dependencies & Partial Support**:

   * Depends on Phase 5E exporting post-match `current_stamina` and match injury events, and integrates with `CareerState::advance_day()`, `SquadView`, `PreMatchView`, `InboxView` (which already has an `"INJURY"` filter chip), and `save_career()` / `load_career()`.

2. **Planned Deliverables**:

   * **Stamina Persistence & Configurable Calendar Recovery**: Preserves post-match stamina without automatic full resets and recovers `stamina_recovery_rate_per_day` (default `0.30` / $30\%$ of max stamina per in-game calendar day, tunable in `0.25–0.30` range, capped at $100\%$).

   * **World Soccer Champs-Inspired Injury System**: Match-sustained injuries with four severity tiers: Minor Injury (3–5 days), Moderate Injury (7–14 days), Major Injury (30–60 days), and Severe Injury (120–180 days / 4–6 months). A Severe Injury applies a one-time 5–10% current market-value reduction. Daily calendar countdown in `advance_day()`, squad selection lock while injured, `"INJURY"` Inbox alerts and JSON save persistence.

   * **User-Controlled Dribbling Pace & Defensive Recovery Balance (`MatchEngine`)**:
     * Balance the user's attacker and opposing defenders using their individual `Pace` attributes and current stamina/fatigue during attacking chances; avoid a universal dribble-speed boost that ignores player stats.
     * When the user commands a long-distance dribble, a faster or fresher defender must be able to accelerate, catch the attacker and win the ball. A defender with lower effective pace should not automatically outrun a faster attacker.
     * Preserve responsive close control while tuning acceleration, top speed, turning, ball-carrying slowdown and defensive recovery. Add tests for multiple attacker/defender `Pace` matchups, stamina levels, and short- versus long-distance dribbles.

   * **Sliding Challenge & Loose-Ball Behavior (`MatchEngine`)**: The controlled defender performs a short slide toward the ball. Contact sends the ball loose rather than guaranteeing possession; the ball may reach an opposing attacker, who can recover it. Verify timing, distance, attributes and deflection outcomes.

   * **GK Rush Behavior (`MatchEngine`)**: The managed goalkeeper leaves the goal area and moves toward the ball to attempt a catch or clearance. Poor timing can leave the goal unguarded and allow an opponent to score. Verify HOME/AWAY keeper selection, catches, clearances and contested-ball outcomes.


### Phase 5G — Match Laws, Offside, Restarts & Disciplinary System [IMPLEMENTATION COMPLETE; ACCEPTANCE QA DEFERRED]
1. Detect offside at the instant the ball is played, using the second-last opponent, halfway line and ball position. Track all potentially offside attackers and penalize only when a player in an offside position becomes actively involved (interferes with play/opponent or gains an advantage). Preserve the kick-time snapshot; cover own-half, level-position and restart/deflection exceptions. **When offside is confirmed, immediately end the currently active attacking/defensive chance, cancel pending pass/shot/chance resolution so play cannot continue to a shot or goal, and award an indirect free kick to the opposing team at the applicable offside restart location.**
2. Award a goal kick when the attacking side last touches the ball before it crosses the goal line outside the goal; award a corner when the defending side last touches it. Award throw-ins on touchline exits. A throw-in is a separate restart, not an attack/defend chance. Track last touch, taker, restart team and clock pause/resume; apply offside exceptions for goal kicks, corners and throw-ins.
3. Implement and audit tactical foul detection across standing/slide/contact tackle paths, correct direct/indirect free-kick transitions, yellow accumulation, second-yellow dismissal and direct-red dismissal. Dismissed players cannot participate in subsequent play.
4. Opponent tackles/slide tackles can very rarely injure the user's attacker. Keep injury risk low and fatigue/contact dependent; injury outcome must be independent from disciplinary outcome and connect through the Phase 5F career lifecycle.
5. **Acceptance**: offside/onside/level/own-half/active-involvement/exception cases; both-team confirmation that the active chance ends immediately, pending actions are cancelled, no shot/goal follows, and opponent receives correct indirect free kick; both-team goal kicks/corners/throw-ins; throw-ins never create chances by themselves; foul coverage across tackle types; card accumulation/dismissals and sent-off exclusion; rare injury handoff/persistence and injury/card independence; dedicated regression runner, MinGW build and Godot runtime QA.
### Phase 5H — Relative Team-OVR Chance Frequency & Goalkeeper Intelligence
**Status: IMPLEMENTATION COMPLETE — ACCEPTANCE QA DEFERRED (source update 2026-11-29; build/runtime verification intentionally skipped by request).** The core OVR, goalkeeper, minimum-league-size, cross-screen styling, 11A7 UCL registration and Player-AI offside-reduction behavior are implemented in source. The obsolete bottom-anchored yellow MatchHUD toast node and timer have been removed; `show_toast()` remains a no-op compatibility wrapper. Deterministic acceptance checks, migration tests and visual confirmation remain deferred; no build or runtime pass is claimed.

1. **Implemented — Relative Starting XI OVR chance pacing**: MatchEngine computes the current active Starting XI average OVR (accounting for sent-off players), compares attacking and defending XI values, and applies a bounded symmetric relative-OVR multiplier. Chance probability also blends mentality, defensive line, tempo, fatigue, actor/defender matchup and match state. This changes chance frequency, not direct goal conversion.
2. **Implemented — Goalkeeper attribute data and shot stopping**: MatchEngine parses the goalkeeper's actual diving, reflex, positioning and reaction dictionary fields (with legacy attribute fallbacks). These attributes and fatigue contribute to save reach, shot-stopping rating, reaction and exposure calculations.
3. **Implemented — Dynamic goalkeeper positioning**: The GK target uses ball location, lateral ball offset, possession, defensive-line setting, through-ball/loose-ball danger, Positioning and Reaction. It advances carefully in the opponent half and retreats toward the goal in danger areas, with lateral angle tracking and bounded depth.
4. **Implemented — New Career minimum league size**: NewCareerView normalizes league labels, deduplicates valid club identities and only exposes a league when it has at least 8 registered clubs and at least one selectable club. The filter affects selector visibility; source retains the full registry. Deterministic 7/8/9-club acceptance remains pending.
5. **Implemented in source — Cross-screen visual styling**: Main Menu, CareerShell, Pre-Match Center, Dashboard, Squad, Youth, Schedule, Tactics, MatchHUD and MatchPitch contain the shared dark-navy/emerald surfaces, borders, spacing and button-state styling. This records source styling only; review at desktop and narrow/mobile sizes is still required to establish visual consistency and readability.
6. **Implemented in source — Tuesday League canonical identity and 11A7 UCL registration**: CareerState canonicalizes both Tuesday League and Premier League to the single Premier League key, normalizes legacy fixture competition labels, and rebuilds missing standings/fixtures as needed. _build_ucl_participants() explicitly adds ClubID 1098 (11A7) before ranking other eligible clubs; UCL fixture generation then uses that participant list. CompetitionView reads authoritative CareerState participants and deduplicates IDs. Note: the current `demo/data/clubs.csv` row for ClubID 1098 / 11A7 now says `Premier League`. Runtime normalization remains the fallback for legacy Tuesday League labels and old saves; fresh-career/legacy-save migration regression should still be completed. Confirm the separate Phase 5J NHHA72528 visibility gate does not block league membership, fixture generation or UCL participation.
7. **Implemented in source — Player-AI Offside Reduction**: AI attacking movement/run timing and pass/through-ball target selection include offside-avoidance behavior to reduce avoidable offside decisions. Preserve the implementation and validate both HOME/AWAY symmetry, halfway-line/ball/second-last-opponent awareness, legitimate attacking movement and Law 11 exemptions during acceptance testing.
8. **Implemented — Match Pitch Text Cleanup**: Removed the obsolete bottom-anchored yellow `_toast_label` and toast timer from `demo/MatchHUD.gd`. The `show_toast()` method remains as a no-op compatibility wrapper for existing event callers. This removes the stale source-level HUD element; the exact reported in-game artifact has not been visually confirmed because runtime verification was skipped.
9. **Acceptance / verification deferred by request**: Equal/small/large OVR chance-share comparisons with HOME/AWAY swapped; keeper attribute comparisons using identical shots and ball-position scenarios; movement checks in both halves, wide channels and turnovers; deterministic 7/8/9-club selector cases; AI offside-rate/onside-run regression; exact bottom-overlay visual confirmation; fresh-career and legacy-save migration checks for unique Premier League membership and exactly one 11A7 UCL registration/fixture path; desktop and narrow/mobile cross-screen visual review. No MinGW build or Godot 4.7 runtime verification is to be performed for this phase.

### Phase 5I — Stoppage Time & Knockout Extra Time

**Status: IMPLEMENTATION COMPLETE IN SOURCE; ACCEPTANCE QA DEFERRED (2026-12-06).** Regulation and both extra-time periods calculate independent 2–5 minute stoppage periods from period-local goals, substitutions, injuries, cards and fouls. Whistles do not treat a loose ball as dead; a restart state is a genuine dead-ball state, and the clock advances during restart delays so the whistle can occur before a delayed restart is taken. A three-minute post-minimum safety cap remains. ET interval recovery applies +5 stamina points once to each player and caps at 100%. Eligible knockout ties after 90 minutes proceed through two 15-minute ET periods, then a shootout if still level. Shootout sudden death continues in paired rounds until the score differs; no random post-hoc winner is added. CareerState result commit and fixture Save/Load fields store the ET flag, penalty flag and both penalty scores separately from the match score.

**Other source requirements already implemented:** MatchEngine clears the controlled-player index at match start and when managed side changes; MatchPitch suppresses the control ring during kickoff wait and only highlights the current controlled player during active control. No manual kit switch UI/handler remains. A shared CareerState kit resolver chooses fixture HOME and AWAY colors, falls back to AWAY HOME on a clash, and picks a deterministic contrast color if that also clashes. The exact same result feeds PreMatchView and MatchScene/MatchPitch. SquadView player double-click opens the profile and suppresses the second click's pressed callback, while single-click selection/swap remains. PlayerProfileModal shows Diving, Reflex, Positioning, Reaction, Kicking and Physical for a GK and reads non-empty Playstyles from the profile data loaded from CSV.

**Acceptance pending:** regression-check 2–5 minute bounds, goal/substitution/injury/card/foul event influence, live carried/loose/pass/shot continuation, restart-at-whistle, safety cap, league draws, ET transitions at 90/105/120, one-time recovery and cap, sudden-death completion, Save/Load flags/scores, both HOME/AWAY managed-side kit cases with original and double clashes, preview-to-match color consistency, kickoff ring reset, double-click from XI/bench/reserves, single-click swap preservation, GK stat mapping and populated/empty Playstyles. MinGW UCRT64 builds, automated tests and Godot runtime verification are skipped by user direction.

1. Add approximately 2–5 minutes at the end of each half, informed by goals, substitutions, injuries and delays. After minimum added time, do not whistle while the ball remains active; finish the current passage when it reaches a genuine dead-ball/out-of-play state, with a hard safety cap.
2. Only eligible knockout semi-finals/finals (or explicitly flagged knockout fixtures) tied after 90 minutes play two 15-minute extra-time halves. League matches do not enter extra time. Recover approximately 5% maximum stamina once at the interval, capped at 100%.
3. If still tied after 120 minutes, run a penalty shootout where competition rules require a winner; persist shootout outcome separately from match score.
4. **Acceptance**: 2–5 minute bounds; live-ball continuation at 45/90; league draws end after stoppage; knockout progression through 105/120; one-time 5% recovery; shootout persistence.


#### Additional Phase 5I Requirements — Kickoff Selection & Automatic Kit Resolution

1. **Fix incorrect blue selection circle on the starting ST**: At match initialization/kickoff, the blue selection ring must appear only around the actual currently selected/user-controlled player. Fix stale/default selected-player indices and cached highlight state that cause an ST to appear selected when it is not. Clear/rebuild the selection indicator when a new match starts or the controlled side/player changes. Preserve normal selection feedback after kickoff.
2. **Remove manual HOME/AWAY kit switch mechanism**: Remove the user-facing manual kit-switch control/logic. Resolve kits automatically according to the managed side:
   - **User plays HOME**: managed team uses its HOME kit; opponent uses its AWAY kit. If the opponent AWAY kit clashes with the user's HOME kit, automatically use the opponent's HOME kit.
   - **User plays AWAY**: managed team uses its AWAY kit; opponent uses its HOME kit. If the user's AWAY kit clashes with the opponent's HOME kit, automatically use the user's HOME kit.
   - Use actual kit color data for clash detection. Apply the same resolved kit pair to PreMatchView preview and MatchScene/MatchPitch rendering; do not mutate the actual fixture HOME/AWAY identity or accidentally swap both sides. No manual switch mechanism should remain.
3. **Acceptance tests**: Verify kickoff selection indicator for both HOME- and AWAY-controlled fixtures, including no stale marker carried from a previous match; verify normal player switching after kickoff. Verify all four kit scenarios (HOME user/no clash, HOME user/opponent AWAY clash, AWAY user/no clash, AWAY user/user AWAY clash), preview-to-match consistency, deterministic fallback, Save/Load or match re-entry where relevant, and absence of the old manual kit-switch UI/handler.


#### Additional Phase 5I Requirements — Squad Player Detail & Playstyle Display

1. **Squad player detail on double-click**: In `SquadView`, double-clicking a player opens that player's detail/profile view. Preserve the existing single-click selection/swap behavior; a double-click must inspect the player rather than accidentally moving or swapping them.
2. **Goalkeeper attribute detail**: When the inspected player's position is `GK`, display the six goalkeeper attributes: `Diving`, `Reflex`, `Positioning`, `Reaction`, `Kicking`, and `Physical`. Do not show the outfield attribute set in place of these goalkeeper-specific labels.
3. **CSV-backed Playstyles**: Display the player's Playstyle values sourced from the canonical `demo/data/players_2006_with_price.csv` dataset in the player detail view. Read the existing Playstyle columns from the CSV/player profile data; do not hard-code or infer playstyles from OVR. Empty playstyle fields should be omitted or shown cleanly without placeholder errors.
4. **Acceptance**: Double-click players from the Starting XI, bench and reserves to open the correct profile; confirm single-click swap behavior remains intact; inspect a GK and verify all six GK attributes; inspect players with populated and empty Playstyle fields and confirm the displayed values match the CSV record.

### Phase 5J — Youth Academy Data Integrity, Record Visibility & Squad Defaults `[COMPLETE — USER-CONFIRMED 2026-12-11]`
1. **NHHA72528 visibility gate for former Tuesday League records**: Until the user successfully enters/redeems `NHHA72528` in the Codes flow, hide all designated former Tuesday League club and player records from relevant club/player selection, browsing and search surfaces. Use stable ClubID/player identity or explicit origin/unlock metadata rather than `League == "Tuesday League"`, because Phase 5H migrates those records into the canonical Premier League. Redemption unlocks visibility. This gate affects presentation/access only; it must not block domestic membership, fixtures, standings, season progression or Champions League participation.
2. **SquadView deselection**: When a player is selected for position swapping, clicking an unoccupied/blank area of the SquadView pitch or roster surface clears the selection without changing player positions.
3. **Default captain**: Each team's captain defaults to the highest-OVR player in its Starting XI only when no explicit captain choice is saved. Once manually changed, preserve that captain through refreshes, lineup recalculation and Save/Load.
4. **Per-player weekly wage**: Add a `Wage` column to `demo/data/players_2006_with_price.csv` and keep `Players_Database/players_2006_with_price.csv` synchronized. Load, expose and persist the canonical per-player weekly wage through PlayerDatabase/CareerState/player dictionaries. Squad/profile/contract views and weekly payroll must use the same field. Phase 6A's Wage Budget ledger consumes these values; Phase 7B contract negotiations update this canonical `Wage` field rather than creating a duplicate.
5. **Contract-year synchronization**: Treat the `Contract` column in `demo/data/players_2006_with_price.csv` as the canonical per-player contract-years value and keep `Players_Database/players_2006_with_price.csv` synchronized. Load and expose it through PlayerDatabase/CareerState/player dictionaries. Squad/profile/contract displays, contract expiry calculations and weekly/season progression must use this same value. Contract renewals and Phase 7B transfer negotiations must write the agreed duration back to this `Contract` field, rather than only changing UI state or a duplicate property. Preserve the Phase 7F age-37 contract-duration cap and persist updates through Save/Load.
6. **Acceptance**: Code-gated former Tuesday League club/player visibility before/after redemption and across migration/Save-Load; no competition participation lock; blank-space deselection without swaps; highest-OVR Starting XI captain default for both teams and manual override persistence; Wage CSV schema/parity, parsing, player display, weekly payroll and Save/Load; Contract CSV schema/parity, parsing, display, renewal/negotiation write-back, expiry/age-37 cap and Save/Load.

### Phase 5N — Dedicated MatchConclusion & Competition Result Accounting
**Status: Planned.** This work was moved here from the earlier Phase 5B/5C competition and post-match pipeline requirements and the later Phase 5J MatchConclusion scope because the complete user-facing flow and result-accounting rules remain unfinished.

1. **Dedicated After-Match Scene**: Add `demo/MatchConclusion.gd` (and `.tscn`, if appropriate) as the full-time view, replacing or superseding `PostMatchModal` / MatchHUD's generic report. Show Player of the Match (name, position, club and key contribution stats); final scoreline with every scorer and actual goal minute (and assist when available); yellow/red cards with player/team; injuries when present; and a clear **Continue to Main Management View** action returning to CareerShell. Do not automatically launch another fixture. Use authoritative MatchEngine goal/card events, never infer scorers from the final score.
2. **Domestic League Accounting**: Every completed competitive league fixture increments matches played exactly once and updates W/D/L, points (win = +3, draw = +1, loss = +0), goals for, goals against and goal difference (+/-) for both clubs. A loss still counts as a played match and a loss. Update standings, fixture state, result archive and season stats for user-managed and AI-played league fixtures.
3. **UCL Accounting**: Completed UCL matches update the UCL's own results/standings and relevant knockout progression/aggregate state under the active season's format. Never add UCL results to domestic league points/standings. Keep domestic and continental competition records separate and prevent duplicate progression.
4. **Friendly Accounting**: Friendlies do not count toward domestic league played/W-D/L/points/GF/GA/GD or UCL standings/progression. They must still be saved in match history/results archive with date, opponents, scoreline, friendly type and available scorers/events.
5. **Exactly-Once Result Commit**: Commit results once at final whistle; persist them through Save/Load; prevent duplicate updates when the report is reopened, Continue is pressed repeatedly or a career is reloaded after a completed match. Preserve actual fixture HOME/AWAY identity independently of user-control side.
6. **Acceptance**: League home/away wins, draws and losses; exact 3/1/0 points and played/W-D-L/GF/GA/GD changes; user and AI league fixtures; UCL group and knockout results/progression; friendly history-only behavior; multi-scorer/assist reports; yellow/red card display; POTM tie-breaks and GK awards; draws with no goals; stoppage/extra-time goal minutes; final-whistle chance deferral; Continue navigation; Save/Load; duplicate-commit prevention; unique fixture/result IDs.


### Phase 5K — Audio System, Stadium Atmosphere, Contextual Commentary & Goal Celebrations

1. **Dependencies & Partial Support**:

   * Depends on Phase 5C (`PreMatchView` / `PostMatchModal` match-importance metadata) and Phase 5E (`MatchEngine` structured event hooks for goals, saves, fouls, and substitutions).

   * Partially supported by Phase 2B's `MatchHud` commentary strip, which will be synchronized with the new contextual commentary and audio event dispatcher.

2. **Planned Deliverables**:

   * **`demo/AudioManager.gd` & `demo/assets/audio/`**: Autoload audio controller managing `Music`, `Atmosphere`, `SFX`, and `Commentary` buses, volume/mute controls in the main menu and `CareerShell`, and clean crossfading.

   * **Menu Music**: Loops main menu and career management background music across `CareerShell` views, fading out cleanly when launching a match and resuming after `PostMatchModal`.

   * **Match & Stadium Atmosphere (Importance-Scaled)**: Continuous crowd ambience loop throughout matches modulated by final-third danger and fixture `match_importance` (`STANDARD`, `RIVALRY_DERBY`, `TOP_CLASH`, `TITLE_DECIDER`, `CUP_FINAL`).

   * **Contextual Commentary**: Broadcast/audio cues and synchronized `MatchHud` ticker callouts triggered on `GOAL`, `SAVE`, `FOUL`, `CARD`, and `SUBSTITUTION` events.

   * **Distinct Home & Away Goal Announcements**: Home goals trigger stadium PA goal horn/anthem + massive home roar + home scoreboard pulse; away goals trigger distinct away-end cheer + subdued home crowd reaction.

   * **Goal Celebrations (`3.0–5.0s` Touchline Run)**: `MatchEngine` enters a `GOAL_CELEBRATION` state for `3.0–5.0` real-time seconds before kickoff reset, during which the scorer sprints toward the touchline/corner flag as teammates converge alongside crowd eruption SFX and pitch visual reactions.

   * **Full-Time Audio**: Referee final whistle SFX + result-aware post-match crowd reaction (home win celebration, draw applause, or home defeat groan) persisting through `PostMatchModal`.

### Phase 5M — Main UI Color Palette & Natural Visual Identity Refinement

1. Establish shared color tokens for the Main Menu and CareerShell/management views: backgrounds, surfaces, borders, primary/secondary text, muted metadata, primary/secondary actions, focus/selection and semantic success/warning/error states.
2. Refine the palette toward a restrained, natural, human-designed football-management aesthetic. Avoid synthetic neon gradients, glow effects, excessive saturation and decorative color noise; use pitch-green purposefully and preserve club kit colors as team identity.
3. Apply tokens through shared Godot theme resources/style helpers rather than isolated hard-coded colors. Maintain readable contrast and coherent desktop/narrow-mobile behavior.
4. **Youth Coach Recruitment UI and CSV integration**: The user will create `demo/data/youth_coaches.csv` later with exact header `Name,Age,Skill,Field,Wage`. Load/validate the five fields centrally; show available coach candidates in a dedicated `YouthView` hiring panel; show name, age, skill, field and weekly wage; support hiring/releasing, affordability checks, duplicate prevention, assigning hired staff to the four development specialties, and Save/Load persistence. Treat `Field` as coaching specialty/area and `Wage` as recurring weekly pay. Deduct wages exactly once per weekly financial/calendar tick. Skill scales youth-development contribution within progression caps. Field-specific development: the four coaching fields are **Technical**, **Physical**, **Tactical**, and **Goalkeeping**. Each coach's `Skill` is their strength rating and boosts youth-player development in the matching field, rather than applying one generic bonus to every attribute group. Technical coaches improve relevant technical/on-ball attributes; Physical coaches improve physical/athletic attributes; Tactical coaches improve tactical/mental/positional attributes; Goalkeeping coaches improve goalkeeper-specific attributes for youth goalkeepers. Apply the boost only to the matching development area, scale its magnitude by coach Skill, and respect existing age/potential/progression caps. Do not hard-code coach candidates and gracefully handle the CSV being unavailable until user supplies it.
5. **Season fixture chronology correction (owned by 5M; aligned with Phase 5A)**: Generate exactly **two** pre-season friendlies in July for the managed club, and complete both well before any competitive fixture. Domestic league fixtures must begin in **late August** and be the first competitive matches of the season. Do not generate the first UCL fixture until approximately **3–4 domestic league matches** have been completed; schedule subsequent UCL fixtures in midweek slots without disrupting domestic round order. Ensure ScheduleView, League Matchdays, Results and Next Match all use the same authoritative date-sorted fixture source, with no UCL-first ordering, domestic/UCL date collisions, duplicate rounds or friendlies after league kickoff. Test a fresh season from July 1 through the first UCL fixture and calendar advancement across each competition transition.
6. **Real-world domestic league formats**: Match each supported domestic competition's actual format for the selected season: club count, home/away schedule, rounds, byes, split phases where applicable, points and tie-breakers. For 2006/07 use that season's rules, not a blanket double round-robin. Verify standings, results, champion determination and season completion against the generated format.
7. **UEFA Champions League 2006/07 lifecycle**: Implement eight groups of four (32 clubs), six home/away group matches per club, top two advancing to two-legged Round of 16, quarter-finals and semi-finals, then a single-match final. Apply historical group tie-breakers and the 2006/07 away-goals rule for two-legged ties. Include participant registration (including 11A7 per 5H), fixture generation, aggregate progression, standings/bracket updates, finalists/champion, results/prizes, Save/Load and duplicate prevention. The first managed-club UCL fixture must follow approximately 3–4 domestic league matches and subsequent UCL fixtures use midweek dates. Do not use the modern Swiss league-phase format.
6. Phase 5H consumes this palette when aligning Match UI and Pre-Match styling; Phase 6C uses it for typography and player-card refinements without introducing a competing color system.
7. **Schedule and Squad UI refinements**: Remove the `XI ~` label from Schedule fixture rows. Redesign the Schedule `Details` view around the selected opponent club and relevant opponent information; remove Starting XI overall-condition/fitness summaries and related condition-focused widgets. Verify opponent identity and home/away context for both fixture orientations. Add a Formation button to the left side of the SquadView action bar containing `MAKE CAPTAIN`, `CLEAR` and related actions; connect it to the existing formation selector and confirm formation/shape updates. Remove the `Manage your squad here` helper text without removing player-management actions.
8. **Acceptance**: Review Main Menu, New Career, Dashboard, Squad, Tactics, Youth, Transfers, Pre-Match, Match and Schedule screens for consistent surface/text/action/state colors, readable contrast, restrained accents, preserved kit identity and desktop/narrow-mobile visual quality. Also test CSV loading/schema validation, empty/missing CSV behavior, hiring/release, field assignment, affordability, duplicate guards, weekly wage deduction and Save/Load parity; test Schedule Details for home/away opponent correctness and verify the SquadView Formation button and removal of the helper text.

### Phase 6B–6D — Senior Squad Training, Global UI/Typography, Match Controls & Player Attributes

1. **Dependencies & Partial Support**:

   * **Training (`Phase 6B`)**: Builds on Phase 4A's weekly XP progression pattern and Phase 6A's `Training Complex` facility tier, extending `CareerShell` with a `"training"` route (`demo/TrainingView.gd` / `.tscn`) and saving assignments/XP in `<slot>.json`.

   * **UI & Typography (`Phase 6C`)**: Builds on Phase 3B/3C's `StyleBoxFlat` `"normal"` `Label` rules and centered modal standards across all views.

2. **Planned Deliverables**:

   * **Dedicated `Training` Tab (`TrainingView`)**: UI-only positional group session assignment for **Attackers (`ST, CF, LW, RW`)**, **Midfielders (`CDM, CM, CAM, LM, RM`)**, **Defenders (`CB, LB, RB`)**, and **Goalkeepers (`GK`)**, driving gradual, potential- and age-differentiated attribute and OVR growth over in-game calendar days.

   * **UI & Typography Design System**: Bundled clean geometric/condensed font stack + tabular numerals, redesigned high-clarity player cards, and strict avoidance of AI-slop aesthetics (no heavy gradients, glowing drop-shadows, over-rounded cards, or generic dashboard clutter).

### Phase 6D & Phase 7E/7F — Player-Facing Playstyle Display, Gated Gameplay & Retirement

* **Phase 6D (Match-Control Polish & Player-Facing Display)**: Completes any remaining input/UI integration checks for goalkeeper behaviors specified in Phase 5F/5H, without duplicating their gameplay implementation, and exposes the three existing `Playstyle 1..3` metadata fields in player attribute/profile views. This does not grant gameplay effects or alter eligibility.\n\n* **Phase 7E (`PlaystylesDescription.txt`)**: Unlocks the 22 Playstyles exclusively for senior players with `BaseOVR > 96 && !IsAcademyProduct`, wiring `Playstyle 1..3` metadata into `MatchEngine` behaviors and the relevant player UI.

* **Phase 7F (Mandatory Age-37 Retirement)**: Reads and writes contract-years through the canonical Phase 5J `Contract` CSV field. Builds on the committed `RetirementAge = 37` data/save normalization to add contract length clamping ($\min(5, \max(1, 37 - \text{Age}))$), `"Retiring at End of Season"` status badges at `Age == 36`, July 1 rollover removal of `Age >= 37` players from active squads/market/match payloads, automatic Best-XI rebalance (preserving `GK` in Slot `0`), and a `"BOARD"` Inbox retirement report.

## 4. Technical Risks & Required Regression Tests (Phases 5–7)

### Key Technical Risks to Monitor

1. **CSV `Stamina` vs. `Physical` Mapping**: `PlayerAttributes` currently stores 6 core attributes (`Pace`, `Shooting`, `Passing`, `Dribbling`, `Defending`, `Physical`). Binding the existing CSV `Stamina` column onto a dedicated `int Stamina` field on `Player` ensures match endurance scales accurately without distorting `Physical` duel calculations or GK 6-stat mappings.

2. **Match Stamina & Recovery Balance**: If `MatchEngine` drains $> 75\%$ stamina in a single 90-minute match while recovery is $30\%$/day, congested 3-day fixture turnarounds could leave starters below $60\%$ stamina unless `BaseDrain` and `stamina_recovery_rate_per_day` are tuned together.

3. **Real-Time Movement Responsiveness vs. Inertia**: Excessive turn-rate or deceleration damping in `MatchEngine` could make direct user movement feel sluggish; turning/acceleration constants must be profiled on both mouse-click and Android virtual stick inputs.

4. **`GOAL_CELEBRATION` State Timer & Match Clock Integrity**: During the `3.0–5.0s` touchline goal celebration run in `MatchEngine.cpp`, active ball physics, shot scoring, and match clock progression must remain cleanly paused so goals cannot double-trigger and celebration timers always expire deterministically even when skipping or pausing.

5. **Injury & Age-37 Retirement Squad Soft-Lock Edge Cases**: If multiple injuries or July 1 retirements thin out a squad (especially `GK`s), `CareerState` must ensure a club always retains at least 11 available players (including a `GK` in Slot `0`) via emergency youth/reserve call-up fallback so matches cannot soft-lock.

### Planned Regression Suites for Upcoming Phases

* **Phase 5 Regression Suites**:

  * Historical **15 July 2006** `clubs.csv` load (`NewCareerView` `League -> Club`) & kit colour propagation to `MatchEngine`.

  * CSV `Stamina` column differential drain test (90-rated `Stamina` player vs. 50-rated `Stamina` player over identical 90-minute simulation).

  * Post-match stamina persistence + 3-day `advance_day()` recovery ($+30\%$/day capped at $100\%$) + Save/Load round-trip.

  * Injury lifecycle test (sustained in match -> blocked in `SquadView`/`PreMatchView` -> daily countdown in `advance_day()` -> cleared on day `0` -> Save/Load persistence).

  * Verify `KEY_R` remains the post-match Next Match shortcut, does not trigger during live play, and does not interfere with pass/shot/tackle/dribble controls; verify real-time steering movement velocity ramps.

  * `GOAL_CELEBRATION` `3.0–5.0s` touchline run timer & kickoff reset verification, contextual event emission (`GOAL`, `SAVE`, `FOUL`, `SUBSTITUTION`), home vs. away goal announcement routing, and `AudioManager` menu/match bus crossfade checks.

* **Phase 6 & 7 Regression Suites**:\n\n  * Phase 6D: verify Phase 5H goalkeeper intelligence and normal keeper return behavior; Phase 5F GK Rush is complete. Verify all three Playstyle fields render in order and empty values do not produce broken UI.

  * `TrainingView` 4-group assignment persistence, OVR recalculation after attribute XP thresholds, and age/potential growth differentiation.

  * 6-criteria Transfer Search (`Name`, `Club`, `Age`, `Nationality`, `League`, `Position`), `NHHA72528` former-Tuesday-League visibility gate (shared Phase 5J implementation), $> 96$ Base OVR Playstyles gate, and July 1 Age-37 mandatory retirement.

## 5. File Inventory & Cleanup Checklist

### Active Project Files

* **C++23 GDExtension Core (`src/`)**:

  * `src/match_engine.h` / `src/match_engine.cpp` (Phase 1–2C simulation engine; Phase 5E user-verified stamina/attribute/AI/movement implementation in `30e281a`, HUD/MatchScene follow-ups in `9a1e9a5` and `0822a95`; stray-token compile blocker in `_compute_tactical_target` was removed in `52729a`; remaining clearance/defender coupling and balance verification; planned Phase 5K `GOAL_CELEBRATION` 3–5s state & event hooks; planned Phase 7E Playstyle hooks)

  * `src/CareerState.h` / `src/CareerState.cpp` (Phase 3A & Phase 4A central career state, GK-only Slot `0` guard, GK 6-stat export, player metadata & Age-37 save normalization; planned Phase 5D `clubs.csv` & Codes; planned Phase 5F/5G/6B/7E/7F systems)

  * `src/mainplayer.h` / `src/mainplayer.cpp` (GK 6-stat attribute accessors, player metadata, `RetirementAge = 37`; planned `Stamina`, `CurrentStamina`, `IsInjured`, `IsRetired`) & `src/team.h` / `src/team.cpp`

* **Data & CSV Registries (`demo/data/` & `Players_Database/`)**:

  * `demo/data/formations.csv` (Normalized 11-slot formation shapes)

  * `demo/data/clubs.csv` (Phase 5D 13-column registry including Stadium; 156 records / 28 league labels / 12 single-club leagues; historical audit remains outstanding)

  * `demo/data/players_2006_with_price.csv` (`res://data/players_2006_with_price.csv` — active runtime dataset with `Club`, `League`, `Nationality`, `Stamina`, and `Playstyle 1..3`)

  * `Players_Database/players_2006_with_price.csv` (retained separate preventive/source copy)

  * `demo/data/PlaystylesDescription.txt` (22-Playstyle reference; gameplay integration planned in Phase 7E)

* **GDScript UI & Scenes (`demo/`)**:

  * `demo/CareerShell.gd` / `demo/CareerShell.tscn` (Global route shell, header, modals, toast)

  * `demo/AudioManager.gd` & `demo/assets/audio/` (planned Phase 5K menu/career music, stadium ambience, commentary, goal announcements & full-time audio controller)
  * `demo/MatchConclusion.gd` / `.tscn` (planned Phase 5N full-time summary, POTM, scorers/cards, competition result summary and CareerShell return)

  * `demo/DashboardView.gd` / `demo/DashboardView.tscn` (Career Dashboard)

  * `demo/SquadView.gd` / `demo/SquadView.tscn` (Phase 4B Interactive 2D Pitch, drag-and-drop + click-swap GK-only Slot `0` lock, XI/Bench/Reserves, Roles & Kit Numbers)

  * `demo/TacticsView.gd` / `demo/TacticsView.tscn` (Phase 4B Permanent Club Formation & Tactical Sliders)

  * `demo/YouthView.gd` / `demo/YouthView.tscn` (Phase 4B Youth Academy Facilities, Coaches & Prospect Promotion)

  * `demo/InboxView.gd` / `demo/InboxView.tscn` (Split-pane News & Inbox)

  * `demo/PlayerProfileModal.gd` / `demo/PlayerProfileModal.tscn` (Universal 4-mode player modal with Goalkeeper 6-stat display: `Diving`, `Reflex`, `Positioning`, `Reaction`, `Kicking`, `Physical`)

  * `demo/CareerRegressionTest.gd` (current source contains Phase 3 baseline Suites 1–8; Phase 4/5D regression coverage is still to be added)

* **Documentation**:

  * `ROADMAP.md` (canonical project roadmap)

  * `DEVELOPMENT_STATUS.md` (this current engineering handoff)

### Duplicate / Legacy Backup Files Recommended for Removal in Phase 4C

* `demo/DashboardView_2.gd` / `demo/DashboardView_2.tscn`

* `demo/InboxView_2.gd` / `demo/InboxView_2.tscn`

* `demo/PlayerProfileModal_2.gd` / `demo/PlayerProfileModal_2.tscn`

* No numbered roadmap/status backup documents are present in the repository root at the reviewed commit; keep `ROADMAP.md` and `DEVELOPMENT_STATUS.md` as the canonical documents.

* *Cleanup Rule*: Run `rg "_2\.(gd|tscn)" demo/` to verify zero active `.tscn` `ext_resource` dependencies remain, then remove stale `*_2` files before committing Phase 4C.

## 6. Historical Verification Matrix — Phases 1–4 [SKIPPED BY USER DIRECTION]

> The commands, suites and manual checklists below are retained only as historical documentation for the earlier skipped-verification instruction. The user has since explicitly confirmed that all Phase 5 work is complete and verified with no errors. Do not treat old Phase 5A–5I skip language in this historical material as current status. Phase 6 verification is active.

### Archived Phase 4C Build & Test Verification Matrix

### Step 1 — Recompile C++23 GDExtension (Windows MinGW/GCC 16.1.0 UCRT64)

```powershell
scons platform=windows target=template_debug api_version=4.7 -j6
```

* **Expected Artifact**: `demo/bin/libfootball.windows.template_debug.x86_64.dll` updated with Phase 4A `CareerState` method bindings (`swap_squad_players` with strict GK-only Slot `0` guard, `_player_to_dict` GK 6-stat keys, `set_club_roles`, `set_player_jersey_number`, `get_club_tactics`, `set_club_tactics`, `get_youth_academy_info`, `upgrade_youth_facility`, `assign_youth_coach`, `promote_youth_player`) plus the `4aa3a2a4b227006758f2421c1042657c921b3fe6` player metadata loader and Age-37 save normalization.

### Step 2 — Automated Regression Verification (`demo/CareerRegressionTest.gd`)

| Suite | Scope | Key Assertions | 
| ----- | ----- | ----- | 
| **Suites 1–8** | Phase 3A–3D Baseline | Deterministic bootstrap, atomic Save/Load, `DashboardView` auto-refresh, `InboxView` chip reset & `"board"` -> `"club"`, `PlayerProfileModal` centering & 4 modes. | 
| **Suite 9** | `SquadView`, GK Lock & GK 6-Stat Profile | `XI <-> Bench <-> Reserves` swaps, strict rejection of non-`GK` drag/swap into Slot `0` (`GK`) and `GK` into Slots `1–10`, `GK <-> GK` swap allowance, `is_gk` 6-stat dictionary export (`diving`, `reflex`, `positioning`, `reaction`, `kicking`, `physical`), positional OVR penalty calculation, Captain/Set-Piece/Jersey (`1–99`) persistence, and `MatchEngine` lineup sync. | 
| **Suite 10** | `TacticsView` & Scope Isolation | Formation + 6 slider mutations persist across route switches and Save/Load without leaking temporary in-match `TACTIC` changes. | 
| **Suite 11** | `YouthView` & Academy Growth | Facility/Scouting upgrades deduct `club_balance` and fail gracefully on insufficient funds; coach assignment scales weekly XP; 7-day `advance_day()` increments training XP without premature age `+1`; annual rollover increments age; `promote_youth_player()` moves prospect to senior squad + posts Inbox alert; youth-coach hiring, wages, affordability/duplicate guards and Save/Load. | 
| **Suite 12** | Phase 4 Full Round-Trip | Mutate XI, roles, kit numbers, permanent tactics, youth upgrades, and promote a prospect -> `save_career()` -> `load_career()` -> verify exact state parity. | 

### Step 3 — Manual Cross-Viewport & Interactive QA Checklist

1. **Desktop Viewport (`1280x720`)**:

   * Open `Squad` tab -> verify 11 pitch markers match `formations.csv` geometry, attempt to drag and click-swap an outfield player onto the `GK` slot (confirm it is blocked with the GK-only warning banner), swap a bench `GK` onto Slot `0` (confirm allowed), edit Captain and jersey number, and inspect a `GK` in `PlayerProfileModal` to verify the 6 Goalkeeper stats (`Diving`, `Reflex`, `Positioning`, `Reaction`, `Kicking`, `Physical`).

   * Open `Tactics` tab -> switch formation (`4-3-3` -> `4-2-3-1`), adjust `Pressing` and `Tempo` sliders, verify stamina/risk tooltip updates, switch away and back to confirm persistence.

   * Open `Youth` tab -> upgrade Academy Facility (confirm top header balance pill decrements immediately), assign a youth coach, advance 7 days via `+1 Day` to verify weekly training progress ticks, and promote an eligible prospect (confirm unread Inbox badge increments and prospect appears in `Squad` reserves).

2. **Narrow / Mobile Viewport (`800x480` & Portrait)**:

   * Confirm `CareerShell` sidebar collapses into drawer (`< 780px`), `SquadView` pitch + bench stack cleanly without horizontal overflow, and `PlayerProfileModal` remains centered within viewport bounds.