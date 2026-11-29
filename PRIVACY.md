# Workout Plus privacy policy

Effective 29 November 2026

Workout logs, measurements, notes, optional profile details, and progress photos
are stored locally in the app container or its shared App Group. There is no
app account, analytics SDK, advertising SDK, or app-operated upload server.

Apple Health remains optional. Connecting requests access to bodyweight,
workouts, and active energy. Workouts and bodyweight are written only when their
sync settings are enabled. Estimated calorie writing remains off by default.
The calorie estimate is not a validated measurement. Manage permissions and
previously synced records in Apple Health. Editing a local log does not rewrite
an already synced Health workout.

Exercise images download automatically from the HTTPS image hosts specified in
plans. The starter plan uses GitHub's raw.githubusercontent.com service. Those
hosts receive ordinary request metadata, including an IP address. Workout logs
and progress photos are not uploaded by these requests. Downloaded images are
cached within a 100 MB disk budget and included in device backups; Settings can remove orphaned
exercise images. Import only plans whose external image links you trust.

Workout details in widgets, Live Activities, and the Dynamic Island are off by
default and can be enabled in Settings. Views are marked privacy-sensitive so
iOS can redact them where applicable. Rest notifications use generic wording
when external workout details are disabled. iOS controls notification and Live
Activity availability. The app has no general inactive-window privacy cover.
Optional app authentication gates the active app only when explicitly enabled.

Progress photos use iOS file protection. Device backups can include photos,
training data, profile settings, and cached exercise images. JSON/CSV training
exports exclude photos and optional profile settings. Shared exports are
unencrypted. Clipboard exports expire after five minutes and may be available
through Apple's Universal Clipboard, depending on system settings. Temporary
export files are cleaned when closing Export and on app launch. Copies shared elsewhere are controlled by you and the recipient.

Settings includes a confirmed erase-all action, with separate local-only and
linked-Health deletion choices. Previously shared copies and device backups
cannot be erased by the app. A privacy policy and support links are available
in Settings. Date of birth is optional and height choices cover 50–280 cm.

Do not attach personal workouts, photos, exports, identifiers, or Health records
to public issues. Report security concerns through
[GitHub private security reporting](https://github.com/ParhamRahimi/Workout-Plus/security/advisories/new).
See [Support](SUPPORT.md) before sharing diagnostics.
