import Foundation
import Alamofire
internal import CoreData
import Combine


class ReelsViewModel: ObservableObject {

    @Published var reels: [Reel] = []
    @Published var isOffline = false
    @Published var isMuted: Bool = true
    private let likeURL = "https://dfbf9976-22e3-4bb2-ae02-286dfd0d7c42.mock.pstmn.io/user/like"
    private let dislikeURL = "https://dfbf9976-22e3-4bb2-ae02-286dfd0d7c42.mock.pstmn.io/user/dislike"
    
    
    
    


    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }
    
    private func clearReelsFromDB() {
        let request: NSFetchRequest<ReelEntity> = ReelEntity.fetchRequest()

        do {
            let entities = try context.fetch(request)
            entities.forEach { context.delete($0) }
            try context.save()
        } catch {
            print("Failed to clear reels:", error.localizedDescription)
        }
    }
    private func updateLikeInDB(
        reelId: String,
        likedByUser: Bool,
        likeCount: Int
    ) {
        let request: NSFetchRequest<ReelEntity> = ReelEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", reelId)

        do {
            if let entity = try context.fetch(request).first {
                entity.likedByUser = likedByUser
                entity.likeCount = Int64(likeCount)
                try context.save()
            }
        } catch {
            print("Failed to update reel like:", error.localizedDescription)
        }
    }

    
    
    private func revertLike(at index: Int) {
        reels[index].likedByUser.toggle()
        reels[index].likeCount += reels[index].likedByUser ? 1 : -1

        updateLikeInDB(
            reelId: reels[index].id,
            likedByUser: reels[index].likedByUser,
            likeCount: reels[index].likeCount
        )
    }
    
    

    
    
    func toggleLike(for reelId: String) {
        guard let index = reels.firstIndex(where: { $0.id == reelId }) else { return }

        let wasLiked = reels[index].likedByUser

    
        reels[index].likedByUser.toggle()
        reels[index].likeCount += wasLiked ? -1 : 1

        
        updateLikeInDB(
            reelId: reelId,
            likedByUser: reels[index].likedByUser,
            likeCount: reels[index].likeCount
        )

        if wasLiked {
            dislikeReel(reelId: reelId, index: index)
        } else {
            likeReel(reelId: reelId, index: index)
        }
    }
    
    private func likeReel(reelId: String, index: Int) {
        AF.request(likeURL, method: .post, parameters: ["reel_id": reelId])
            .validate()
            .response { response in
                if response.error != nil {
                    self.revertLike(at: index)
                }
            }
    }

    
    private func dislikeReel(reelId: String, index: Int) {
        AF.request(dislikeURL, method: .delete, parameters: ["reel_id": reelId])
            .validate()
            .response { response in
                if response.error != nil {
                    self.revertLike(at: index)
                }
            }
    }

    
    
    
    
    func toggleMute() {
        isMuted.toggle()
    }

    private func saveReelsToDB(_ reels: [Reel]) {
        clearReelsFromDB()

        for reel in reels {
            let entity = ReelEntity(context: context)
            entity.id = reel.id
            entity.userName = reel.userName
            entity.userImage = reel.userImage
            entity.reelVideo = reel.reelVideo
            entity.likeCount = Int64(reel.likeCount)
            entity.likedByUser = reel.likedByUser
        }

        do {
            try context.save()
        } catch {
            print("Failed to save reels:", error.localizedDescription)
        }
    }

    private func loadReelsFromDB() {
        let request: NSFetchRequest<ReelEntity> = ReelEntity.fetchRequest()

        do {
            let entities = try context.fetch(request)
            self.reels = entities.map {
                Reel(
                    id: $0.id!,
                    userName: $0.userName!,
                    userImage: $0.userImage!,
                    reelVideo: $0.reelVideo!,
                    likeCount: Int($0.likeCount),
                    likedByUser: $0.likedByUser
                )
            }
        } catch {
            print("Failed to load reels from DB")
        }
    }
    
    func toggleLike(at index: Int) {
        reels[index].likedByUser.toggle()
        reels[index].likeCount += reels[index].likedByUser ? 1 : -1

        saveReelsToDB(reels)
    }


    
    func fetchReels() {
        let url = "https://dfbf9976-22e3-4bb2-ae02-286dfd0d7c42.mock.pstmn.io/user/reels"

        AF.request(url)
            .responseData { response in
                switch response.result {

                case .success(let data):
                    do {
                        let decoded = try JSONDecoder().decode(ReelResponse.self, from: data)
                        DispatchQueue.main.async {
                            self.isOffline = false
                            self.reels = decoded.reels
                            self.saveReelsToDB(decoded.reels)
                        }
                    } catch {
                        print("Decode error:", error)
                    }

                case .failure:
                    DispatchQueue.main.async {
                        self.isOffline = true
                        self.loadReelsFromDB()
                    }
                }
            }
    }

    
    
}
