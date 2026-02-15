import SwiftUI

struct ScoreCardView: View {
    let analysis: AnalysisSnapshotResponse

    var scoreColor: Color {
        if analysis.scoreValue >= 70 { return .green }
        if analysis.scoreValue >= 40 { return .orange }
        return .red
    }

    var body: some View {
        VStack(spacing: 16) {
            // Overall Score
            HStack {
                VStack(alignment: .leading) {
                    Text("Investment Score")
                        .font(.headline)
                    Text("Confidence: \(Int(analysis.confidenceValue * 100))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(scoreColor.opacity(0.2), lineWidth: 6)
                        .frame(width: 64, height: 64)
                    Circle()
                        .trim(from: 0, to: analysis.scoreValue / 100)
                        .stroke(scoreColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .frame(width: 64, height: 64)
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(analysis.scoreValue))")
                        .font(.title2.bold())
                        .foregroundStyle(scoreColor)
                }
            }

            Divider()

            // Breakdown
            VStack(spacing: 12) {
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

            // Key metrics
            if analysis.grossYield != nil || analysis.priceVsEstimatePct != nil {
                Divider()
                HStack(spacing: 16) {
                    if let gy = analysis.grossYield {
                        MetricView(label: "Gross Yield", value: "\(gy)%")
                    }
                    if let pvs = analysis.priceVsEstimatePct {
                        MetricView(label: "vs Estimate", value: "\(pvs)%")
                    }
                    if let cagr = analysis.futureProjectionCagr {
                        MetricView(label: "Proj. CAGR", value: "\(cagr)")
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct ScoreRow: View {
    let label: String
    let detail: String
    let score: Double
    let weight: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.subheadline.bold())
                Text("(\(Int(weight * 100))%)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(score))/100")
                    .font(.subheadline.bold())
            }
            ProgressView(value: score, total: 100)
                .tint(score >= 70 ? .green : score >= 40 ? .orange : .red)
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct MetricView: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.bold())
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
