//
//  PostModel.swift
//  Instagram
//
//  Created by Parth Ajmera on 14/12/25.
//

import Foundation


struct Post: Identifiable, Decodable {

    let id: String
    let userName: String
    let userImage: String
    let postImage: String
    var likeCount: Int
    var likedByUser: Bool

    enum CodingKeys: String, CodingKey {
        case id = "post_id"
        case userName = "user_name"
        case userImage = "user_image"
        case postImage = "post_image"
        case likeCount = "like_count"
        case likedByUser = "liked_by_user"
    }
}

