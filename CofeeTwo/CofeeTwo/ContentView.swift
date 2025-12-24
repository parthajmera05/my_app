//
//  ContentView.swift
//  CofeeTwo
//
//  Created by Parth Ajmera on 13/12/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView{
            Text("Home Page")
                .tabItem{
                    Image(systemName: "cup.and.saucer")
                    Text("Home Page")
                }
            OffersPage()
                .tabItem{
                    Image(systemName: "tag")
                    Text("Offers")
                }
            Text("Order Page")
                .tabItem{
                    Image(systemName: "cart")
                    Text("Order")
                }
            Text("Info Page")
                .tabItem{
                    Image(systemName: "info")
                    Text("Info")
                }
        }
    }
}

#Preview {
    ContentView()
}
