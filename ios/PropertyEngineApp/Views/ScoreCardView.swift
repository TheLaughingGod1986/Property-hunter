import SwiftUI

struct ScoreCardView: View {
    let analysis: AnalysisSnapshotResponse

    var scoreColor: Color {
        if analysis.scoreValue >= 70 { return .green }
        if analysis.scoreValue >= 40 { return .orange }
        return .red
    }

    var body: some View {
        VStack(spacing: 18) {

            // Overall Score header
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Investment Score")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text("Data confidence: \(Int(analysis.confidenceValue * 100))%")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.55))
                }
                Spacer()
                // Circular score ring
                ZStack {
                    Circle()
                        .stroke(scoreColor.opacity(0.15), lineWidth: 7)
                        .frame(width: 70, height: 70)
                    Circle()
                        .trim(from: 0, to: min(analysis.scoreValue / 100, 1.0))
                        .stroke(
                            scoreColor,
                            style: StrokeStyle(lineWidth: 7, lineCap: .round)
                        )
                        .frame(width: 70, height: 70)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 0.8), value: analysis.scoreValue)
                    Text("\(Int(analysis.scoreValue))")
                        .font(.title2.bold())
                        .foregroundStyle(scoreColor)
                }
            }

            Divider().background(Color.white.opacity(0.12))

            // Score breakdown
            VStack(spacing: 14) {
                if let yieldDetail = analysis.explanationBreakdown.yield_ {
                    ScoreRow(label: "Yield", detail: yieldDetail.detail, score: yieldDetail.score, weight: yieldDetail.weight)
                }
                if let discountDetail = analysis.explanationBreakdown.discount {
                    ScoreRow(label: "Discount", detail: discountDetail.detail, score: discountDetail.score, weight: discountDetail.weight)
                }
                if let growthDetail = analysis.explanationBreakdown.growth {
                    ScoreRow(label: "Growth", detail: growthDetail.detail, score: growthDetail.score, weight: growthDetail.weight)
                }
                if let confidenceDetail = analysis.explanationBreakdown.confidence {
                    ScoreRow(label: "Confidence", detail: confidenceDetail.detail, score: confidenceDetail.score, weight: confidenceDetail.weight)
                }
            }

            // Key metric pills
            if analysis.grossYield != nil || analysis.priceVsEstimatePct != nil || analysis.futureProjectionCagr != nil {
                Divider().background(Color.white.opacity(0.12))
                HStack(spacing: 0) {
                    if let gy = analysis.grossYield {
                        MetricView(label: "Gross Yield", value: "\(gy)%", color: .green)
                    }
                    if let pvs = analysis.priceVsEstimatePct {
                        let d = Double(pvs.description) ?? 0
                        MetricView(label: d < 0 ? "Below Est." : "Above Est.", value: "\(abs(Int(d)))%", color: d < 0 ? .green : .orange)
                    }
                    if let cagr = analysis.futureProjectionCagr {
                        MetricView(label: "Proj. CAGR", value: "\(cagr)", color: .teal)
                    }
                    if let rent = analysis.avgRentEstimate, let rentVal = Double(rent.description) {
                        MetricView(label: "Avg Rent", value: "£\(Int(rentVal))/mo", color: .blue)
                    }
                }
            }
        }
        .padding(18)
        .glassCard()
    }
}

struct ScoreRow: View {
    let label: String
    let detail: String
    let score: Double
    let weight: Double

    var color: Color {
        if score >= 70 { return .green }
        if score >= 40 { return .orange }
        return .red
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(label)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                Text("(\(Int(weight * 100))%)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.45))
                Spacer()
                Text("\(Int(score))/100")
                    .font(.subheadline.bold())
                    .foregroundStyle(color)
            }
            ProgressView(value: score, total: 100)
                .tint(color)
                .scaleEffect(x: 1, y: 1.4)
            Text(detail)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}

struct MetricView: View {
    let label: String
    let value: String
    var color: Color = .blue

    var body: some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.subheadline.bold())
                .foregroundStyle(color)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.45))
        }
        .frame(maxWidth: .infinity)
    }
}
