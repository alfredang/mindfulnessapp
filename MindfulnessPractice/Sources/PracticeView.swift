import SwiftUI

struct PracticeView: View {
    @EnvironmentObject private var settings: PracticeSettings
    @StateObject private var viewModel = PracticePlayerViewModel()
    @State private var scrubValue: Double = 0
    @State private var isScrubbing = false

    private var session: MeditationSession { settings.session }

    var body: some View {
        NavigationStack {
            ZStack {
                BackdropView(style: settings.backdrop)
                    .id(settings.backdrop)
                    .transition(.opacity)
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    header
                    Spacer(minLength: 0)
                    controls
                        .padding(.horizontal, 22)
                        .padding(.top, 18)
                        .padding(.bottom, 18)
                        .background(
                            LinearGradient(colors: [.clear, Theme.auraBottom.opacity(0.85)],
                                           startPoint: .top, endPoint: .bottom)
                                .ignoresSafeArea(edges: .bottom)
                        )
                }
            }
            .animation(.easeInOut(duration: 0.8), value: settings.backdrop)
            .toolbar { topNav }
            .toolbarBackground(.hidden, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear { settings.refreshImportedMusic(); reloadAudio() }
        .onChange(of: settings.sessionId) { _, _ in reloadAudio() }
        .onChange(of: settings.voiceId) { _, _ in reloadAudio() }
        .onChange(of: settings.sessionLength) { _, new in viewModel.setPreferredLength(new) }
        .onChange(of: settings.musicEnabled) { _, _ in applyMusic() }
        .onChange(of: settings.musicOnly) { _, _ in applyMusic() }
        .onChange(of: settings.musicChoiceKey) { _, _ in applyMusic() }
        .onChange(of: settings.musicPersistentID) { _, _ in applyMusic() }
        .onChange(of: settings.importedMusic) { _, _ in applyMusic() }
        .onChange(of: settings.musicVolume) { _, new in viewModel.setMusicVolume(new) }
        .onChange(of: viewModel.currentTime) { _, newValue in
            guard !isScrubbing else { return }
            scrubValue = newValue
        }
    }

    // MARK: - Top navigation (session • length • backdrop • music toggle)

    @ToolbarContentBuilder
    private var topNav: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Menu {
                Picker("Session", selection: $settings.sessionId) {
                    ForEach(Catalog.sessions) { s in
                        Text("\(s.title) · \(s.subtitle)").tag(s.id)
                    }
                }
            } label: {
                Label(session.title, systemImage: "square.stack.3d.up.fill")
                    .font(.system(.subheadline, design: .rounded))
                    .lineLimit(1)
            }
            .tint(Theme.ink)
        }

