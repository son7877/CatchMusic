//
//  ContentViewModel.swift
//  CatchMusic
//
//  Created by 안홍범 on 12/29/25.
//

import SwiftUI
import MusicKit

@Observable
class ContentViewModel {
    
    var isPlaying: Bool = false
    var statusMessage: String = "준비됨"
    var currentSong: Song?
    let playlistTitle: String
    
    // 정답 입력 및 결과 관련 State
    var userInput: String = ""
    var gameResult : String? = nil
    var isRoundActive: Bool = false
    
    private let musicService = MusicManager.shared
    private var playlistSongs: [Song]
    
    init(playlistTitle: String = "랜덤 차트", playlistSongs: [Song] = []) {
        self.playlistTitle = playlistTitle
        self.playlistSongs = playlistSongs
    }
        
    /// 앱 시작 시 권한 요청
    func checkAuthorization() async {
        let isAuthorized = await musicService.requestAuthorization()
        self.statusMessage = isAuthorized ? "게임 준비 완료!" : "Apple Music 권한이 필요합니다."
    }
    
    /// 게임 라운드 시작
    func startRound() async {
        guard !isPlaying else { return }
        
        // 1. 상태 초기화
        self.currentSong = nil
        self.userInput = ""
        self.gameResult = nil
        self.isRoundActive = false
        self.statusMessage = "문제 출제 중..."
        
        do {
            // 2. 노래 가져오기
            let selectedSong = try await pickRandomSong()
            guard let song = selectedSong,
                  let previewURL = song.previewAssets?.first?.url else {
                self.statusMessage = "재생 가능한 곡을 찾지 못했습니다."
                return
            }
            
            // 3. 재생 준비 및 UI 업데이트
            self.currentSong = song
            
            await MainActor.run {
                self.isPlaying = true
                self.statusMessage = "🎵 듣고 맞춰보세요! (3초)"
            }
            
            // 4. 오디오 재생 (Service 호출)
            await musicService.playPreview(url: previewURL)
            
            // 5. 재생 종료 처리
            await MainActor.run {
                self.isPlaying = false
                self.isRoundActive = true
                self.statusMessage = "⏹️ 정답은 무엇일까요?"
            }
            
        } catch {
            print("Game Error: \(error)")
            self.statusMessage = "오류 발생: 다시 시도해주세요."
            self.isPlaying = false
        }
    }
    
    func submitAnswer() {
        guard let song = currentSong, isRoundActive else { return }
        
        // 공백 제거 및 모든 문자 소문자 변환
        let normalizedInput = userInput.replacingOccurrences(of: " ", with: "").lowercased()
        let normalizedAnswer = song.title.replacingOccurrences(of: " ", with: "").lowercased()
        
        if normalizedInput == normalizedAnswer {
            // socket 통신으로 정답일때에는 이 문구가 모두에게 보여줘야함
            self.gameResult = "00님이 맞추셨습니다!"
            self.statusMessage = "정답: \(song.title)"
            self.isRoundActive = false
        } else {
            self.gameResult = "❌ 땡! 틀렸습니다."
            self.userInput = ""
        }
    }
    
    // 포기하고 정답을 보고 싶을 때
    func gievUp() {
        guard let song = currentSong else { return }
        self.gameResult = "정답: \(song.title)"
        self.isRoundActive = false
    }
    
    private func pickRandomSong() async throws -> Song? {
        if !playlistSongs.isEmpty {
            let playableSongs = playlistSongs.filter { $0.previewAssets?.first?.url != nil }
            return playableSongs.randomElement()
        }
        return try await musicService.fetchRandomSong()
    }
}
