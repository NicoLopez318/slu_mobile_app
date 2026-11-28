# iServe Android prototype

This Flutter project replaces the default counter app with a navigable prototype based on the supplied iServe designs. It is a local UI prototype, not a connected production app.

## Reference UI revision

The screens now follow the supplied JPEG references: blue authentication screens, navy and purple cards, orange actions, the original headings and captions, and the supplied avatars, badges, podium, organization banner, event illustrations, and achievement photographs. Spelling, labels, contrast, and spacing were polished with the user’s approval. Budget Proposal is marked optional as explicitly requested.

53 artwork crops are bundled under assets/ui. The featured event campaign banner uses the original image with an accessible, interactive Join Event button. Poppins font weights and the OFL license are bundled under assets/fonts; authentication and feed paragraphs use Roboto. Artwork comes from the provided screenshots, so it retains their source resolution and backgrounds. The native layouts reflow on smaller phones and larger text settings.

After this revision, stop the current debug session and run the app again so the new assets and fonts load. In VS Code, press Shift+F5, then F5 with the Android emulator selected. The terminal equivalent is flutter run from the project folder.

## Screens

- Login and sign-up with form validation, password visibility, and navigation between the two forms.
- Dashboard with participation stats, calendar, leader podium, organization rankings, and navigation links.
- Navigation drawer opened by the top-right menu button.
- Events with direct registration, details, calendar, attendance photos, and reflection submission.
- Own organization only: achievements feed, member list, posts, image attachments, kudos, and comments.
- Leaderboards with individual/organization tabs and overall/participation/achievement filters.
- Activity proposal list, search, status filter, draft editor, pre/post document forms, and submission validation.
- Profile, badges, achievement submission, and searchable achievement archives.
- Notification preference controls and security setting entry points.

## Confirmed rules

- Organization members and officers can create posts and submit achievements.
- Only assigned moderators can propose an activity/event. An officer title alone does not grant proposal access.
- The president manages members and assigns moderators. The sample president is also assigned as a moderator.
- Organizations and user roles are assigned in the separate management system. Presidents can adjust their own organization's membership and moderators.
- Members register for events directly without approval.
- Attendance requires a live time-in photo, live time-out photo, and reflection. Submissions await review; submitting does not award points.
- Individual and organization rankings are distinct. Approved member points also contribute to the organization total.
- Both pre-activity and post-activity document sets are required before proposal submission, as explicitly requested. Budget Proposal is optional. All other listed documents are required.
- File uploads accept PDF/JPG/PNG, maximum 10 MB per file. Android validates file contents and size before saving a local copy.

## Android media

The native bridge in MainActivity opens the Android system camera for live attendance proof and the Android system document picker for attachments. It uses a FileProvider scoped to the attendance cache. No broad storage permission or gallery access is requested for attendance.

Camera and file selection require Android. They have not been verified on physical hardware. Cancellation returns to the current form without marking proof as captured.

## Prototype boundaries

- Valid-looking login/sign-up fields open the sample app; there is no account creation, real authentication, or saved session. Remember me is a visual control until authentication is connected.
- Google sign-in, password reset, password changes, 2FA, device management, and push notifications require the account/backend service. The UI does not claim these actions succeeded.
- The Settings page follows the supplied notification and security design. “Enabled” and “3 Devices” are design fixtures; the security dialogs explain that account services are not connected. Production permissions must be enforced by the server.
- Registration, posts, comments, drafts, preferences, and submissions exist in memory for the current session. Uploaded files are stored in private app storage, but their records are not restored after restart.
- Sample rankings, points, badges, and level progress are fixtures. Point rules, badge thresholds, approved transactions, and published rankings still need management-system integration.
- Displayed profile, dashboard, and ranking totals follow the individual reference screens; the differing sample totals are fixtures until management-system data is connected.
- Dates in sample event records match the May 2026 design fixtures. Newly captured proof uses the device time; production proof timestamps should be validated server-side.

## Validation

Verified on October 17, 2026 using Flutter 3.47.2 and Dart 3.13.2:

- All 27 functional and responsive tests passed, plus one render verification covering 17 reference screens and forms (28 checks total).
- Flutter analysis reported no issues.
- Dart formatting completed successfully.
- The Android manifest and FileProvider paths parsed successfully.

The suite checks all seven main screens while scrolling at 320 px with 1.4 text scale and at 412 px with normal text scale. It also checks login/sign-up at small widths, profile cards, navigation, permissions, event registration, document requirements, and attendance validation.

Related layout fixes cover wrapping section headings/actions, constrained dashboard header text, adaptive profile cards, calendar sizing, status rows, and dropdowns. Tests target visible controls and wait for scrolling/layout before tapping.

The user successfully launched the earlier prototype in the Android emulator. This visual revision was verified with Flutter analysis, widget tests, and rendered PNGs; it has not been rebuilt as an APK in this task. Camera/file-picker behavior still needs a device check.