        ToolbarItemGroup(placement: .topBarTrailing) {
            lengthControl
            Menu {
                Picker("Background", selection: $settings.backdropId) {
                    ForEach(Backdrop.allCases) { b in
                        Label(b.title, systemImage: b.icon).tag(b.rawValue)
                    }
                }
            } label: {
                Image(systemName: "sparkles")
            }
            .tint(Theme.ink)
            .accessibilityLabel("Background animation")
            // Music only: silences the narration and plays just the soundtrack.
            Button {
                settings.musicOnly.toggle()
            } label: {
                Image(systemName: "music.note")
                    .symbolEffect(.bounce, value: settings.musicOnly)
            }
            .tint(settings.musicOnly ? Theme.accent : Theme.mutedInk)
            .accessibilityLabel("Music only")
            .accessibilityValue(settings.musicOnly ? "On, narration off" : "Off")
        }
    }

    @ViewBuilder
    private var lengthControl: some View {
        if case .flexible(let options) = session.lengthMode {
            Menu {
                Picker("Length", selection: $settings.sessionLength) {
                    ForEach(options, id: \.self) { opt in
                        Text("\(Int(opt / 60)) min").tag(opt)
                    }
                }
            } label: {
                Label("\(Int(viewModel.sessionLength / 60)) min", systemImage: "timer")
                    .font(.system(.subheadline, design: .rounded))
            }
            .tint(Theme.ink)
        } else {
            Label("\(Int((viewModel.sessionLength / 60).rounded())) min", systemImage: "timer")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Theme.mutedInk)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(session.title)
                .font(.system(size: 33, weight: .regular, design: .rounded))
                .lineLimit(2)
                .minimumScaleFactor(0.76)
                .foregroundStyle(Theme.ink)
            Text(session.subtitle)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(Theme.mutedInk)
            if settings.musicOnly {
                Label("Music only · narration off", systemImage: "music.note")
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(Theme.accent)
                    .padding(.top, 4)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: settings.musicOnly)
        .shadow(color: .black.opacity(0.35), radius: 10, y: 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 22)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    // MARK: - Transport

    private var controls: some View {
        VStack(spacing: 18) {
            if viewModel.audioMissing {
                Text("This voice isn’t available for this session yet.")
                    .font(.footnote)
                    .foregroundStyle(Theme.mutedInk)
                    .multilineTextAlignment(.center)
            }
            if settings.musicEnabled || settings.musicOnly, let musicError = viewModel.musicError {
                Text(musicError)
                    .font(.footnote)
                    .foregroundStyle(Theme.mutedInk)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 14) {
                Text(timeString(viewModel.currentTime))
                    .font(.system(.headline, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .frame(width: 58, alignment: .leading)

                Slider(value: $scrubValue, in: 0...max(viewModel.sessionLength, 1),
                       onEditingChanged: { editing in
                           isScrubbing = editing
                           if !editing { viewModel.seek(to: scrubValue) }
                       })
                    .tint(Theme.progress)

                Text("-\(timeString(max(viewModel.sessionLength - viewModel.currentTime, 0)))")
                    .font(.system(.headline, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                    .frame(width: 68, alignment: .trailing)
            }

            // Start turns into Stop once a session is running; Stop resets it to Start.
            // Pause / Resume only applies while a session is running.
            HStack(spacing: 44) {
                if viewModel.isSessionActive {
                    controlButton(title: "Stop", systemImage: "stop.fill", prominent: true) { viewModel.stop() }
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                } else {
                    controlButton(title: "Start", systemImage: "play.fill", prominent: true) { viewModel.start() }
                        .disabled(viewModel.audioMissing)
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                }
                controlButton(title: viewModel.isPlaying || !viewModel.isSessionActive ? "Pause" : "Resume",
                              systemImage: viewModel.isPlaying || !viewModel.isSessionActive ? "pause.fill" : "play.fill") {
                    viewModel.isPlaying ? viewModel.pause() : viewModel.start()
                }
                .disabled(!viewModel.isSessionActive)
                .opacity(viewModel.isSessionActive ? 1 : 0.4)
            }
            .animation(.spring(duration: 0.3), value: viewModel.isSessionActive)
        }
    }

    // MARK: - Wiring

    private func reloadAudio() {
        viewModel.load(session: settings.session, voice: settings.voice,
                       preferredLength: settings.sessionLength)
        applyMusic()
    }

    private func applyMusic() {
        // Music only always plays the soundtrack, even if background music is off in Settings.
        let musicOn = settings.musicEnabled || settings.musicOnly
        viewModel.setMusicOnly(settings.musicOnly)
        viewModel.applyMusic(enabled: musicOn, volume: settings.musicVolume,
                             music: musicOn ? settings.resolvedMusic() : nil)
    }

    private func controlButton(title: String, systemImage: String, prominent: Bool = false,
                               action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 7) {
                Image(systemName: systemImage)
                    .font(.system(size: prominent ? 32 : 28, weight: .semibold))
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: prominent ? 72 : 62, height: prominent ? 72 : 62)
                    .background(prominent ? Theme.surfaceStrong : Theme.surface, in: Circle())
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
                Text(title)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Theme.mutedInk)
            }
            .frame(minWidth: 76)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Theme.control)
        .accessibilityLabel(title)
    }

    private func timeString(_ seconds: Double) -> String {
        let total = max(Int(seconds.rounded(.down)), 0)
        return "\(total / 60):" + String(format: "%02d", total % 60)
    }
}

#Preview {
    PracticeView().environmentObject(PracticeSettings())
}
