# Interview Prep — CourseApp

## Junior Question Bank (20 Questions × 3 Sentences)

1. **What is a `ChangeNotifier`?**
   A `ChangeNotifier` is a Flutter listenable class that holds mutable feature state and calls `notifyListeners()` whenever that state changes. In `lib/features/collection/state/collection_notifier.dart`, `CollectionNotifier` manages loading, saving, items, and errors without importing `BuildContext`. Calling `notifyListeners()` inside a `finally` block guarantees the UI exits the loading state even when an `ApiException` is thrown.

2. **How does `provider` differ from `setState`?**
   `setState` updates local state inside a single `State` object, whereas `provider` exposes shared state down the widget tree through an `InheritedWidget`. In `lib/main.dart`, `MultiProvider` injects `CatalogueNotifier` and `CollectionNotifier` above routes so multiple tabs stay synchronized. Using `provider` avoids passing callbacks through intermediate constructors and keeps business logic out of widget trees.

3. **Why inject a repository through the constructor?**
   Constructor injection decouples state classes from concrete network implementations so fake or mock repositories can be substituted easily. In `lib/features/catalogue/state/catalogue_notifier.dart`, `CatalogueNotifier` accepts the abstract `CourseRepository` interface rather than instantiating `HttpCourseRepository`. This allows offline tests and `USE_FAKES=true` mode to run deterministically without real sockets.

4. **What is the difference between `watch`, `read`, and `select`? (*)**
   `watch` subscribes a widget to every change on a notifier, `read` fetches the current instance once without listening, and `select` subscribes only to a single derived value. In `lib/main.dart`, `_HomeShell` uses `context.select<CollectionNotifier, int>((c) => c.count)` for the navigation badge, while button handlers call `context.read`. Using `select` prevents the navigation bar from rebuilding when unrelated flags like `isLoading` change.

5. **Why must `ChangeNotifier` never hold `BuildContext` or `Navigator`?**
   Storing `BuildContext` inside a state class couples domain logic to widget lifecycles and breaks pure Dart unit testing. In `lib/features/auth/state/auth_notifier.dart`, `signIn` returns a `bool` and `LoginScreen` checks `if (!mounted)` before calling `Navigator`. Returning outcomes to the UI keeps navigation declarative and eliminates context leaks after widget disposal.

6. **How do you prevent errors when a screen is popped during an async request?**
   You check `mounted` before touching `BuildContext` after an `await` and ignore responses from superseded or cancelled requests. In `lib/features/catalogue/state/catalogue_notifier.dart`, `_requestToken` increments on every `load()` call so late responses from earlier requests exit early. Tracking request tokens prevents race conditions when users type quickly in search or leave a screen mid-flight.

7. **What is a `sealed class` in Dart and why use it for network errors?**
   A `sealed class` restricts all direct subtypes to the same library so the compiler enforces exhaustive `switch` handling without a `default` branch. In `lib/core/api/api_exception.dart`, `ApiException` is sealed with six subclasses including `NoConnectionException` and `ServerException`. Adding a new HTTP error subtype immediately highlights every screen in the project that needs a dedicated user message.

8. **Why wrap `http.Client` inside an `ApiClient` class?**
   A central `ApiClient` standardizes HTTPS URI building, timeouts, authorization headers, and status/JSON error translation in one place. In `lib/core/api/api_client.dart`, `_send` enforces a 10-second timeout, attaches the `Bearer` token, and maps failures to `ApiException`. Centralizing wire concerns keeps feature repositories focused purely on endpoint paths and model serialization.

9. **How should `SocketException` and `TimeoutException` be handled?**
   Both exceptions signal transport failure and should be translated into a single domain connectivity error rather than leaking platform exceptions to widgets. In `lib/core/api/api_client.dart`, `_send` catches both `SocketException` and `TimeoutException` and throws `NoConnectionException`. Mapping timeouts to `NoConnectionException` lets `ResourceStateView` display one consistent offline message with a `Retry` button.

10. **Where should authentication tokens be stored?**
    Authentication tokens must live in encrypted platform storage (`flutter_secure_storage`) backed by Android Keystore and iOS Keychain. In `lib/core/storage/secure_store.dart`, `FlutterSecureStore` manages token persistence, and `ApiClient` reads it directly when building headers. Neither screens nor repositories ever read, store, or log the raw token string.

11. **Where should user preferences and offline cache files live?**
    Small key-value settings belong in `shared_preferences`, while larger structured offline caches belong in `getApplicationDocumentsDirectory()`. In `lib/core/storage/settings_notifier.dart` and `cache_store.dart`, dark mode and default filters use `SharedPreferences` while `courses_cache.json` is written to the documents directory. Keeping user-visible data out of `getTemporaryDirectory()` prevents the OS from wiping saved files under storage pressure.

12. **Why parse JSON numbers through `num` in `fromJson`? (*)**
    JSON decoders parse whole numbers as `int` and decimals as `double`, so casting a JSON value directly `as double` throws a `TypeError` when the server sends an integer. In `lib/features/collection/models/study_entry.dart`, `hoursLogged` is parsed via `(json['hoursLogged'] as num).toDouble()`. Converting through `num` safely accepts both `5` and `5.5` and wraps any genuine type mismatch in `BadResponseException`.

