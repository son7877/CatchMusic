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
    
    private let musicService = MusicManager()
        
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
        self.statusMessage = "문제 출제 중..."
        
        do {
            // 2. 노래 가져오기
            guard let song = try await musicService.fetchRandomSong(),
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
                self.statusMessage = "⏹️ 정답은 무엇일까요?"
            }
            
        } catch {
            print("Game Error: \(error)")
            self.statusMessage = "오류 발생: 다시 시도해주세요."
            self.isPlaying = false
        }
    }
}
