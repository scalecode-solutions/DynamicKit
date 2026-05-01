import SwiftUI
import DynamicKit

struct ContentView: View {
    @State private var selectedTheme: String = "aurora"
    @State private var renderState: RenderState = .playing
    @State private var controlsVisible: Bool = true

    private var themeNames: [String] {
        DynamicThemeRegistry.shared.registeredNames
    }

    var body: some View {
        ZStack {
            // The background under test
            DynamicBackgroundView(themeName: selectedTheme, state: renderState)

            // Tap to toggle controls
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        controlsVisible.toggle()
                    }
                }

            // Demo controls
            if controlsVisible {
                VStack {
                    header
                    Spacer()
                    controls
                }
                .transition(.opacity)
            }
        }
        .ignoresSafeArea()
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("DynamicKit Demo")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("\(themeNames.count) themes · tap to hide controls")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
            }
            Spacer()
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding()
    }

    private var controls: some View {
        VStack(spacing: 16) {
            // Theme picker — horizontal chip row
            VStack(alignment: .leading, spacing: 6) {
                Text("Theme")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.leading, 4)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(themeNames, id: \.self) { name in
                            themeChip(name: name, isSelected: name == selectedTheme)
                        }
                    }
                }
                .scrollClipDisabled()
            }

            // Render state picker
            VStack(alignment: .leading, spacing: 6) {
                Text("State")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.leading, 4)
                Picker("State", selection: $renderState) {
                    Text("Playing").tag(RenderState.playing)
                    Text("Paused").tag(RenderState.paused)
                    Text("Static").tag(RenderState.staticFallback)
                }
                .pickerStyle(.segmented)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding()
    }

    @ViewBuilder
    private func themeChip(name: String, isSelected: Bool) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTheme = name
            }
        } label: {
            Text(name.capitalized)
                .font(.callout.weight(.medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(isSelected ? .black : .white)
                .background(
                    Capsule()
                        .fill(isSelected ? .white : .white.opacity(0.15))
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ContentView()
}
