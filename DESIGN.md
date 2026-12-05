# Gull product design and next milestones

## Confirmed product decisions
- Product name: Gull
- Platforms: Android first; iOS source compatibility
- Accounts: Email/password and phone OTP
- Admin: one owner account only, assigned by secure Firebase custom claim
- Language: English and Urdu
- Audience: school and college students

## Data model
- `users/{uid}/classes/{classId}`: subject, room, teacher, day, startMinutes, endMinutes
- `announcements/{announcementId}`: message, createdAt, createdBy
- Admin authorization: Firebase Authentication custom claim `admin: true`

## Planned phases after this foundation
1. Account profile, password reset, account deletion and data export.
2. Push notifications for upcoming classes and admin announcements.
3. Verified holiday/special-day management with source and update date.
4. AI timetable assistant with safe server-side access limited to the signed-in student's data.
5. Accessibility, Urdu RTL polish, time-zone handling and automated tests.
6. Privacy policy, app-store assets, production security review and release.
