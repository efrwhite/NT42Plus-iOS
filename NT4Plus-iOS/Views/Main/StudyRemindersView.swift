import SwiftUI
import CoreData

struct StudyRemindersView: View {
    @EnvironmentObject private var session:DemoSession
    var body:some View {
        TimelineView(.periodic(from:.now,by:60)) { clock in
            List {
                if let e = session.enrollment {
                    let week = session.week
                    let done = e.rows("checkIns").contains { $0.number("studyWeek") == week && $0.str("status") == "complete" }
                    Section("Week \(week)") {
                        if done { Label("Weekly Check-In Complete",systemImage:"checkmark.circle.fill") }
                        else { NavigationLink("Start weekly check-in") { WeeklyForm(week:week) } }
                    }
                    Section("Vitamin Reminder") {
                        if taken(e,clock.date) {
                            Label("Taken Today",systemImage:"checkmark.circle.fill")
                        } else {
                            Button("Mark as Taken") {
                                guard !taken(e,Date()) else { return }
                                session.save {
                                    _ = session.add("Reminder",["enrollment":e,"title":"Vitamin","reminderType":"vitamin","scheduledDate":Date(),"completedAt":Date(),"status":"complete"])
                                }
                            }
                        }
                    }
                    Section("Week \(week) Delivery Info") {
                        ForEach(e.rows("appointments").filter {
                            $0.date("appointmentDate") >= Calendar.current.startOfDay(for:clock.date)
                        },id:\.objectID) { item in
                            Text(item.str("title"))
                            Text(item.date("appointmentDate").formatted(date:.long,time:.omitted)+" • "+item.date("appointmentTime").formatted(date:.omitted,time:.shortened))
                        }
                        if e.rows("appointments").allSatisfy({ $0.date("appointmentDate") < Calendar.current.startOfDay(for:clock.date) }) {
                            Text("No upcoming delivery.")
                        }
                    }
                }
            }
            .appBackground()
        }.navigationTitle("Reminders")
    }
    private func taken(_ e:Row,_ day:Date) -> Bool {
        e.rows("reminders").contains { $0.str("reminderType") == "vitamin" && Calendar.current.isDate($0.date("completedAt"),inSameDayAs:day) }
    }
}

private struct WeeklyForm:View {
    let week:Int
    @EnvironmentObject private var session:DemoSession
    @Environment(\.dismiss) private var dismiss
    @State private var step = 0
    @State private var answers:[String:String] = [:]
    @State private var complete = false
    private let prompts = [
        ("How would you rate this week’s check-in experience?",["Easy","Okay","Difficult"]),
        ("Would you like the study team to follow up with you?",["Yes","No"])
    ]
    var body:some View {
        Form {
            if complete {
                Text("Weekly Check-In Complete")
                Button("Done") { dismiss() }
            } else {
                let prompt = prompts[step]
                Text("Practice only. No follow-up request will be sent.")
                Text("Question \(step+1) of \(prompts.count)")
                Section(prompt.0) {
                    ForEach(prompt.1,id:\.self) { choice in
                        Button((answers[prompt.0] == choice ? "✓ " : "")+choice) { answers[prompt.0] = choice }
                    }
                }
                if step > 0 { Button("Back") { step -= 1 } }
                Button(step+1 == prompts.count ? "Submit Check-In" : "Next") {
                    if step+1 < prompts.count { step += 1; return }
                    guard let e = session.enrollment, let u = session.user else { return }
                    complete = session.save {
                        guard week == session.week else { throw LocalIssue("Return to Reminders for the new week.") }
                        guard !e.rows("checkIns").contains(where:{$0.number("studyWeek") == week && $0.str("status") == "complete"}) else { return }
                        let start = Calendar.current.date(byAdding:.day,value:7*(week-e.number("studyWeek")),to:Calendar.current.startOfDay(for:e.date("enrollmentDate"))) ?? Date()
                        let check = session.add("CheckIn",["enrollment":e,"studyWeek":week,"title":"Weekly check-in","status":"complete","availableDate":start,"dueDate":Calendar.current.date(byAdding:.day,value:7,to:start) ?? Date()])
                        let data = try JSONEncoder().encode(answers)
                        _ = session.add("CheckInResponse",["user":u,"checkIn":check,"responseData":String(decoding:data,as:UTF8.self),"responseStatus":"submitted","submittedAt":Date()])
                    }
                }.disabled(answers[prompt.0] == nil)
            }
        }
        .appBackground()
        .navigationTitle("Week \(week)")
    }
}
