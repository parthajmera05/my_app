//
//  Offer.swift
//  CofeeTwo
//
//  Created by Parth Ajmera on 13/12/25.
//

import SwiftUI

struct Offer: View {
    var title = ""
    var description = ""
    var body: some View {
        ZStack{
            Image("BackgroundPattern")
                .frame( maxWidth: .infinity, maxHeight: 200)
                .clipped()
            VStack{
                Text(title)
                    .padding()
                    .font(.title)
                    .background(Color("CardBackground"))
                Text(description)
                    .background(Color("CardBackground"))
                    .padding()
            }
        }
       
    }
}




#Preview {
    Offer(title: "Ritikaaaaa", description: "This is test")
}
