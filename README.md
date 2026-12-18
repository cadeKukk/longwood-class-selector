# Longwood class selector

A SwiftUI course-registration prototype with a local sample catalog. Browse courses, inspect prerequisites, register or join a waitlist, and view a weekly schedule. It does not connect to Longwood's registration system.

## App preview

<p>
  <img src="docs/screenshots/registered.png" width="200" alt="Course catalog searched for ACCT 242: the course card is outlined in green, marked Registered, with a red Drop Course button">
  <img src="docs/screenshots/course-details.png" width="200" alt="Course details sheet for CMSC 140, marked Closed with 0 seats available, showing instructor, location, meeting time and description">
  <img src="docs/screenshots/schedule.png" width="200" alt="My Schedule tab: a Monday to Friday grid with ACCT 240 on Monday, Wednesday and Friday at 9:00 and ACCT 242 on Tuesday and Thursday at 11:00, 6 credits in 2 courses">
  <img src="docs/screenshots/waitlist.png" width="200" alt="Bottom of the Schedule tab: a Waitlisted Courses section listing CMSC 140">
</p>

The running app in an iPhone 17 Pro simulator on iOS 26.5, captured on 2026-11-10 from the committed Xcode project and its sample courses (built with Xcode 27.0). The screens show what the app looks like after registering for ACCT 240 and ACCT 242 and joining the waitlist for CMSC 140, which is full.

<p>
  <img src="docs/screenshots/catalog.png" width="200" alt="Course catalog at launch: a search field, an Open Courses filter, level and department chips, and the first course card, MATH 300, with 7 seats and a Register button">
  <img src="docs/screenshots/conflict-card.png" width="200" alt="Catalog searched for POLS 101: the card is outlined in red, tagged Time Conflict, reads Conflicts with ACCT 240 (9:00 AM - 9:50 AM), and its button says Schedule Conflict">
  <img src="docs/screenshots/conflict-alert.png" width="200" alt="Schedule Conflict alert over the POLS 101 card with two choices: View Schedule and Replace ACCT 240">
  <img src="docs/screenshots/schedule-replaced.png" width="200" alt="My Schedule after the replacement: POLS 101 on Monday, Wednesday and Friday at 9:00, 3 credits in 1 course">
</p>

A second run in the same kind of simulator, captured on 2026-11-29: the catalog at launch, then what a schedule conflict looks like. ACCT 240 was registered first; POLS 101 meets at the same time, and the last screen is the schedule after tapping Replace ACCT 240.

## Run it

```sh
git clone https://github.com/cadeKukk/longwood-class-selector.git
cd longwood-class-selector
open "longwood class selector.xcodeproj"
```

Select the `longwood class selector` scheme and an iPhone simulator, then run. The project targets iOS 18.4 or later. For a physical device, select your own signing team in Xcode.

## Demo walkthrough

1. Search for `ACCT 240` and tap Register on its card. Do the same for `ACCT 242`.
2. Search for `CMSC 140`, a full course. Tap the card to open its details, then Join Waitlist.
3. Open Schedule to see both registered courses in the weekly grid; scroll down for the waitlisted one. Tap a course there to drop it, leave the waitlist, or replace a course it conflicts with.
4. Return to Home and use Open Courses, a level, or a department filter to narrow the catalog. Courses that overlap your schedule are marked Time Conflict.
5. Open Profile to inspect the sample student and registration summary.

The catalog is 271 sample courses across 50 departments, all compiled into the app. Registrations live in memory and are gone when the app restarts. Pull to refresh simulates enrollment changes; it does not fetch the university's live catalog.

## Schedule conflicts

Two courses conflict when they share a weekday and their meeting times overlap. A class that ends at 9:50 does not conflict with one that starts at 9:50. For a course with a lab, the lab's days and time are checked as well.

