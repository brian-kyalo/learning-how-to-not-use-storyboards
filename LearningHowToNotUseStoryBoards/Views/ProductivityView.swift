import SwiftUI

struct ProductivityView: View {
    @StateObject private var model = ProductivityModel()  // Single model instance
    @State private var hoursInput: String = ""
    @State private var selectedUnit: TimeUnit = .hours
    @State private var presenter: ProductivityPresenter?  // Optional until initialized
    
    enum TimeUnit: String, CaseIterable, Identifiable {
        case hours = "Hours"
        case minutes = "Minutes"
        case seconds = "Seconds"
        
        var id: String { self.rawValue }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Coder Productivity Tracker")
                .font(.largeTitle)
                .padding()
            
            HStack {
                TextField("Enter time (e.g., 4)", text: $hoursInput)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding()
                
                Picker("Unit", selection: $selectedUnit) {
                    ForEach(TimeUnit.allCases) { unit in
                        Text(unit.rawValue).tag(unit)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.trailing)
            }
            
            if model.isTimerRunning, let presenter = presenter {
                Text("Time Remaining: \(presenter.formattedTime())")
                    .font(.title)
                    .id(UUID())  // Force re-render if needed
                
                Button("Stop Early") {
                    presenter.stopTimer()
                    hoursInput = ""
                    print("Stop button pressed")
                }
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(8)
            } else {
                Button("Start Coding Session") {
                    print("Start button pressed, input: \(hoursInput), unit: \(selectedUnit.rawValue)")
                    if let value = Double(hoursInput.trimmingCharacters(in: .whitespaces)) {
                        var totalSeconds: Double
                        switch selectedUnit {
                        case .hours:
                            totalSeconds = value * 3600.0
                        case .minutes:
                            totalSeconds = value * 60.0
                        case .seconds:
                            totalSeconds = value
                        }
                        if let presenter = presenter {
                            presenter.startTimer(withSeconds: totalSeconds)
                            hoursInput = ""
                            print("Timer started with \(totalSeconds) seconds")
                        }
                    } else {
                        print("Error: Invalid number input")
                    }
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
                .disabled(hoursInput.isEmpty)
            }
            
            Text("Current Session Score: \(model.currentScore)")
            Text("Total Score: \(model.totalScore)")
            
            Spacer()
        }
        .padding()
        .onAppear {
            // Initialize presenter with the same model instance
            self.presenter = ProductivityPresenter(model: model)
        }
    }
}

#Preview {
    ProductivityView()
}
