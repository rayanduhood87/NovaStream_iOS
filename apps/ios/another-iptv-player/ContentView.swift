import SwiftUI
import GRDBQuery
import GRDB

struct ContentView: View {
    @Query<PlaylistRequest> private var playlists: [Playlist]?
    
    init() {
        _playlists = Query(PlaylistRequest(), in: \.appDatabase)
    }
    @State private var showingTypePicker = false
    @State private var showingAddXtreamPlaylist = false
    @State private var showingAddM3UPlaylist = false
    @State private var playlistToEdit: Playlist?
    @State private var offsetsToDelete: IndexSet?
    @State private var showingDeleteAlert = false
    @State private var selectedPlaylist: Playlist?
    @State private var hasAttemptedAutoLoad = false
    @State private var showStorageWarning = false
    @Environment(\.appDatabase) private var appDatabase

    private let lastPlaylistKey = "lastPlaylistId"

    var body: some View {
        storageAwareBody
            .onAppear {
                if AppDatabase.isEphemeral || AppDatabase.didResetCorruptStore {
                    showStorageWarning = true
                }
            }
            .alert(
                AppDatabase.isEphemeral ? L("db.error.ephemeral_title") : L("db.error.reset_title"),
                isPresented: $showStorageWarning
            ) {
                Button(L("common.ok"), role: .cancel) {}
            } message: {
                Text(AppDatabase.isEphemeral ? L("db.error.ephemeral_message") : L("db.error.reset_message"))
            }
    }

