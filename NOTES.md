# Practice 15 Notes

## Level 1 — 90-Second GitHub Review
- **My profile (90s incognito check):**
    - *Saw immediately:* Real name, photo, bio (`Flutter developer · KBTU · 2026`), pinned `courseapp` repository and cleaned practice repository, `README.md` with two screenshots above the fold, run commands (`USE_FAKES=true`), 5-line architecture, team table, and `v1.0.1` GitHub Release with `arm64-v8a` APK.
    - *Did not see / checked closely:* Verified via `git log --all --diff-filter=A --name-only` that `build/`, `key.properties`, and `*.jks` never entered git history.
    - *Contribution graph reflection:* Clustering commits into a single final push signals last-minute crunching and poor pair coordination to a reviewer; spreading commits across feature branches and PRs proves steady incremental progress.
- **Classmate profile (90s check — 3 sentences):**
    1. Your pinned Lab 2 repository shows clear separation between `core/` and `features/`, plus a working release APK in Releases.
    2. In `README.md`, adding the exact test count and `--dart-define=USE_FAKES=true` command right under the screenshots makes it faster to run locally.
    3. First question I would ask you: walk me through how your repository maps HTTP status codes and timeouts into UI error states.

## Level 2 — CV Feedback ("What would you ask me first?")
- **Reviewer who hires developers:** "Open `api_client.dart` and your test folder—show me how you verify timeout and 500 error handling without hitting a live server."
- **Reviewer who does not hire developers:** "How does someone actually install and try this app on their phone, and what problem does it solve for a student?"

## Level 3 — Voice Recording Self-Review (5 Questions)
- **Two things to change after listening:**
    1. Cut filler pauses ("um" / "so basically") between sentence 1 (definition) and sentence 2 (file location in `CourseApp`).
    2. Keep sentence 3 strictly to one concrete technical detail instead of starting a fourth explanatory sentence.

## Level 4 — 20-Minute Live-Coding Warm-Ups
- **Warm-up 1 (`warmups/warmup1_counter`):** Completed `CounterNotifier`, `MultiProvider` above `MaterialApp`, two screens sharing count via `watch` in `build` and `read` in `onPressed` within 14 minutes. Committed at 20:00.
- **Warm-up 2 (`warmups/warmup2_four_states`):**
    - *Attempt 1:* Finished sealed state/exception switch, `FakeItemsRepository` with toggleable failure, and `Retry` button in 18 minutes (stalled ~2 minutes on `DropdownButton` error trigger).
    - *Attempt 2 (2 days later, cold):* Finished in 12 minutes; stated the 4-branch `switch` and mounted-free notifier plan in the first 90 seconds.
    - *Improvement:* **6 minutes faster** (18 min $\rightarrow$ 12 min).
- **Warm-up 3 (`warmups/warmup3_form`):** Built 2-field `Form` with `GlobalKey<FormState>`, controllers initialized in `initState` and disposed in `dispose`, plain validator function `validateCourseTitle`, and unit test in 15 minutes.
- **Minute-18 interviewer pitch:** "The core flow compiles and runs cleanly; next I would extract the state into a `ChangeNotifier` and add a unit test for the error path—would you like me to start on that?"