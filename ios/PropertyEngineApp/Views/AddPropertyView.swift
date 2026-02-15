import SwiftUI

struct AddPropertyView: View {
    @ObservedObject var viewModel: PropertyViewModel
    @Binding var isPresented: Bool

    @State private var url = ""
    @State private var addressLine = ""
    @State private var postcode = ""
    @State private var bedrooms = 2
    @State private var askingPrice = ""
    @State private var monthlyRent = ""
    @State private var estimatedValue = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Property Details") {
                    TextField("URL (optional)", text: $url)
                        .keyboardType(.URL)
                        .autocapitalization(.none)

                    TextField("Address", text: $addressLine)

                    TextField("Postcode", text: $postcode)
                        .autocapitalization(.allCharacters)

                    Stepper("Bedrooms: \(bedrooms)", value: $bedrooms, in: 0...20)

                    TextField("Asking Price", text: $askingPrice)
                        .keyboardType(.decimalPad)
                }

                Section("Analysis Overrides (Optional)") {
                    TextField("Monthly Rent Estimate", text: $monthlyRent)
                        .keyboardType(.decimalPad)

                    TextField("Estimated Market Value", text: $estimatedValue)
                        .keyboardType(.decimalPad)
                }

                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Add Property")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            let success = await viewModel.createProperty(
                                url: url,
                                addressLine: addressLine,
                                postcode: postcode,
                                bedrooms: bedrooms,
                                askingPrice: askingPrice,
                                monthlyRent: monthlyRent,
                                estimatedValue: estimatedValue
                            )
                            if success { isPresented = false }
                        }
                    }
                    .disabled(postcode.isEmpty || askingPrice.isEmpty)
                }
            }
        }
    }
}
