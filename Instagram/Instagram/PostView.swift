//
//  PostView.swift
//  Instagram
//
//  Created by Parth Ajmera on 14/12/25.
//

import SwiftUI

struct PostView: View {

    let post: Post
    let onLikeTapped: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack(spacing: 12) {
                AsyncImage(url: URL(string: post.userImage)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Circle()
                        .fill(Color.gray.opacity(0.3))
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())

                Text(post.userName)
                    .font(.headline)
            }

            
            AsyncImage(url: URL(string: post.postImage)) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
            }
            .frame(height: 220)
            .clipped()
            .cornerRadius(10)

            HStack {
                Button(action: onLikeTapped) {
                    Image(systemName: post.likedByUser ? "heart.fill" : "heart")
                        .foregroundColor(post.likedByUser ? .red : .black)
                        .font(.title2)
                }

                Spacer()

                Text("\(post.likeCount) likes")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
}

#Preview {
    PostView(
        post: Post(
            id: "1",
            userName: "Ajay",
            userImage: "",
            postImage: "",
            likeCount: 100,
            likedByUser: true
        ),
        onLikeTapped: {}
    )
}
