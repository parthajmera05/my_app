import Foundation
import Alamofire
import Combine
internal import CoreData


class FeedViewModel: ObservableObject {

    @Published var posts: [Post] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isOffline: Bool = false

    private let context: NSManagedObjectContext
    
    
    init(context: NSManagedObjectContext){
        self.context = context
    }
    
    
    private func likePost(postId: String, index: Int) {
        let url = "https://dfbf9976-22e3-4bb2-ae02-286dfd0d7c42.mock.pstmn.io/user/like"

        AF.request(url, method: .post, parameters: ["post_id": postId])
            .validate()
            .response { response in
                if response.error != nil {
                    self.revertLike(at: index)
                    self.errorMessage = "Failed to like post"
                }
            }
    }

    
    private func dislikePost(postId: String, index: Int) {
        let url = "https://dfbf9976-22e3-4bb2-ae02-286dfd0d7c42.mock.pstmn.io/user/dislike"

        AF.request(url, method: .delete, parameters: ["post_id": postId])
            .validate()
            .response { response in
                if response.error != nil {
                    self.revertLike(at: index)
                    self.errorMessage = "Failed to dislike post"
                }
            }
    }
    
    
    private func clearPostsFromDB() {
        let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()

        do {
            let entities = try context.fetch(request)
            entities.forEach { context.delete($0) }
            try context.save()
            print("All posts deleted from Core Data")
        } catch {
            print("Failed to delete posts:", error.localizedDescription)
        }
    }

    
    
    
    private func savePostsToDB(_ posts: [Post]) {
        
        clearPostsFromDB()
        
        for post in posts {
                let entity = PostEntity(context: context)
                entity.id = post.id
                entity.userName = post.userName
                entity.userImage = post.userImage
                entity.postImage = post.postImage
                entity.likeCount = Int64(post.likeCount)
                entity.likedByUser = post.likedByUser
        }

        do {
            try context.save()
            print("Posts saved")
        } catch {
            print("Failed to save posts:", error.localizedDescription)
        }
    }
    
    private func loadPostsFromDB() {
        let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()

        do {
            let entities = try context.fetch(request)

            let posts = entities.map { entity in
                Post(
                    id: entity.id!,
                    userName: entity.userName!,
                    userImage: entity.userImage!,
                    postImage: entity.postImage!,
                    likeCount: Int(entity.likeCount),
                    likedByUser: entity.likedByUser
                )
            }

            DispatchQueue.main.async {
                self.posts = posts
            }

            print("Loaded posts from Core Data")

        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Failed to load offline data"
            }
        }
    }



    func fetchFeed() {
        isLoading = true
        errorMessage = nil
        isOffline = false

        let url = "https://dfbf9976-22e3-4bb2-ae02-286dfd0d7c42.mock.pstmn.io/user/feed"

        AF.request(url)
            .responseData { response in

                DispatchQueue.main.async {
                    self.isLoading = false
                }

                switch response.result {

                case .success(let data):
                    do {
                        let decoded = try JSONDecoder().decode(FeedResponse.self, from: data)

                        DispatchQueue.main.async {
                            self.posts = decoded.feed
                            self.savePostsToDB(decoded.feed)
                            self.isOffline = false
                            self.errorMessage = nil
                        }

                    } catch {
                        DispatchQueue.main.async {
                            self.errorMessage = "Failed to decode data"
                        }
                    }

                case .failure:
                    DispatchQueue.main.async {
                        self.isOffline = true
                        self.loadPostsFromDB()

                        if self.posts.isEmpty {
                            self.errorMessage = "You're offline. No saved posts available."
                        } else {
                            self.errorMessage = nil
                        }
                    }
                }
            }
    }

    
    private func updateLikeInDB(postId: String, likedByUser: Bool,likeCount: Int) {

        let request: NSFetchRequest<PostEntity> = PostEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", postId)

        do {
            if let entity = try context.fetch(request).first {
                entity.likedByUser = likedByUser
                entity.likeCount = Int64(likeCount)
                try context.save()
                print("Like state saved to Core Data")
            }
        } catch {
            print("Failed to update like in DB:", error.localizedDescription)
        }
    }
    
    private func revertLike(at index: Int) {
        posts[index].likedByUser.toggle()
        posts[index].likeCount += posts[index].likedByUser ? 1 : -1
        
        
        updateLikeInDB(
               postId: posts[index].id,
               likedByUser: posts[index].likedByUser,
               likeCount: posts[index].likeCount
           )
    }
    
    

    
    
    func toggleLike(for postId: String) {
        guard let index = posts.firstIndex(where: { $0.id == postId }) else {
            return
        }

        let isCurrentlyLiked = posts[index].likedByUser

        posts[index].likedByUser.toggle()
        posts[index].likeCount += isCurrentlyLiked ? -1 : 1
        
        
        updateLikeInDB(
               postId: postId,
               likedByUser: posts[index].likedByUser,
               likeCount: posts[index].likeCount
        )
        
        if isCurrentlyLiked {
            dislikePost(postId: postId, index: index)
        } else {
            likePost(postId: postId, index: index)
        }
    }


}


