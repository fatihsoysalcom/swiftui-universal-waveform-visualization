import SwiftUI

/**
 * A custom SwiftUI Shape that draws a waveform based on an array of amplitude samples.
 * It visualizes the audio signal's envelope by drawing both positive and negative amplitudes
 * relative to a center line, creating a fillable shape.
 */
struct WaveformShape: Shape {
    var samples: [Float] // Array of normalized audio samples (e.g., -1.0 to 1.0)
    var maxAmplitude: Float = 1.0 // Maximum expected amplitude for normalization

    func path(in rect: CGRect) -> Path {
        var path = Path()

        guard !samples.isEmpty else { return path }

        let width = rect.width
        let height = rect.height
        let centerY = height / 2.0 // The center line of the waveform
        let xScale = width / CGFloat(samples.count - 1) // Scale X to fit all samples across the width
        let yScale = height / (maxAmplitude * 2.0) // Scale Y to fit full amplitude range (-max to +max)

        // Start drawing from the center-left of the view
        path.move(to: CGPoint(x: 0, y: centerY))

        // Draw the upper envelope of the waveform
        for i in 0..<samples.count {
            let x = CGFloat(i) * xScale
            // Calculate Y position: centerY minus the scaled amplitude (positive samples go up)
            let y = centerY - CGFloat(samples[i]) * yScale
            path.addLine(to: CGPoint(x: x, y: y))
        }

        // Draw the lower envelope of the waveform, moving back from right to left
        // This connects the upper envelope to the lower one, creating a closed shape for filling.
        for i in (0..<samples.count).reversed() {
            let x = CGFloat(i) * xScale
            // Calculate Y position: centerY plus the scaled amplitude (negative samples go down)
            let y = centerY + CGFloat(samples[i]) * yScale
            path.addLine(to: CGPoint(x: x, y: y))
        }

        // Close the path to ensure it's a fully enclosed shape, ready for filling
        path.closeSubpath()

        return path
    }
}

/**
 * The main content view for the application, demonstrating the WaveformShape.
 * It generates dummy audio samples and displays them, with a button to regenerate.
 */
struct ContentView: View {
    // MARK: - Waveform Data
    @State private var waveformSamples: [Float] = {
        // Generate some initial dummy waveform data for demonstration
        let count = 150
        return (0..<count).map { i in
            let phase = Float(i) / Float(count) * .pi * 8 // Multiple sine waves for complexity
            let amplitude = sin(phase) * (0.5 + Float.random(in: -0.3...0.3)) // Sine wave with randomness
            return amplitude
        }
    }()

    // MARK: - View Body
    var body: some View {
        VStack {
            Text("Universal Waveform Visualization")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.bottom, 5)

            Text("Simulated audio waveform using SwiftUI Path")
                .font(.subheadline)
                .foregroundColor(.gray)
                .padding(.bottom)

            // MARK: - Waveform Visualization Display
            WaveformShape(samples: waveformSamples) // Pass the generated samples to the custom shape
                .fill(LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.7), Color.purple.opacity(0.7)]), startPoint: .leading, endPoint: .trailing)) // Fill with a gradient
                .frame(height: 180) // Set a fixed height for the waveform view
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.white.opacity(0.05)) // Subtle background for the waveform area
                        .shadow(radius: 5)
                )
                .cornerRadius(15)
                .padding(.horizontal) // Add horizontal padding to the container

            Spacer()

            // MARK: - Regenerate Button
            Button(action: generateNewWaveform) {
                Label("Generate New Waveform", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 20)
                    .background(Capsule().fill(Color.accentColor))
                    .foregroundColor(.white)
            }
            .padding(.bottom)
        }
        .preferredColorScheme(.dark) // Looks better in dark mode for this example
    }

    // MARK: - Helper Function
    /**
     * Generates a new set of random waveform data to simulate different audio signals.
     */
    private func generateNewWaveform() {
        let count = Int.random(in: 100...200) // Vary the number of samples
        waveformSamples = (0..<count).map { i in
            let phase = Float(i) / Float(count) * .pi * Float.random(in: 4...12) // Vary frequency
            let amplitude = sin(phase) * (0.4 + Float.random(in: -0.3...0.3)) // Vary amplitude and add noise
            return amplitude
        }
    }
}

// MARK: - App Entry Point
/**
 * The main entry point for the SwiftUI application.
 * It sets up the window group with the ContentView.
 */
@main
struct WaveformApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
