//
//  SelectViewModel.swift
//  CatchMusic
//
//  Created by 안홍범 on 1/24/26.
//

import SwiftUI
import MusicKit

@Observable
class SelectViewModel {
    struct YearRange: Identifiable, Hashable {
        let id: String
        let name: String
        let startYear: Int
        let endYear: Int
    }

    var yearRanges: [YearRange] = [
        YearRange(id: "2010-2012", name: "2010 ~ 2012", startYear: 2010, endYear: 2012),
        YearRange(id: "2012-2014", name: "2012 ~ 2014", startYear: 2012, endYear: 2014),
        YearRange(id: "2014-2016", name: "2014 ~ 2016", startYear: 2014, endYear: 2016),
        YearRange(id: "2016-2018", name: "2016 ~ 2018", startYear: 2016, endYear: 2018),
        YearRange(id: "2018-2020", name: "2018 ~ 2020", startYear: 2018, endYear: 2020),
        YearRange(id: "2020-2022", name: "2020 ~ 2022", startYear: 2020, endYear: 2022),
        YearRange(id: "2022-2024", name: "2022 ~ 2024", startYear: 2022, endYear: 2024)
    ]

    var selectedYearRange: YearRange?
    var playlistSongs: [Song] = []
    var isLoading = false
    var errorMessage: String?

    func select(_ range: YearRange) {
        selectedYearRange = range
    }

    func loadPlaylist() async {
        guard let selectedYearRange else {
            errorMessage = "연도 구간을 먼저 선택해 주세요."
            return
        }

        isLoading = true
        errorMessage = nil
        playlistSongs = []

        let authorized = await MusicManager.shared.requestAuthorization()
        guard authorized else {
            isLoading = false
            errorMessage = "Apple Music 권한이 필요합니다."
            return
        }

        do {
            let request = MusicCatalogChartsRequest(types: [Song.self])

            let response = try await request.response()
            if let chart = response.songCharts.first {
                let filteredSongs = chart.items.filter { song in
                    guard let releaseDate = song.releaseDate else { return false }
                    let year = Calendar.current.component(.year, from: releaseDate)
                    return year >= selectedYearRange.startYear && year <= selectedYearRange.endYear
                }
                playlistSongs = Array(filteredSongs.prefix(100))

                if playlistSongs.isEmpty {
                    errorMessage = "해당 연도 구간에 맞는 곡을 찾지 못했습니다."
                }
            } else {
                errorMessage = "차트를 찾지 못했습니다."
            }
        } catch {
            errorMessage = "차트 불러오기 실패: \(error.localizedDescription)"
        }

        isLoading = false
    }
}
