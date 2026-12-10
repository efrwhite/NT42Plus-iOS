import SwiftUI
import CoreData

struct EducationTipsView:View {
    @EnvironmentObject private var session:DemoSession
    var body:some View {
        let tips = (session.user?.rows("tips") ?? []).filter{$0.str("status") == "active"}.sorted{$0.number("releaseWeek") < $1.number("releaseWeek")}
        List {
            Text("From the Research Team").font(.headline)
            Text("Preview • Sample content for all weeks")
            ForEach(tips,id:\.objectID) { tip in
                Section("Week \(tip.number("releaseWeek"))") {
                    Text(tip.str("title")).bold()
                    Text(tip.str("content"))
                }
            }
        }
        .appBackground()
        .navigationTitle("Weekly Tips")
    }
}
