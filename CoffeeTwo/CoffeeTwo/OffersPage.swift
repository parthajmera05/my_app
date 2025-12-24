//
//  OffersPage.swift
//  CoffeeTwo
//
//  Created by Parth Ajmera on 13/12/25.
//

import SwiftUI

struct OffersPage: View {
    var body: some View {
        NavigationView{
            List {
               Offer(title: "Early Coffee", description: "10% off. Offer valid from 6am to 9am.")
               Offer(title: "Welcome Gift", description: "25% off on your first order.")
                Offer(title: "Welcome Gift", description: "25% off on your first order.")
                Offer(title: "Welcome Gift", description: "25% off on your first order.")
                Offer(title: "Welcome Gift", description: "25% off on your first order.")
                   
               }.navigationTitle("Offers")
        }
    }
}

#Preview {
    OffersPage()
}
