//
//  ContentView.swift
//  CatchMusic
//
//  Created by 안홍범 on 12/29/25.
//

import SwiftUI
import MusicKit

struct ContentView: View {
    @State private var viewModel: ContentViewModel
    
    @FocusState private var isFocused: Bool 
    
    init(viewModel: ContentViewModel = ContentViewModel()) {
        _viewModel = State(initialValue: viewModel)
    }
    
    var body: some View {
        VStack(spacing: 20) {
            // 상태 아이콘
            ZStack {
                Circle()
                    .fill(viewModel.isPlaying ? Color.pink.opacity(0.2) : Color.gray.opacity(0.1))
                    .frame(width: 150, height: 150)
                
                Image(systemName: viewModel.isPlaying ? "speaker.wave.3.fill" : "headphones")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 80, height: 80)
                    .foregroundStyle(viewModel.isPlaying ? .pink : .gray)
                    .symbolEffect(.bounce, value: viewModel.isPlaying)
            }
            .padding(.top, 40)
            
            // 상태 메시지
            Text(viewModel.statusMessage)
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding()
                .animation(.easeInOut, value: viewModel.statusMessage)
            
            Text(viewModel.playlistTitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            // 정답 입력란
            if viewModel.isRoundActive {
                HStack {
                    TextField("정답을 입력하세요 (띄어쓰기 무관)", text: $viewModel.userInput)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled() // 자동수정 끄기
                        .textInputAutocapitalization(.never) // 자동 대문자 끄기
                        .focused($isFocused)
                        .onSubmit {
                            viewModel.submitAnswer() // 엔터 키 누르면 제출
                            
                            if viewModel.isRoundActive {
                                isFocused = true
                            }
                        }
                    
                    Button {
                        viewModel.submitAnswer()
                    } label: {
                        Text("확인")
                            .fontWeight(.bold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                }
                .padding(.horizontal)
                .transition(.scale.combined(with: .opacity))
                .onAppear {
                    isFocused = true
                }
            }
            
            if let result = viewModel.gameResult {
                Text(result)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(result.contains("정답") ? .green : .red)
                    .padding(.top, 10)
                    .transition(.slide)
                    
            }
            
            Spacer()
            
            if !viewModel.isPlaying && !viewModel.isRoundActive {
                Button {
                    Task {
                        await viewModel.startRound()
                    }
                } label: {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("새 문제 출제 (Play)")
                    }
                    .font(.title2)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.pink)
                    .foregroundColor(.white)
                    .cornerRadius(15)
                }
                .padding(.bottom, 20)
            } else if viewModel.isRoundActive {
                Button {
                    viewModel.gievUp()
                } label: {
                    Text("모르겠어요 (다음 문제)")
                        .foregroundStyle(.secondary)
                }
                .padding(.bottom, 20)
            }
        }
        .padding()
        .animation(.default, value: viewModel.isRoundActive)
        .task {
            await viewModel.checkAuthorization()
        }
    }
}

#Preview {
    ContentView()
}
