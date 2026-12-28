import SwiftUI

// Couleurs de la simulation GameMatch : fond sombre, violet et cyan.
enum GMColor {
    static let background = Color(red: 0.043, green: 0.027, blue: 0.078) // #0B0714
    static let surface = Color(red: 0.09, green: 0.06, blue: 0.16)
    static let surfaceLight = Color(red: 0.14, green: 0.10, blue: 0.24)
    static let violet = Color(red: 0.486, green: 0.227, blue: 0.929) // #7C3AED
    static let cyan = Color(red: 0.133, green: 0.827, blue: 0.933) // #22D3EE
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.68)
    static let border = Color.white.opacity(0.12)
    static let star = Color(red: 1.0, green: 0.78, blue: 0.25)
}

struct GMCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(GMColor.surface)
            .cornerRadius(18)
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(GMColor.border, lineWidth: 1)
            )
    }
}

extension View {
    func gmCard() -> some View { modifier(GMCard()) }
}

struct GMPrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .foregroundColor(.white)
            .background(
                LinearGradient(colors: [GMColor.violet, GMColor.cyan],
                               startPoint: .leading, endPoint: .trailing)
            )
            .cornerRadius(16)
        }
    }
}

struct GMTextField: View {
    let title: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    var isSecure = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(GMColor.textSecondary)
            Group {
                if isSecure {
                    SecureField(title, text: $text)
                } else {
                    TextField(title, text: $text)
                }
            }
            .keyboardType(keyboard)
            .autocapitalization(.none)
            .padding(.horizontal, 14)
            .frame(height: 50)
            .background(GMColor.surface)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(GMColor.border))
            .foregroundColor(.white)
        }
    }
}

// La même manette SEGA Mega Drive partout dans l'application :
// corps noir en croissant, croix directionnelle, START, boutons A, B, C.
struct MegaDrivePad: View {
    var width: CGFloat = 120

    var body: some View {
        ZStack {
            // Corps en croissant
            RoundedRectangle(cornerRadius: width * 0.32)
                .fill(
                    LinearGradient(colors: [Color(red: 0.16, green: 0.13, blue: 0.24),
                                            Color.black],
                                   startPoint: .top, endPoint: .bottom)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: width * 0.32)
                        .stroke(GMColor.violet.opacity(0.8), lineWidth: 2)
                )
                .frame(width: width, height: width * 0.52)

            HStack {
                // Croix directionnelle
                ZStack {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.85))
                        .frame(width: width * 0.24, height: width * 0.08)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.white.opacity(0.85))
                        .frame(width: width * 0.08, height: width * 0.24)
                }
                .frame(width: width * 0.3)

                // START
                VStack(spacing: 2) {
                    Capsule()
                        .fill(GMColor.cyan)
                        .frame(width: width * 0.16, height: width * 0.045)
                    if width >= 80 {
                        Text("START")
                            .font(.system(size: width * 0.055, weight: .bold))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .frame(width: width * 0.24)

                // Boutons A, B, C en diagonale
                HStack(spacing: width * 0.025) {
                    padButton("A", offset: width * 0.05)
                    padButton("B", offset: 0)
                    padButton("C", offset: -width * 0.05)
                }
                .frame(width: width * 0.34)
            }
            .frame(width: width * 0.94)
        }
        .frame(width: width, height: width * 0.52)
        .accessibilityLabel("Manette Mega Drive")
    }

    private func padButton(_ letter: String, offset: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(GMColor.violet)
                .overlay(Circle().stroke(GMColor.cyan, lineWidth: 1.5))
            if width >= 80 {
                Text(letter)
                    .font(.system(size: width * 0.07, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .frame(width: width * 0.11, height: width * 0.11)
        .offset(y: offset)
    }
}

// Étoiles cliquables : la note peut être modifiée à tout moment.
struct StarRating: View {
    @Binding var rating: Int
    var size: CGFloat = 22

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { value in
                Button {
                    rating = value
                } label: {
                    Image(systemName: value <= rating ? "star.fill" : "star")
                        .font(.system(size: size))
                        .foregroundColor(value <= rating ? GMColor.star : GMColor.textSecondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Note \(value) sur 5")
            }
        }
    }
}

struct RatingLabel: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .foregroundColor(GMColor.star)
            Text(String(format: "%.1f", rating).replacingOccurrences(of: ".", with: ","))
                .fontWeight(.semibold)
        }
        .font(.caption)
        .foregroundColor(.white)
    }
}

struct Chip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .padding(.horizontal, 14)
                .frame(height: 36)
                .foregroundColor(isSelected ? .white : GMColor.textSecondary)
                .background(isSelected ? GMColor.violet : GMColor.surface)
                .cornerRadius(18)
                .overlay(Capsule().stroke(GMColor.border))
        }
        .buttonStyle(.plain)
    }
}
