import Foundation

class ProductivityPresenter {
    var model: ProductivityModel
    private var timer: Timer?
    private var initialSeconds: Int = 0
    
    init(model: ProductivityModel) {
        self.model = model
        model.loadTotalScore()
    }
    
    func startTimer(withSeconds seconds: Double) {
        guard seconds > 0 else {
            print("Error: Invalid time (must be greater than 0 seconds)")
            return
        }
        let secondsInt = Int(seconds)
        model.remainingSeconds = secondsInt
        initialSeconds = secondsInt
        model.isTimerRunning = true
        model.currentScore = 0
        
        timer?.invalidate()
        timer = nil
        
        print("Starting timer with \(secondsInt) seconds")
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            self.updateTimer()
            print("Timer tick, remaining: \(self.model.remainingSeconds)")
            DispatchQueue.main.async {
                self.model.objectWillChange.send()
            }
        }
    }
    
    private func updateTimer() {
        if model.remainingSeconds > 0 {
            model.remainingSeconds -= 1
            DispatchQueue.main.async {
                self.model.objectWillChange.send()
            }
        } else {
            completeSession()
        }
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
        
        let completedSeconds = initialSeconds - model.remainingSeconds
        model.currentScore = model.calculateScore(completedSeconds: completedSeconds)
        model.totalScore += model.currentScore
        model.saveTotalScore()
        model.isTimerRunning = false
        print("Timer stopped, score: \(model.currentScore)")
    }
    
    private func completeSession() {
        stopTimer()
    }
    
    func formattedTime() -> String {
        let hours = model.remainingSeconds / 3600
        let minutes = (model.remainingSeconds % 3600) / 60
        let seconds = model.remainingSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}
