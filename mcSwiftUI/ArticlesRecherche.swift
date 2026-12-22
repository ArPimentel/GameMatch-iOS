// ArticlesRecherche.swift — GameMatch (Direction A)
import SwiftUI

/// Tuile console utilisée par la recherche.
struct TestbarreRecherche_2: View {
    let meteoParam: ListConsole
    var body: some View { VStack(spacing: 8) { Image(systemName: meteoParam.imageName).resizable().scaledToFit().frame(height: 36).foregroundStyle(GMColor.action); GMChip(title: meteoParam.name) }.gmCard() }
}
struct TestbarreRecherche_2_Previews: PreviewProvider { static var previews: some View { TestbarreRecherche_2(meteoParam: m1) } }
