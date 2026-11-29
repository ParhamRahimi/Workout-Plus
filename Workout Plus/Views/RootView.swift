// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
// Copyright (c) 2026 Parham Rahimi
// See LICENSE and NOTICE for license terms and required attribution.

import SwiftUI
import SwiftData
import LocalAuthentication

struct RootView: View {
    @State private var engine = WorkoutEngine()
    @State private var planStore = PlanStore()
    @State private var settings = AppSettings()

    @AppStorage("hasCompletedWelcome") private var hasCompletedWelcome = false
    @State private var isLocked = true
    @State private var unlocking = false
    @State private var pending: WorkoutSnapshot?
    @State private var showResume = false
    @State private var storeWarning: String?
    @State private var expiryDismissed = false
    @State private var expiryDrag: CGFloat = 0
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var context

    var body: some View {
        TabView {
            Tab("Workouts", systemImage: "dumbbell.fill") { HomeView() }
            Tab("History", systemImage: "clock.arrow.circlepath") { HistoryView() }
            Tab("Progress", systemImage: "chart.xyaxis.line") { ReportsView() }
            Tab("Body", systemImage: "figure.stand") { BodyView() }
        }
        .environment(engine)
        .environment(planStore)
        .environment(settings)
        .background(PrivacyWindowCover(isVisible: scenePhase == .active && settings.appLockEnabled && isLocked,
            canUnlock: scenePhase == .active && settings.appLockEnabled && isLocked,
            onUnlock: { Task { await unlock() } }).frame(width: 0, height: 0))
        .onChange(of: settings.appLockEnabled) { isLocked = false }
        .onChange(of: settings.showWorkoutDetails) {
            if settings.showWorkoutDetails {
                if engine.isActive { LiveWorkoutActivity.start(engine: engine) }
            } else { LiveWorkoutActivity.end() }
            if engine.restAlertsEnabled, let end = engine.restEndsAt {
                RestAlerts.schedule(at: end, exercise: engine.restingFor)
            }
            republish()
        }
        .safeAreaInset(edge: .top) {
            VStack(spacing: 8) {
                expiryBanner
                warningBanner
            }
        }
        .onChange(of: settings.restAlertsEnabled, initial: true) {
            engine.restAlertsEnabled = settings.restAlertsEnabled
        }
        // A sideloaded build is reinstalled every week and a reinstall wipes
        // pending notifications, so the warnings are put back on every launch.
        .onChange(of: settings.expiryAlertsEnabled, initial: true) {
            Task { await BuildExpiry.scheduleAlerts(enabled: settings.expiryAlertsEnabled) }
        }
        // One place that keeps the Home Screen widget honest, rather than a
        // publish call sprinkled through every view that changes something.
        .onChange(of: scenePhase) {
            if scenePhase == .background { isLocked = true }
            if scenePhase == .active, settings.appLockEnabled, isLocked { Task { await unlock() } }
            republish()
            // The banner escalates as the deadline closes, so a dismissal that
            // was valid when you put the phone down may not be any more.
            refreshExpiryDismissal()
        }
        .onReceive(NotificationCenter.default.publisher(for: .workoutDataErased)) { _ in
            engine = WorkoutEngine(); planStore = PlanStore(); settings = AppSettings()
            pending = nil; showResume = false
        }
        .onChange(of: engine.workout?.id) { republish() }
        .onChange(of: engine.restEndsAt) { republish() }
        .onChange(of: engine.progressText) { republish() }
        .onChange(of: planStore.activePlanID) { republish() }
        .task {
            ExportService.cleanup()
            if settings.appLockEnabled { await unlock() }
            storeWarning = planStore.loadFailed ? planStore.lastSaveError : PersistenceSetup.failureMessage
            refreshExpiryDismissal()
            republish()
            if !engine.isActive, let snap = engine.pendingSnapshot() {
                pending = snap
                showResume = true
            } else if !engine.isActive {
                // No workout to resume — any Live Activity still running for
                // this app is a leftover from a previous process and nothing
                // else will ever end it.
                LiveWorkoutActivity.adoptOrEndOrphans(activeWorkout: nil)
            }
        }
        .alert("Unfinished workout", isPresented: $showResume, presenting: pending) { snap in
            Button("Resume") {
                engine.resume(snap, fallbackPlanID: planStore.activePlanID)
                pending = nil
            }
            Button("Discard", role: .destructive) {
                engine.clearSnapshot()
                LiveWorkoutActivity.adoptOrEndOrphans(activeWorkout: nil)
                pending = nil
            }
        } message: { snap in
            Text("\(snap.workout.name) from \(snap.startDate.formatted(date: .abbreviated, time: .shortened)) — \(snap.logged.count) exercise(s) logged.")
        }
        .fullScreenCover(isPresented: Binding(get: { !hasCompletedWelcome && (!settings.appLockEnabled || !isLocked) }, set: { _ in })) {
            WelcomeView { hasCompletedWelcome = true }
        }
    }

