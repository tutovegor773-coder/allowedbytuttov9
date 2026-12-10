import SwiftUI

// MARK: - Фон приложения

/// Красивый градиентный фон под выбранный стиль (Настройки → Оформление).
struct BackgroundView: View {
    @EnvironmentObject var model: AppModel
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let style = model.data.background
        ZStack {
            if style == .plain {
                Color(.systemGroupedBackground)
            } else if style.isSpace {
                SpaceBackground(style: style)
            } else {
                LinearGradient(colors: style.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle()
                    .fill(Color.white.opacity(0.20))
                    .frame(width: 320, height: 320)
                    .blur(radius: 60)
                    .offset(x: -120, y: -260)
                Circle()
                    .fill(style.colors[1].opacity(0.50))
                    .frame(width: 280, height: 280)
                    .blur(radius: 70)
                    .offset(x: 140, y: 260)
                // Лёгкая подложка, чтобы текст на любом фоне оставался читаемым.
                Color(.systemBackground).opacity(scheme == .dark ? 0.35 : 0.30)
            }
        }
        .ignoresSafeArea()
    }
}

/// Выбор фона из предложенных.
struct BackgroundPicker: View {
    @EnvironmentObject var model: AppModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(AppBackground.allCases, id: \.self) { b in
                    let selected = model.data.background == b
                    Button {
                        withAnimation(.smooth) { model.data.background = b }
                    } label: {
                        VStack(spacing: 6) {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(LinearGradient(colors: b.colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 64, height: 84)
                                .overlay {
                                    if b.isSpace {
                                        StarField(count: 22, seed: 7, maxSize: 2.2)
                                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    }
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(selected ? Color.primary : Color.clear, lineWidth: 3)
                                )
                                .overlay(alignment: .topTrailing) {
                                    if selected {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Color.white, b.accent)
                                            .padding(4)
                                    }
                                }
                            Text(b.title).font(.caption2).foregroundStyle(Color.primary)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 6)
        }
    }
}

// MARK: - Стеклянная карточка

extension View {
    /// Полупрозрачная карточка со скруглением — единый стиль блоков приложения.
    func glassCard(cornerRadius: CGFloat = 18) -> some View {
        self
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
    }
}

// MARK: - Космос

/// Звёзды: считаются один раз (одинаковые при каждом запуске), рисуются одним Canvas.
struct StarField: View {
    let count: Int
    let seed: UInt64
    var maxSize: CGFloat = 2.6

    private struct Star { var x: CGFloat; var y: CGFloat; var r: CGFloat; var a: Double }

    private var stars: [Star] {
        var g = seed &* 6364136223846793005 &+ 1442695040888963407
        func next() -> Double {
            g = g &* 6364136223846793005 &+ 1442695040888963407
            return Double((g >> 33) & 0xFFFFFF) / Double(0xFFFFFF)
        }
        return (0..<count).map { _ in
            let big = next() > 0.9
            return Star(x: CGFloat(next()), y: CGFloat(next()),
                        r: CGFloat(0.4 + next() * (big ? 1.0 : 0.45)) * maxSize / 2,
                        a: 0.35 + next() * 0.65)
        }
    }

    var body: some View {
        let list = stars
        Canvas { ctx, size in
            for s in list {
                let rect = CGRect(x: s.x * size.width - s.r, y: s.y * size.height - s.r, width: s.r * 2, height: s.r * 2)
                ctx.fill(Path(ellipseIn: rect), with: .color(Color.white.opacity(s.a)))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Три космических оформления: туманность, галактика, красная планета.
struct SpaceBackground: View {
    let style: AppBackground
    @State private var twinkle = false

    var body: some View {
        ZStack {
            // Статичный слой рисуется один раз и кэшируется.
            ZStack {
                LinearGradient(colors: style.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
                scenery
                StarField(count: 150, seed: 11)
                Color.black.opacity(0.28)   // чтобы текст оставался читаемым
            }
            .drawingGroup()
            // Мерцающие звёзды — отдельный лёгкий слой.
            StarField(count: 28, seed: 99, maxSize: 3.4)
                .opacity(twinkle ? 1 : 0.25)
                .animation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true), value: twinkle)
        }
        .onAppear { twinkle = true }
    }

    @ViewBuilder private var scenery: some View {
        switch style {
        case .nebula:
            Circle().fill(Color(red: 0.95, green: 0.35, blue: 0.75).opacity(0.45))
                .frame(width: 340, height: 340).blur(radius: 80).offset(x: 110, y: -230)
            Circle().fill(Color(red: 0.35, green: 0.30, blue: 0.95).opacity(0.50))
                .frame(width: 320, height: 320).blur(radius: 80).offset(x: -130, y: 250)
            Ellipse().fill(Color(red: 0.75, green: 0.45, blue: 1.0).opacity(0.25))
                .frame(width: 420, height: 130).blur(radius: 50).rotationEffect(.degrees(-28)).offset(y: 20)
        case .galaxy:
            Ellipse().fill(LinearGradient(colors: [Color.clear, Color(red: 0.55, green: 0.80, blue: 1.0).opacity(0.38), Color.clear],
                                          startPoint: .leading, endPoint: .trailing))
                .frame(width: 560, height: 120).blur(radius: 34).rotationEffect(.degrees(-38)).offset(y: -20)
            Circle().fill(Color(red: 0.20, green: 0.55, blue: 1.0).opacity(0.35))
                .frame(width: 260, height: 260).blur(radius: 70).offset(x: -110, y: -250)
            Circle().fill(Color(red: 0.35, green: 0.30, blue: 0.85).opacity(0.35))
                .frame(width: 300, height: 300).blur(radius: 80).offset(x: 130, y: 260)
        case .redPlanet:
            Circle().fill(Color(red: 1.0, green: 0.45, blue: 0.20).opacity(0.30))
                .frame(width: 300, height: 300).blur(radius: 80).offset(x: -120, y: -260)
            // Планета у нижнего края.
            Circle()
                .fill(RadialGradient(colors: [Color(red: 0.95, green: 0.42, blue: 0.22),
                                              Color(red: 0.55, green: 0.15, blue: 0.10),
                                              Color(red: 0.14, green: 0.04, blue: 0.05)],
                                     center: UnitPoint(x: 0.3, y: 0.28), startRadius: 10, endRadius: 330))
                .frame(width: 440, height: 440)
                .shadow(color: Color(red: 1.0, green: 0.45, blue: 0.2).opacity(0.45), radius: 40)
                .offset(x: 120, y: 420)
            Circle().fill(Color(red: 0.85, green: 0.65, blue: 0.55).opacity(0.85))
                .frame(width: 22, height: 22).offset(x: -110, y: -140)
        default:
            EmptyView()
        }
    }
}
