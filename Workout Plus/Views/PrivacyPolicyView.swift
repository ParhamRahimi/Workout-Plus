// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
// Copyright (c) 2026 Parham Rahimi
// See LICENSE and NOTICE for license terms and required attribution.

import SwiftUI

struct PrivacyPolicyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Privacy policy").font(.title.bold())
                Text("Effective 29 November 2026")
                Text("Your workout logs, body measurements, notes, optional profile, and progress photos are stored in the app's local container. Workout Plus has no account system, analytics SDK, advertising SDK, or app-operated server receiving these records.")
                Text("Apple Health is optional. Connecting can request access to bodyweight, workouts, and active energy. The app reads bodyweight and its synced samples to support syncing and deletion. It writes workouts/bodyweight only when enabled. Estimated calorie writing is off by default and is not a validated measurement. Access can be changed in the Health app.")
                Text("Exercise images download automatically from HTTPS hosts in your plans. Hosts receive ordinary request metadata; workout records and progress photos are not uploaded. The 100 MB cache is included in device backups.")
                Text("Progress photos use protected local storage at original JPEG resolution. Device backups may include photos, logs, and optional profile settings. JSON/CSV exports exclude photos and profile settings. Shared exports are unencrypted.")
                Text("Clipboard exports expire after five minutes and may use Universal Clipboard. Temporary export files are cleaned when closing Export or on app launch. Previously shared copies cannot be recalled.")
                Text("Settings provides confirmed local-data and linked-Health deletion choices. Local log edits do not rewrite previously synced Health workouts.")
                Text("Workout details in widgets and Live Activities are off by default. Optional device authentication is off by default and gates only the active app when enabled; there is no general inactive-window privacy cover.")
                Link("GitHub privacy policy", destination: URL(string: "https://docs.github.com/en/site-policy/privacy-policies/github-general-privacy-statement")!)
                Link("Contact / report a privacy concern", destination: URL(string: "https://github.com/ParhamRahimi/Workout-Plus/security/advisories/new")!)
                Text("Do not attach personal workouts, photos, exports, or Health records to public issues. This policy must be reviewed before a release changes data handling.").font(.footnote)
            }.padding()
        }.navigationTitle("Privacy").navigationBarTitleDisplayMode(.inline)
    }
}