    @MainActor private func unlock() async {
        guard !unlocking else { return }
        unlocking = true
        defer { unlocking = false }
        if (try? await LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "View private workout data")) == true { isLocked = false }
    }

    private func republish() {
        WidgetBridge.publish(planStore: planStore, engine: engine, context: context)
    }

    /// The 7-day free-account signature expires without any warning from iOS:
    /// the app simply stops launching. Two days out, that stops being trivia
    /// and becomes something to act on before the next gym trip, so it gets
    /// said on screen as well as in a notification.
    ///
    /// It is dismissible — tap the cross or flick it sideways — because it sits
    /// over the tab content, and a warning you can't get rid of while you are
    /// mid-set is a warning you start resenting. The 6-hour notification is the
    /// part that has to be unmissable; this is only a reminder.
    @ViewBuilder
    private var expiryBanner: some View {
        if let profile = BuildExpiry.profile,
           BuildExpiry.bannerLevel(for: profile) <= 2,
           !expiryDismissed {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "hourglass.bottomhalf.filled")
                    .foregroundStyle(.white)
                VStack(alignment: .leading, spacing: 2) {
                    Text(profile.hasExpired
                         ? "This build has expired"
                         : "This build expires \(profile.expiryText)")
                        .font(.caption.bold())
                        .foregroundStyle(.white)
                    Text("Renew the signing profile, then build and run on your iPhone from Xcode.")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.85))
                }
                Spacer(minLength: 0)
                Button { dismissExpiryBanner(profile) } label: {
                    Image(systemName: "xmark").font(.caption.bold()).foregroundStyle(.white)
                }
                // The whole banner is draggable, so the cross needs a hit area
                // the drag gesture can't swallow.
                .buttonStyle(.plain)
                .contentShape(.rect)
            }
            .padding(12)
            .background(BuildExpiry.bannerLevel(for: profile) <= 1 ? .red : Color.orange,
                        in: .rect(cornerRadius: 12))
            .padding(.horizontal, 12)
            .offset(x: expiryDrag)
            .opacity(1 - min(abs(expiryDrag) / 180, 0.85))
            .gesture(
                DragGesture(minimumDistance: 12)
                    .onChanged { expiryDrag = $0.translation.width }
                    .onEnded { value in
                        if abs(value.translation.width) > 70 {
                            withAnimation(.easeOut(duration: 0.18)) {
                                expiryDrag = value.translation.width > 0 ? 500 : -500
                            }
                            dismissExpiryBanner(profile)
                        } else {
                            withAnimation(.spring(duration: 0.25)) { expiryDrag = 0 }
                        }
                    }
            )
            .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    private func dismissExpiryBanner(_ profile: BuildExpiry.Profile) {
        BuildExpiry.dismissBanner(for: profile)
        withAnimation(.easeOut(duration: 0.2)) { expiryDismissed = true }
        expiryDrag = 0
    }

    private func refreshExpiryDismissal() {
        guard let profile = BuildExpiry.profile else { return }
        expiryDismissed = BuildExpiry.bannerIsDismissed(for: profile)
        expiryDrag = 0
    }

    /// A store that failed to open used to be a crash. Now it's a thing you can
    /// read, because the difference between "the app is broken" and "don't log
    /// anything until you've restarted" matters a lot mid-session.
    @ViewBuilder
    private var warningBanner: some View {
        if let storeWarning {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.white)
                Text(storeWarning)
                    .font(.caption)
                    .foregroundStyle(.white)
                Spacer(minLength: 0)
                Button { self.storeWarning = nil } label: {
                    Image(systemName: "xmark").font(.caption.bold()).foregroundStyle(.white)
                }
            }
            .padding(12)
            .background(.red, in: .rect(cornerRadius: 12))
            .padding(.horizontal, 12)
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [WorkoutSession.self, SetEntry.self, BodyStat.self], inMemory: true)
        .environment(WorkoutEngine())
        .environment(PlanStore())
        .environment(AppSettings())
}