    private var storageAwareBody: some View {
        ZStack {
            if let playlist = selectedPlaylist {
                Group {
                    if playlist.kind == .m3u {
                        M3UDashboardView(playlist: playlist) {
                            UserDefaults.standard.removeObject(forKey: lastPlaylistKey)
                            withAnimation(.easeInOut(duration: 0.3)) {
                                selectedPlaylist = nil
                            }
                            // Seçiciye dönünce dev katalog kopyalarını bırak.
                            M3UContentStore.shared.unload()
                            EPGStore.shared.setActivePlaylist(nil)
                        }
                    } else {
                        DashboardView(playlist: playlist) {
                            UserDefaults.standard.removeObject(forKey: lastPlaylistKey)
                            withAnimation(.easeInOut(duration: 0.3)) {
                                selectedPlaylist = nil
                            }
                            PlaylistContentStore.shared.unload()
                            EPGStore.shared.setActivePlaylist(nil)
                        }
                    }
                }
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing),
                    removal: .move(edge: .trailing)
                ))

            } else if let playlists = playlists {
                NavigationStack {
                    Group {
                        if playlists.isEmpty {
                            emptyState
                        } else {
                            playlistList
                        }
                    }
                    .navigationTitle(L("playlists.title"))
                    .toolbar {
                        ToolbarItem(placement: .primaryAction) {
                            Button {
                                showingTypePicker = true
                            } label: {
                                Image(systemName: "plus")
                            }
                        }
                    }
                    .sheet(isPresented: $showingTypePicker) {
                        PlaylistTypeSelectionView(
                            onSelectXtream: { showingAddXtreamPlaylist = true },
                            onSelectM3U: { showingAddM3UPlaylist = true }
                        )
                    }
                    .sheet(isPresented: $showingAddXtreamPlaylist) {
                        AddPlaylistView()
                    }
                    .sheet(isPresented: $showingAddM3UPlaylist) {
                        AddM3UPlaylistView()
                    }
                    .sheet(item: $playlistToEdit) { playlist in
                        if playlist.kind == .m3u {
                            AddM3UPlaylistView(editingPlaylist: playlist)
                        } else {
                            AddPlaylistView(editingPlaylist: playlist)
                        }
                    }
                    .alert(L("playlists.delete.title"), isPresented: $showingDeleteAlert) {
                        Button(L("common.delete"), role: .destructive) {
                            if let offsets = offsetsToDelete {
                                performDelete(offsets: offsets)
                            }
                        }
                        Button(L("common.cancel"), role: .cancel) {
                            offsetsToDelete = nil
                        }
                    } message: {
                        Text(L("playlists.delete.message"))
                    }
                }
                .transition(.asymmetric(
                    insertion: .opacity,
                    removal: .opacity
                ))
            } else {
                // Initial check in progress, show system background to prevent flicker
                Color(UIColor.systemBackground)
                    .ignoresSafeArea()
            }
        }
        .onAppear {
            if let playlists = playlists {
                attemptAutoLoad(playlists)
            }
        }
        .onChange(of: playlists) { _, newList in
            if let newList = newList {
                attemptAutoLoad(newList)
            }
        }
    }
    
    private func attemptAutoLoad(_ list: [Playlist]) {
        guard !hasAttemptedAutoLoad else { return }
        
        // If the query has returned (even if empty), we finalize the check
        hasAttemptedAutoLoad = true
        
        if let lastIdString = UserDefaults.standard.string(forKey: lastPlaylistKey),
           let lastId = UUID(uuidString: lastIdString),
           let playlist = list.first(where: { $0.id == lastId }) {
            selectedPlaylist = playlist
        }
    }
    
    private func selectPlaylist(_ playlist: Playlist) {
        withAnimation(.easeInOut(duration: 0.3)) {
            selectedPlaylist = playlist
            UserDefaults.standard.set(playlist.id.uuidString, forKey: lastPlaylistKey)
        }
    }
    
    private var emptyState: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 14) {
                    Image("NovaMark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 92, height: 92)
                        .accessibilityHidden(true)

                    Text("NovaStream")
                        .font(.system(.largeTitle, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)

                    Text(L("novastream.welcome.subtitle"))
                        .font(.subheadline)
                        .foregroundStyle(Color(red: 0.72, green: 0.86, blue: 0.92))
                        .multilineTextAlignment(.center)

                    HStack(spacing: 18) {
                        Image(systemName: "tv")
                        Image(systemName: "film")
                        Image(systemName: "play.rectangle.on.rectangle")
                    }
                    .font(.title2)
                    .foregroundStyle(Color(red: 0.27, green: 0.87, blue: 0.92))
                    .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 36)
                .padding(.horizontal, 20)
                .background {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.03, green: 0.08, blue: 0.17),
                                    Color(red: 0.08, green: 0.20, blue: 0.31)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(spacing: 10) {
                    Text(L("playlists.empty.title"))
                        .font(.title2.weight(.semibold))
                    Text(L("playlists.empty.message"))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                }

                Button {
                    showingTypePicker = true
                } label: {
                    Label(L("playlists.empty.add_button"), systemImage: "plus.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .foregroundStyle(.white)
                        .background(
                            Color(red: 0.02, green: 0.43, blue: 0.55),
                            in: RoundedRectangle(cornerRadius: 16)
                        )
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 24)
            .frame(maxWidth: 520)
            .frame(maxWidth: .infinity)
        }
    }

    private var playlistList: some View {
        List {
            if let playlists = playlists {
                ForEach(playlists) { playlist in
                    Button {
                        selectPlaylist(playlist)
                    } label: {
                        VStack(alignment: .leading, spacing: 5) {
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    HStack(spacing: 8) {
                                        Text(playlist.name)
                                            .font(.headline)
                                        Text(playlist.kind == .m3u ? "M3U" : "Xtream")
                                            .font(.caption2.weight(.semibold))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.accentColor.opacity(0.15))
                                            .foregroundColor(.accentColor)
                                            .cornerRadius(4)
                                    }
                                    Text(playlist.serverURL.isEmpty ? L("playlists.local_file") : playlist.serverURL)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .foregroundColor(.primary)
                    .swipeActions(edge: .leading) {
                        Button {
                            playlistToEdit = playlist
                        } label: {
                            Label(L("common.edit"), systemImage: "pencil")
                        }
                        .tint(.orange)
                    }
                }
                .onDelete(perform: deletePlaylists)
            }
        }
    }
    
    private func deletePlaylists(offsets: IndexSet) {
        offsetsToDelete = offsets
        showingDeleteAlert = true
    }
    
    private func performDelete(offsets: IndexSet) {
        Task {
            do {
                guard let playlists = playlists else { return }
                let idsToDelete = offsets.map { playlists[$0].id }
                _ = try await appDatabase.write { db in
                    try Playlist.deleteAll(db, ids: idsToDelete)
                }
                for id in idsToDelete {
                    HiddenCategoryStore.shared.removeAll(playlistId: id)
                    DownloadManager.shared.cleanupPlaylist(playlistId: id)
                    ImportedSubtitleStore.removeAll(playlistId: id)
                }
            } catch {
                print("Failed to delete playlist: \(error)")
            }
            offsetsToDelete = nil
        }
    }
}

#Preview {
    ContentView()
        .environment(\.appDatabase, .empty())
}
