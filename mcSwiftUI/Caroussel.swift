// Caroussel.swift — GameMatch (Direction A)
import SwiftUI

struct Caroussel: View {
    var listeJeux: [Jeux]
    var text: String
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            GMSectionHeader(title: text, subtitle: "Jeux proposés par la communauté")
                .padding(.horizontal, 16)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 14) {
                    ForEach(listeJeux) { jeux in
                        GMProductCard(title: jeux.title, subtitle: jeux.category, imageName: jeux.image, price: String(format: "%.2f €", jeux.price), tag: "PEGI \(jeux.ageLimit)")
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
}

struct Caroussel_Previews: PreviewProvider {
    static var previews: some View { Caroussel(listeJeux: tabJeux1, text: "Meilleurs ventes") }
}
