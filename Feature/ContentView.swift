//
//  ContentView.swift
//  CatchMusic
//
//  Created by 안홍범 on 12/29/25.
//

import SwiftUI
import MusicKit

struct ContentView: View {
    @State private var viewModel = ContentViewModel()
    
    var body: some View {
        VStack(spacing: 30) {
            // 상태 아이콘
            Image(systemName: viewModel.isPlaying ? "speaker.wave.3.fill" : "headphones")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 100, height: 100)
                .foregroundStyle(viewModel.isPlaying ? .pink : .gray)
                .symbolEffect(.bounce, value: viewModel.isPlaying)
            
            // 상태 메시지
            Text(viewModel.statusMessage)
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding()
                .animation(.easeInOut, value: viewModel.statusMessage)
            
            // (개발용) 정답 미리보기
            if let song = viewModel.currentSong, !viewModel.isPlaying {
                VStack(spacing: 5) {
                    Text("정답 (테스트용):")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(song.title)
                        .font(.title3)
                        .bold()
                    Text(song.artistName)
                        .foregroundStyle(.secondary)
                    
                    if let artwork = song.artwork {
                        ArtworkImage(artwork, width: 100)
                            .cornerRadius(8)
                            .padding(.top, 10)
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(12)
            }
            
            Spacer()
            
            // 게임 시작 버튼
            Button {
                Task {
                    await viewModel.startRound()
                }
            } label: {
                HStack {
                    Image(systemName: "play.fill")
                    Text(viewModel.isPlaying ? "재생 중..." : "노래 듣기")
                }
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.isPlaying ? Color.gray : Color.pink)
                .foregroundColor(.white)
                .cornerRadius(15)
            }
            .disabled(viewModel.isPlaying)
        }
        .padding()
        .task {
            await viewModel.checkAuthorization()
        }
    }
}

#Preview {
    ContentView()
}
