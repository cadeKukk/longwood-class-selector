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

Two courses conflict when they share a weekday and their meeting times overlap. A class that ends at 9:50 does not conflict with one that starts at 9:50. For a course with a lab, the lab's days and time are checked as well, both against the new course and against the courses you already have.

To see it, register for `ACCT 240` and then search for `POLS 101`. Both meet Monday, Wednesday and Friday from 9:00 to 9:50, so the POLS 101 card turns red and its button reads Schedule Conflict. Tapping it offers View Schedule or Replace ACCT 240; Replace drops ACCT 240 and registers POLS 101 in one step. If the new course would still conflict with another registered course, Replace changes nothing and names that course.

The Schedule tab checks every pair of registered courses again and shows a Schedule Conflicts Detected banner if any overlap. The rules are in `hasScheduleConflict` and `checkForScheduleConflicts` in `Model/CourseViewModel.swift`.

## Known issues

Found while capturing the screens above:

- The first time you tap a course after launch, on the catalog or the schedule, the details sheet opens blank. Swipe it down and tap again.
- On a full course's catalog card the Join Waitlist button is disabled. Joining works from the course's details sheet.

## Source map

| Path under `longwood class selector/` | Purpose |
| --- | --- |
| `Model/CourseDataService.swift` | Bundled course records |
| `Model/CourseViewModel.swift` | Registration, filtering, sorting, and waitlist state |
| `Model/Course.swift` | Course and meeting-day types |
| `Views/` | Catalog, course details, schedule, and profile screens |

The project was created for coursework at Longwood University. The university has not endorsed this prototype.