To rerun the verified checks:

```sh
dart format lib test
flutter analyze
flutter test
```

A device is not required for these automated checks.

When ready for a phone or emulator:

```sh
flutter run
```

Entry point: lib/main.dart. Screens and shared components: lib/src/.

## Frontend polish — October 17, 2026

- Corrected achievement, date, award, revision-status, and notification labels. The achievement archive action now says Submit Achievement.
- Added selected states to organization tabs and navigation items, plus larger organization post actions.
- Unified Kudos and Comment controls: the heart represents Kudos, its count sits beside it, and the comment total appears separately.
- Improved secondary-text contrast, settings icons, caption sizes, and spacing between profile sections.
- Made profile statistics wider at phone sizes and used dark text on the gold ranking tile.
- Made dashboard organization rankings horizontally scrollable to keep names readable. Calendar event dots replace unreadably small event text; tapping a date opens its details.
- Kept the supplied photos and artwork. Business rules and backend integration were not changed.
- Validation: all 28 existing functional, responsive, and rendering checks passed; analysis and formatting passed. PNG previews regenerated. This revision has not been rebuilt or manually tested on an Android device.

## Dashboard and event detail cleanup — October 17, 2026

- Replaced raster podium composites with circular avatars and native rank badges, removing the visible rectangular backgrounds.
- Replaced shared radial card gradients with a solid navy surface to remove the large purple circles seen on the emulator.
- Removed the always-visible duplicate event detail panel and placeholder paragraph. View Details now opens an orange-outlined, dark bottom sheet with a close button, readable event information, and registration.
- Improved event-card typography, dates, spacing, and touch targets. Existing sample artwork remains; small source avatars retain their source-resolution limits.
- All 28 checks pass, including registration and opening/closing details. Render verification now captures 16 screens/forms, including event-details.png. Flutter analysis reports no issues.
## Orange accents and responsive sizing — October 17, 2026

- Orange now highlights navigation selections, organization tabs, leaderboard tabs and filters, the selected calendar date, and focused input borders.
- Replaced navigation raster icons, leaderboard rank thumbnails, leadership trophy thumbnails, and dashboard metric thumbnails with native Flutter icons/text. Circular profile images retain the supplied sample artwork.
- Arranged dashboard statistics in a two-column grid. Shortened leaderboard tabs to Leaders / Organizations, kept consistent tab font sizes, and separated leaderboard sections with normal spacing instead of overlapping borders.
- Reworked ranking rows with readable name, level, and point lines. Removed decorative boxed rank images and dense side-by-side point columns.
- Settings use orange icons without colored rectangular frames. Status labels sit beneath their descriptions, leaving room for labels and chevrons. Shorter descriptions and consistent margins reduce awkward wrapping.
- Validation: all 28 automated checks passed, including 320 px / 1.4 text scale and 412 px / normal text scale; analysis was clean. Render verification includes both leaderboard tabs (17 screens/forms). No Android APK build or manual emulator run was performed for this revision.
## Original icon style and transparent backgrounds

- Restored trophy, badge, star, and shield-rank artwork styles in place of the native replacement icons, retaining the accepted layout spacing and orange highlights.
- Added nine alpha PNG variants under assets/ui/*-transparent.png using the built-in image generation/editing tool with original icons as references. Original raster files remain untouched. AI background editing may alter fine image details; the provided samples remain available.
- Dashboard podiums combine original circular profile pictures with transparent rank shields. Profile badge artwork uses silhouette clipping to hide outside square corners.
- Restored original proposal copy, including Compact mobile view and Need Revision.
- All 28 automated checks pass; analysis is clean. Asset transparency was checked and all 17 screen/form previews were refreshed. Restart the app to load the new asset bundle.
## Inline event details - October 17, 2026

- View Details now expands an orange-outlined panel directly below the selected event, replacing the earlier bottom sheet. Animated height follows the content and pushes following cards downward.
- Hide Details and the close button collapse the panel. Opening another event switches the expanded panel. The featured event also expands inline.
- Registration updates the event and button immediately. Points still require attendance approval.
- All 29 automated checks pass, including registration, panel placement, switching events, and 320 px width with enlarged text. Render previews were refreshed and visually checked. Flutter analysis is clean. No Android APK build or manual emulator run was performed for this revision.

## Proposal list mobile cleanup - October 17, 2026

- Removed the sample record that incorrectly treated Event / Submitted by table headings as a proposal.
- Each of the four sample proposals now leads with the activity title, followed by a labeled submitter and date, with status and the existing view action below. Text wraps naturally with consistent card padding.
- Moderators and the other proposal-page sections retain their existing behavior and layout.
- All 29 checks passed, including narrow-screen and enlarged-text coverage. Analysis is clean; the proposal render was visually reviewed.
