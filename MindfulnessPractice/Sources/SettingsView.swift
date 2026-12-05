import SwiftUI
import UniformTypeIdentifiers

/// Settings tab: narration voice, background animation, and background music
/// (bundled soundtracks, a song from the Music library, or the user's own files).
struct SettingsView: View {
    @EnvironmentObject private var settings: PracticeSettings
    @State private var showingMusicPicker = false
    @State private var showingFileImporter = false
    @State private var musicHint: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Voice") {
                    Picker("Narration voice", selection: $settings.voiceId) {
                        ForEach(Catalog.voices) { voice in
                            Text(voice.label).tag(voice.id)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section("Background animation") {
                    backdropGrid
                }

                Section {
                    Toggle("Play background music", isOn: $settings.musicEnabled)
                    volumeControl
                } header: {
                    Text("Background music")
                }

                Section {
                    ForEach(Catalog.bundledTracks) { track in
                        trackRow(title: track.title, detail: "Included", icon: "music.note",
                                 choice: .bundled(track.id))
                    }
                    if settings.hasLibrarySong, let title = settings.musicTitle {
                        trackRow(title: title, detail: "Apple Music library", icon: "music.note.house",
                                 choice: .library)
                            .swipeActions {
                                Button("Remove", role: .destructive) { settings.removeLibrarySong() }
                            }
                    }
                    ForEach(settings.importedMusic, id: \.self) { name in
                        trackRow(title: ImportedMusic.title(for: name), detail: "Your file",
                                 icon: "waveform", choice: .file(name))
                    }
                    .onDelete { offsets in
                        offsets.map { settings.importedMusic[$0] }.forEach(settings.deleteImportedMusic)
                    }
                } header: {
                    Text("Soundtrack")
                }

                Section {
                    Button {
                        showingMusicPicker = true
                    } label: {
                        Label("Add from Apple Music", systemImage: "music.note.list")
                    }
                    Button {
                        showingFileImporter = true
                    } label: {
                        Label("Import MP3 or audio file", systemImage: "square.and.arrow.down")
                    }
                } footer: {
                    Text(musicHint ?? """
                    Import MP3, M4A, WAV or AAC files from the Files app — including iCloud Drive, \
                    Google Drive, Dropbox and OneDrive. From Apple Music you can use songs you own \
                    that are downloaded to this iPhone; streaming-only songs are copy-protected and \
                    can’t play inside other apps. Swipe left on your own tracks to remove them.
                    """)
                }
            }
            .navigationTitle("Settings")
            .scrollContentBackground(.hidden)
            .background(Theme.background.ignoresSafeArea())
        }
        .onAppear { settings.refreshImportedMusic() }
        .sheet(isPresented: $showingMusicPicker) {
            MusicPicker { title, persistentID, url in
                if url == nil {
                    musicHint = "“\(title)” is copy-protected or not downloaded, so it can’t play inside this app. Choose a song you own that’s downloaded to this iPhone, or import an MP3."
                } else {
                    musicHint = nil
                    settings.setLibrarySong(title: title, persistentID: persistentID)
                }
            }
            .ignoresSafeArea()
        }
        .fileImporter(isPresented: $showingFileImporter, allowedContentTypes: [.audio],
                      allowsMultipleSelection: true) { result in
            switch result {
            case .success(let urls): musicHint = settings.importMusic(from: urls)
            case .failure(let error): musicHint = error.localizedDescription
            }
        }
    }

    // MARK: - Background animation

    private var backdropGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 12) {
            ForEach(Backdrop.allCases) { backdrop in
                let selected = settings.backdrop == backdrop
                Button {
                    settings.backdropId = backdrop.rawValue
                } label: {
                    VStack(spacing: 6) {
                        BackdropView(style: backdrop)
                            .frame(height: 92)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(selected ? Theme.accent : Color.white.opacity(0.12),
                                                  lineWidth: selected ? 2.5 : 1)
                            )
                        Text(backdrop.title)
                            .font(.caption)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .foregroundStyle(selected ? Theme.ink : Theme.mutedInk)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)   // keeps each tile's tap separate inside the Form row
                .accessibilityLabel(backdrop.title)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.vertical, 6)
    }

    // MARK: - Music

    private func trackRow(title: String, detail: String, icon: String, choice: MusicChoice) -> some View {
        let selected = settings.activeMusicChoice == choice
        return Button {
            musicHint = nil
            settings.select(choice)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundStyle(Theme.accent)
                    .frame(width: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(Theme.mutedInk)
                }
                Spacer()
                if selected {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .foregroundStyle(Theme.accent)
                }
            }
            .contentShape(Rectangle())
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var volumeControl: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "speaker.fill").foregroundStyle(Theme.mutedInk)
                Slider(value: $settings.musicVolume, in: 0...1)
                    .tint(Theme.accent)
                Image(systemName: "speaker.wave.3.fill").foregroundStyle(Theme.mutedInk)
            }
            Text("Volume \(Int(settings.musicVolume * 100))%")
                .font(.caption)
                .foregroundStyle(Theme.mutedInk)
        }
    }
}

#Preview {
    SettingsView().environmentObject(PracticeSettings())
}
