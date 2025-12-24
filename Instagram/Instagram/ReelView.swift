import SwiftUI
import AVKit

struct ReelView: View {

    let reel: Reel
    let isActive: Bool
    @ObservedObject var viewModel: ReelsViewModel

    @State private var player: AVPlayer
    @State private var isPausedByUser = false

    init(reel: Reel, isActive: Bool, viewModel: ReelsViewModel) {
        self.reel = reel
        self.isActive = isActive
        self.viewModel = viewModel
        self._player = State(
            initialValue: AVPlayer(url: URL(string: reel.reelVideo)!)
        )
    }

    var body: some View {
        ZStack {

            // 🎥 VIDEO (tap to pause/play)
            Button {
                if player.timeControlStatus == .playing {
                    player.pause()
                    isPausedByUser = true
                } else {
                    player.play()
                    isPausedByUser = false
                }
            } label: {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
            }
            .buttonStyle(.plain)

            // 👤 USER INFO (TOP LEFT)
            VStack {
                HStack {
                    AsyncImage(url: URL(string: reel.userImage)) { img in
                        img.resizable()
                    } placeholder: {
                        Color.gray
                    }
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())

                    Text(reel.userName)
                        .foregroundColor(.white)
                        .bold()

                    Spacer()
                }
                .padding()

                Spacer()
            }

            // ❤️ ACTIONS (RIGHT SIDE)
            VStack(spacing: 20) {

                Button {
                    viewModel.toggleLike(for: reel.id)
                } label: {
                    Image(systemName: reel.likedByUser ? "heart.fill" : "heart")
                        .font(.system(size: 30))
                        .foregroundColor(.red)
                }

                Text("\(reel.likeCount)")
                    .foregroundColor(.white)

                Button {
                    viewModel.toggleMute()
                } label: {
                    Image(systemName: viewModel.isMuted
                          ? "speaker.slash.fill"
                          : "speaker.wave.2.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.white)
                }

            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        // ▶️ AUTOPLAY LOGIC
        .onAppear {
            player.isMuted = viewModel.isMuted
            if isActive && !isPausedByUser {
                player.play()
            }
        }
        .onChange(of: isActive) { active in
            if active {
                player.isMuted = viewModel.isMuted
                if !isPausedByUser {
                    player.play()
                }
            } else {
                player.pause()
            }
        }
        .onChange(of: viewModel.isMuted) { muted in
            player.isMuted = muted
        }
        .onDisappear {
            player.pause()
        }
    }
}
