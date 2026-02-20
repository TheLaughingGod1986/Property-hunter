import SwiftUI

struct AddPropertyView: View {
    @ObservedObject var viewModel: PropertyViewModel
    @Binding var isPresented: Bool

    @State private var url = ""
    @State private var addressLine = ""
    @State private var postcode = ""
    @State private var bedrooms = 2
    @State private var askingPrice = ""
    @State private var daysOnMarketText = ""
    @State private var monthlyRent = ""
    @State private var estimatedValue = ""

    private var daysOnMarket: Int? {
        daysOnMarketText.isEmpty ? nil : Int(daysOnMarketText)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        // Property Details Card
                        VStack(alignment: .leading, spacing: 14) {
                            SectionHeader(title: "Property Details", icon: "house.fill")

                            GlassTextField(placeholder: "Listing URL (optional)", text: $url, icon: "link", keyboardType: .URL)
                                .autocapitalization(.none)

                            GlassTextField(placeholder: "Address", text: $addressLine, icon: "mappin")

                            GlassTextField(placeholder: "Postcode", text: $postcode, icon: "mappin.and.ellipse")
                                .autocapitalization(.allCharacters)

                            GlassTextField(placeholder: "Asking Price (£)", text: $askingPrice, icon: "sterlingsign", keyboardType: .decimalPad)

                            // Bedrooms stepper
                            HStack {
                                Image(systemName: "bed.double.fill")
                                    .foregroundStyle(.white.opacity(0.5))
                                    .frame(width: 20)
                                Text("Bedrooms: \(bedrooms)")
                                    .foregroundStyle(.white)
                                Spacer()
                                Stepper("", value: $bedrooms, in: 0...20)
                                    .labelsHidden()
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.15), lineWidth: 1))

                            GlassTextField(placeholder: "Days on market (optional)", text: $daysOnMarketText, icon: "clock", keyboardType: .numberPad)
                        }
                        .padding(20)
                        .glassCard(cornerRadius: 18)

                        // Analysis Overrides Card
                        VStack(alignment: .leading, spacing: 14) {
                            SectionHeader(title: "Analysis Overrides", icon: "chart.bar.fill")

                            GlassTextField(placeholder: "Monthly Rent Estimate (£)", text: $monthlyRent, icon: "house.and.flag", keyboardType: .decimalPad)
                            GlassTextField(placeholder: "Estimated Market Value (£)", text: $estimatedValue, icon: "chart.line.uptrend.xyaxis", keyboardType: .decimalPad)

                            Text("Leave blank to use automatic estimates")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.4))
                                .padding(.top, 2)
                        }
                        .padding(20)
                        .glassCard(cornerRadius: 18)

                        if let error = viewModel.errorMessage {
                            HStack {
                                Image(systemName: "exclamationmark.triangle")
                                Text(error)
                            }
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding(14)
                            .glassCard(cornerRadius: 12)
                        }

                        // Save button
                        Button {
                            Task {
                                let success = await viewModel.createProperty(
                                    url: url,
                                    addressLine: addressLine,
                                    postcode: postcode,
                                    bedrooms: bedrooms,
                                    askingPrice: askingPrice,
                                    daysOnMarket: daysOnMarket,
                                    monthlyRent: monthlyRent,
                                    estimatedValue: estimatedValue
                                )
                                if success { isPresented = false }
                            }
                        } label: {
                            Group {
                                if viewModel.isLoading {
                                    ProgressView().tint(.white).frame(maxWidth: .infinity)
                                } else {
                                    Label("Add Property", systemImage: "plus.circle.fill")
                                        .frame(maxWidth: .infinity)
                                }
                            }
                            .font(.headline)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(colors: [.blue, .indigo], startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        .disabled(postcode.isEmpty || askingPrice.isEmpty || viewModel.isLoading)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Property")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String

    var body: some View {
        Label(title, systemImage: icon)
            .font(.subheadline.bold())
            .foregroundStyle(.white.opacity(0.85))
    }
}
