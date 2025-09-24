import Foundation

class ProductivityModel: ObservableObject {
    @Published var goalHours: Double = 0.0
    @Published var remainingSeconds: Int = 0
    @Published var isTimerRunning: Bool = false
    @Published var currentScore: Int = 0
    @Published var totalScore: Int = 0
    
    func reset() {
        remainingSeconds = 0
        isTimerRunning = false
        currentScore = 0
    }
    
    func calculateScore(completedSeconds: Int) -> Int {
        // 0.5 points per minute completed (pro-rated by seconds)
        let completedMinutes = Double(completedSeconds) / 60.0
        return Int(completedMinutes * 0.5)
    }
    
    func loadTotalScore() {
        totalScore = UserDefaults.standard.integer(forKey: "totalScore")
    }
    
    func saveTotalScore() {
        UserDefaults.standard.set(totalScore, forKey: "totalScore")
    }
}
