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
retained on disk and included in device backups; Settings can remove orphaned
exercise images. Import only plans whose external image links you trust.

The app shows workout information and timers in widgets, Live Activities, the
Dynamic Island, and rest notifications, as it did before public preparation.
It does not place an authentication screen or privacy cover over workout
resumption. iOS controls notification and Live Activity availability.

Progress photos use iOS file protection. Device backups can include photos,
training data, profile settings, and cached exercise images. JSON/CSV training
exports exclude photos and optional profile settings. Shared exports are
unencrypted. Clipboard exports expire after five minutes and may be available
through Apple's Universal Clipboard, depending on system settings. Temporary
export files can remain in the app's temporary storage until removed by the
system. Copies shared elsewhere are controlled by you and the recipient.

There is no dedicated erase-all screen in the restored interface. Delete local
sessions/body entries using their lists; manage Health records in Apple Health.
The app cannot erase previous device backups or previously shared exports.

Do not attach personal workouts, photos, exports, identifiers, or Health records
to public issues. Report security concerns through
[GitHub private security reporting](https://github.com/ParhamRahimi/Workout-Plus/security/advisories/new).
See [Support](SUPPORT.md) before sharing diagnostics.
