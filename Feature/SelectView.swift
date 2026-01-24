//
//  SelectView.swift
//  CatchMusic
//
//  Created by 안홍범 on 1/24/26.
//

import SwiftUI
import MusicKit

// 연도별 국내 곡 선택
struct SelectView: View {
    @State private var model = SelectViewModel()

    var body: some View {
        NavigationStack {
            List {
                Section("연도 선택") {
                    ForEach(model.yearRanges) { range in
                        Button {
                            model.select(range)
                            Task {
                                await model.loadPlaylist()
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Text(range.name)
                                Spacer()
                                if model.selectedYearRange == range {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tint)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                Section("플레이리스트") {
                    if model.isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                    } else if let errorMessage = model.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                    } else if model.playlistSongs.isEmpty {
                        Text("연도 구간을 선택하면 국내 곡을 불러옵니다.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(model.playlistSongs, id: \.id) { song in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(song.title)
                                    .font(.headline)
                                Text(song.artistName)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                
                if !model.playlistSongs.isEmpty {
                    Section {
                        NavigationLink {
                            ContentView(
                                viewModel: ContentViewModel(
                                    playlistTitle: model.selectedYearRange?.name ?? "선택한 플레이리스트",
                                    playlistSongs: model.playlistSongs
                                )
                            )
                        } label: {
                            Text("게임 시작")
                                .font(.headline)
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                }
            }
            .navigationTitle("연도별 국내 노래")
        }
    }
}
