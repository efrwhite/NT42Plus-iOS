import SwiftUI
import CoreData

struct CommunityDemoView:View {
    @EnvironmentObject private var session:DemoSession
    var body:some View {
        let channels = (session.user?.rows("channels") ?? []).sorted{$0.str("channelName") < $1.str("channelName")}
        List(channels,id:\.objectID) { channel in
            NavigationLink(channel.str("channelName")) { LocalChat(channel:channel) }
        }
        .appBackground()
        .navigationTitle("Chat")
    }
}

private struct LocalChat:View {
    let channel:Row
    @EnvironmentObject private var session:DemoSession
    @State private var draft = ""
    var body:some View {
        let text = draft.trimmingCharacters(in:.whitespacesAndNewlines)
        List {
            Text("Local practice only. Nobody else receives these messages.")
            ForEach(channel.rows("messages").sorted{$0.date("sentAt") < $1.date("sentAt")},id:\.objectID) { message in
                VStack(alignment:.leading) {
                    Text(session.name+" • "+message.date("sentAt").formatted()).font(.caption)
                    Text(message.str("messageText"))
                }
            }
            TextField("Type a message",text:$draft)
            Button("Send") {
                guard let user = session.user else { return }
                if session.save({
                    _ = session.add("Message",["sender":user,"channel":channel,"messageText":text,"sentAt":Date(),"status":"local"])
                }) { draft = "" }
            }.disabled(text.isEmpty)
        }
        .appBackground()
        .navigationTitle(channel.str("channelName"))
    }
}