13. **How do you parse nullable fields and dates safely in Dart models?**
    Nullable JSON keys should map to nullable `T?` properties without force-unwrapping (`!`), and date strings should be validated with `DateTime.tryParse`. In `lib/features/collection/models/study_entry.dart`, `notes` is parsed as `String?` and `targetDate` throws `BadResponseException` if `DateTime.tryParse` returns `null`. Avoiding `!` turns malformed server fields into a controlled error screen instead of an unhandled crash.

14. **Why place derived properties on models instead of inside `build()`?**
    Putting computed getters on immutable model classes keeps `build()` purely declarative and allows business calculations to be unit-tested without widgets. In `lib/features/catalogue/models/course.dart`, `estimatedStudyHours` computes `credits * 15`, and `StudyEntry.daysRemaining` computes remaining days on `StudyEntry`. Separating calculations from layout prevents duplicated formulas across list tiles and detail screens.

15. **How does `PopScope` protect unsaved form edits?**
    `PopScope` intercepts system back gestures and app bar back navigation so the screen can confirm discarding dirty form state. In `lib/features/collection/ui/study_entry_form_screen.dart`, `canPop` stays `false` whenever `_isDirty` is `true`, triggering a confirmation dialog unless `_allowPopNow` was set by Save. This protects user input on accidental back swipes without blocking programmatic `Navigator.pop(saved)` after a successful submit.

16. **How do you prevent duplicate API submissions from rapid button taps?**
    You disable the submit button's `onPressed` callback while the async request is in flight and show a progress indicator. In `lib/features/collection/ui/study_entry_form_screen.dart`, `FilledButton` sets `onPressed: isSaving ? null : _save` driven by `CollectionNotifier.isSaving`. Disabling the control guarantees a double tap dispatches at most one `POST` or `PUT` request.

17. **Why initialize `TextEditingController` in `State` and call `dispose()`?**
    Controllers hold text selection state and native listeners that must survive widget rebuilds and be released when the route closes. In `lib/features/collection/ui/study_entry_form_screen.dart`, all five controllers are created in `initState()` and disposed in `dispose()`. Creating controllers inside `build()` would reset cursor position on every rebuild and leak listeners.

18. **How do you adapt a list screen for tablets or wide windows?**
    You use `LayoutBuilder` to inspect incoming `BoxConstraints` and switch between single-column and multi-column layouts at a breakpoint. In `lib/features/catalogue/ui/catalogue_list_screen.dart`, `LayoutBuilder` renders `_CourseGrid` at `constraints.maxWidth >= 600` and `_CourseList` below 600 px. Measuring parent constraints responds to split-screen windows as well as device orientation changes.

19. **How should external links (`https:` or `mailto:`) be launched safely?**
    You construct a `Uri`, await `launchUrl()`, and inspect the returned `bool` to handle devices that lack a matching handler app. In `lib/features/catalogue/ui/course_detail_screen.dart`, `_openUrl` checks `if (!launched && context.mounted)` and displays a `SnackBar` fallback. Checking the return value prevents silent no-ops when opening syllabus URLs or instructor email links.

20. **Why use `--dart-define` and exclude keystores from Git?**
    `--dart-define` injects environment hosts and feature flags at compile time without editing source files, while gitignoring signing keys prevents credential leaks in commit history. In `lib/core/env.dart`, `Env` is the sole file calling `fromEnvironment`, and `key.properties` plus `*.jks` are excluded in `.gitignore`. Keeping secrets out of Git history ensures public repositories remain safe to share with reviewers.

---

## Level 5 — Three Interview Stories (< 90 Seconds Each)

### 1. Bug Story (Five Beats)
- **Symptom:** Opening a study entry returned from JSON occasionally crashed with a `TypeError` when `hoursLogged` was a whole number like `5` instead of `5.0`.
- **Wrong first guess:** I first thought the form's `TextEditingController` was saving an integer string without a decimal point.
- **What found it:** Writing a `fromJson` unit test with mixed integer and decimal JSON values reproduced the exact cast failure in under a second.
- **The fix:** I changed numeric parsing in `lib/features/collection/models/study_entry.dart` to `(json['hoursLogged'] as num).toDouble()` and wrapped `TypeError` in `BadResponseException`.
- **The habit:** Every model I write now gets two `fromJson` unit tests before any UI is built—one with valid mixed numbers and one with an invalid field type.

### 2. Design Decision Story
- **Decision & Alternative:** I placed `CourseRepository` and `StudyPlanRepository` behind abstract interfaces with deterministic `Fake...` implementations instead of calling `http.Client` directly inside `ChangeNotifier`.
- **What the alternative would have cost:** Calling `http.Client` directly inside `ChangeNotifier` would have coupled state management to network sockets, making offline demos impossible and forcing every notifier test to mock raw HTTP responses.
- **Result:** Switching `--dart-define=USE_FAKES=true` in `lib/main.dart` runs the entire app offline with realistic simulated delays while keeping production HTTP code untouched.

### 3. One Thing I Would Do Differently in Lab 2
- I would finalize the exact JSON field schema and offline cache metadata (such as saving the cache timestamp alongside `courses_cache.json`) before building any form or detail screen. Because I added fields incrementally while building UI screens, I had to revisit `fromJson`, `toJson`, and test fixtures multiple times. Locking the data contract and fake seed data on day one makes every subsequent screen and test straightforward.