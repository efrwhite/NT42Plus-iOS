import SwiftUI
import CoreData

struct EngagementDemoView:View {
    @EnvironmentObject private var session:DemoSession
    @State private var step = 0
    @State private var choices:[Int:Row] = [:]
    @State private var score:Int?
    var body:some View {
        Form {
            if let score {
                Text("Your Score: \(score) / \(session.questions.count)").font(.title)
                Button("Try again") { step = 0; choices = [:]; self.score = nil }
            } else if session.questions.indices.contains(step) {
                let q = session.questions[step]
                if let last = session.user?.rows("triviaResponses").max(by:{$0.date("createdAt") < $1.date("createdAt")}), last.value(forKey:"score") != nil {
                    Text("Previous score: \(last.number("score")) / 5")
                }
                Text("Practice question \(step+1) of \(session.questions.count)")
                Section(q.str("questionText")) {
                    ForEach(q.rows("options").sorted{$0.str("optionText") < $1.str("optionText")},id:\.objectID) { option in
                        Button((choices[step] == option ? "✓ " : "")+option.str("optionText")) { choices[step] = option }
                    }
                }
                if step > 0 { Button("Back") { step -= 1 } }
                Button(step+1 == session.questions.count ? "Submit" : "Next") {
                    if step+1 < session.questions.count { step += 1; return }
                    guard let user = session.user, choices.count == session.questions.count else { return }
                    let total = choices.values.reduce(0){$0+$1.number("isCorrect")}
                    let attempt = UUID()
                    let now = Date()
                    if session.save({
                        for option in choices.values {
                            _ = session.add("TriviaResponse",["user":user,"option":option,"isCorrect":option.number("isCorrect") == 1,"score":total,"attemptID":attempt,"createdAt":now])
                        }
                    }) { score = total }
                }.disabled(choices[step] == nil)
            }
        }
        .appBackground()
        .navigationTitle("Trivia")
    }
}
