# Minimal-Todo: test coverage and test cases

Scope follows the APK in the repository (app/app-release.apk). The source code is newer (for example, a Description field), so features missing from the APK are not covered.

| ID | Feature | Steps | Expected result | Type |
|----|---------|-------|-----------------|------|
| TC01 | Empty state | Launch a fresh install | Empty-list message is shown | Automated |
| TC02 | Add | Tap +, enter a title, save | Todo appears in the list | Automated |
| TC03 | Validation | Tap +, save with an empty title | No todo is created | Automated |
| TC04 | Edit | Open a todo, change the title, save | New title replaces the old one | Automated |
| TC05 | Delete | Swipe a todo | Todo is removed | Automated |
| TC06 | Undo | Swipe a todo, tap Undo | Todo is restored | Automated |
| TC07 | Persistence | Add a todo, restart the app | Todo is still listed | Automated |
| TC08 | Reminder fields | Turn the reminder switch on, then off | Date and time fields show, then hide | Automated |
| TC09 | Night mode | Settings, tap Night Mode | Summary reads "Night mode is on" | Automated |
| TC10 | About | Menu, About | Version is shown | Automated |
| TC11 | Past reminder | Set a time in the past | Warning says the date is in the past | Automated |
| TC12 | Notification | Set a reminder 2 minutes ahead, wait | Notification is shown | Automated |
| TC13 | Remove from reminder | Open the notification, tap Remove | Todo is removed | Automated |
| TC14 | Reorder | Long-press and drag a todo, restart the app | New order is kept | Automated |
| TC15 | Snooze | Open the notification, snooze | Todo stays with a new reminder time | Automated |
