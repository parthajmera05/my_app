import Foundation

struct Reel: Identifiable, Decodable {
    let id: String
    let userName: String
    let userImage: String
    let reelVideo: String
    var likeCount: Int
    var likedByUser: Bool

    enum CodingKeys: String, CodingKey {
        case id = "reel_id"
        case userName = "user_name"
        case userImage = "user_image"
        case reelVideo = "reel_video"
        case likeCount = "like_count"
        case likedByUser = "liked_by_user"
    }
}

