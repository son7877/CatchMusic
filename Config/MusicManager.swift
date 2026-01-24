//
//  MusicManager.swift
//  CatchMusic
//
//  Created by 안홍범 on 12/29/25.
//

import MusicKit
import AVFoundation

class MusicManager {
    static let shared = MusicManager() 
    private var audioPlayer: AVPlayer?

    /// 1. 권한 요청
    func requestAuthorization() async -> Bool {
        let status = await MusicAuthorization.request()
        return status == .authorized
    }
    
    /// 2. 차트에서 랜덤 곡 가져오기 (데이터만 반환)
    func fetchRandomSong() async throws -> Song? {
        let request = MusicCatalogChartsRequest(genre: nil, types: [Song.self])
        let response = try await request.response()
        
        guard let chart = response.songCharts.first else { return nil }
        
        // 미리듣기(previewAssets)가 있는 곡만 필터링
        let playableSongs = chart.items.filter { $0.previewAssets?.first != nil }
        return playableSongs.randomElement()
    }
    
    /// 3. 미리듣기 재생 (3초 후 자동 정지)
    func playPreview(url: URL, duration: TimeInterval = 5.0) async {
        let playerItem = AVPlayerItem(url: url)
        
        if self.audioPlayer == nil {
            self.audioPlayer = AVPlayer(playerItem: playerItem)
        } else {
            self.audioPlayer?.replaceCurrentItem(with: playerItem)
        }
        
        self.audioPlayer?.play()
        
        // 지정된 시간만큼 대기 (비동기)
        try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
        
        self.audioPlayer?.pause()
        self.audioPlayer?.replaceCurrentItem(with: nil)
    }
}