To see it, register for `ACCT 240` and then search for `POLS 101`. Both meet Monday, Wednesday and Friday from 9:00 to 9:50, so the POLS 101 card turns red and its button reads Schedule Conflict. Tapping it offers View Schedule or Replace ACCT 240; Replace drops ACCT 240 and registers POLS 101 in one step.

The Schedule tab checks every pair of registered courses again and shows a Schedule Conflicts Detected banner if any overlap. The rules are in `hasScheduleConflict` and `checkForScheduleConflicts` in `Model/CourseViewModel.swift`.

## Known issues

Found while capturing the screens above:

- The first time you tap a course after launch, on the catalog or the schedule, the details sheet opens blank. Swipe it down and tap again.
- On a full course's catalog card the Join Waitlist button is disabled. Joining works from the course's details sheet.

## How the parts fit

```mermaid
flowchart TD
    App["longwood_class_selectorApp<br/>creates one RegistrationViewModel"]
    Data["CourseDataService<br/>271 bundled sample courses"]
    VM["RegistrationViewModel<br/>courses, registered, waitlisted<br/>conflict rules"]
    Tabs["ContentView<br/>tab bar and TabController"]
    Home["HomeView<br/>catalog, search, filters"]
    Schedule["ScheduleView<br/>weekly grid, waitlist"]
    Profile["ProfileView<br/>sample student"]
    Card["CourseCardView"]
    Detail["CourseDetailView<br/>details sheet"]
    List["CourseListView"]

    App --> VM
    Data -->|loaded once at launch| VM
    App --> Tabs
    Tabs --> Home
    Tabs --> Schedule
    Tabs --> Profile
    Home --> Card
    Home --> Detail
    Schedule --> Detail
    Schedule -->|Browse Course Catalog,<br/>when nothing is registered| List
    VM <-->|read and change| Home
    VM <-->|read and change| Schedule
    VM -->|read| Profile
```

The app creates one `RegistrationViewModel` and hands it to every tab, so a course registered on Home shows up on Schedule and Profile straight away. The view model loads the catalog from `CourseDataService` off the main thread at launch and keeps everything else in memory. Buttons on the cards and the details sheet call back into it (register, drop, join or leave a waitlist, replace), and `TabController` lets a screen switch to the Schedule tab, as View Schedule does.

## Source map

| Path under `longwood class selector/` | Purpose |
| --- | --- |
| `longwood_class_selectorApp.swift` | App entry point; creates the one `RegistrationViewModel` |
| `ContentView.swift` | Tab bar (Home, Schedule, Profile) and `TabController` |
| `Model/Course.swift` | `Course`, `Weekday` and `CourseLevel` |
| `Model/CourseDataService.swift` | The 271 bundled sample courses |
| `Model/CourseViewModel.swift` | `RegistrationViewModel`: registration, waitlist, conflict rules, filters and the simulated refresh |
| `Model/Student.swift` | The sample student shown on Profile |
| `Model/LongwoodTheme.swift` | Colours, spacing, and the navigation and tab bar styling |
| `Model/Toast.swift` | `Toast` and `ToastManager` (no screen draws `ToastManager`'s toasts yet; Home has its own) |
| `Views/HomeView.swift` | Catalog tab: search, Open Courses, level and department filters, pull to refresh |
| `Views/CourseCardView.swift` | One course in a list, with its Register, Waitlist, Drop or Schedule Conflict button |
| `Views/CourseDetailView.swift` | Details sheet for one course |
| `Views/ScheduleView.swift` | Schedule tab: credits, conflict banner, weekly grid, waitlisted courses |
| `Views/CourseListView.swift` | Catalog list opened from an empty schedule |
| `Views/ProfileView.swift` | Profile tab |
| `Views/MainTabView.swift`, `Views/WeeklyScheduleView.swift` | Another tab bar and schedule grid; not used by the running app |

`longwood class selectorTests/` and `longwood class selectorUITests/` hold Xcode's template tests. `docs/screenshots/` holds the images above.

The project was created for coursework at Longwood University. The university has not endorsed this prototype.
