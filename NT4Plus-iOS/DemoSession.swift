import Foundation
import Combine
import CoreData
import Security
import CommonCrypto

typealias Row = NSManagedObject
extension NSManagedObject {
    func str(_ key:String) -> String { value(forKey:key) as? String ?? "" }
    func number(_ key:String) -> Int { (value(forKey:key) as? NSNumber)?.intValue ?? 0 }
    func date(_ key:String) -> Date { value(forKey:key) as? Date ?? .distantPast }
    func rows(_ key:String) -> [Row] { Array(value(forKey:key) as? Set<Row> ?? []) }
}

struct LocalIssue: LocalizedError {
    let reason:String
    init(_ reason:String) { self.reason = reason }
    var errorDescription:String? { reason }
}

private enum Credential {
    static func query(_ id:String) -> [String:Any] {
        [kSecClass as String:kSecClassGenericPassword,
         kSecAttrService as String:(Bundle.main.bundleIdentifier ?? "NT42")+".local.v1",
         kSecAttrAccount as String:id]
    }
    static func derive(_ password:String,_ id:String) throws -> Data {
        let salt = Array(id.utf8)
        var output = [UInt8](repeating:0,count:32)
        let status = password.withCString {
            CCKeyDerivationPBKDF(CCPBKDFAlgorithm(kCCPBKDF2),$0,password.utf8.count,salt,salt.count,
                                 CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),600000,&output,32)
        }
        guard status == 0 else { throw LocalIssue("Could not protect the password.") }
        return Data(output)
    }
    static func store(_ password:String,_ id:String) throws {
        var q = query(id)
        q[kSecValueData as String] = try derive(password,id)
        q[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        guard SecItemAdd(q as CFDictionary,nil) == errSecSuccess else { throw LocalIssue("Could not save credentials on this device.") }
    }
    static func matches(_ password:String,_ id:String) throws -> Bool {
        var q = query(id)
        q[kSecReturnData as String] = true
        var value:CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary,&value) == errSecSuccess, let saved = value as? Data else { return false }
        let candidate = try derive(password,id)
        return candidate.count == saved.count && zip(candidate,saved).reduce(UInt8(0)) { $0 | ($1.0 ^ $1.1) } == 0
    }
}

@MainActor final class DemoSession: ObservableObject {
    private let db = PersistenceController()
    private var context:NSManagedObjectContext { db.container.viewContext }
    @Published private(set) var user:Row?
    @Published private(set) var questions:[Row] = []
    @Published var notice:String?
    var isAuthenticated:Bool { user != nil }
    var name:String { (user?.str("firstName") ?? "")+" "+(user?.str("lastName") ?? "") }
    var email:String { user?.str("email") ?? "" }
    var enrollment:Row? { user?.rows("enrollments").first }
    var week:Int {
        guard let e = enrollment else { return 1 }
        let cal = Calendar.current
        let days = cal.dateComponents([.day],from:cal.startOfDay(for:e.date("enrollmentDate")),to:Date()).day ?? 0
        return e.number("studyWeek")+max(0,days/7)
    }
    static func validEmail(_ text:String) -> Bool {
        text.trimmingCharacters(in:.whitespacesAndNewlines).range(of:#"^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$"#,options:.regularExpression) != nil
    }
    func signOut() { user = nil; questions = [] }
    @discardableResult func save(_ changes:() throws -> Void) -> Bool {
        do {
            if let error = db.loadError { throw error }
            try changes()
            try context.save()
            objectWillChange.send()
            return true
        } catch {
            context.rollback()
            notice = (error as? LocalIssue)?.reason ?? "Local storage failed. Check device storage and try again."
            return false
        }
    }
    func add(_ entity:String,_ fields:[String:Any]) -> Row {
        let row = NSEntityDescription.insertNewObject(forEntityName:entity,into:context)
        for (key,a) in row.entity.attributesByName where !a.isOptional {
            if a.attributeType == .UUIDAttributeType { row.setValue(UUID(),forKey:key) }
            if ["createdAt","updatedAt"].contains(key) { row.setValue(Date(),forKey:key) }
        }
        row.setValuesForKeys(fields)
        return row
    }
    private func find(_ email:String) throws -> Row? {
        let request = NSFetchRequest<Row>(entityName:"User")
        request.predicate = NSPredicate(format:"email ==[c] %@",email.trimmingCharacters(in:.whitespacesAndNewlines))
        return try context.fetch(request).first
    }
    func register(_ first:String,_ last:String,_ address:String,_ password:String) -> Bool {
        let email = address.trimmingCharacters(in:.whitespacesAndNewlines).lowercased()
        var key:String?
        let ok = save {
            guard Self.validEmail(email), password.count >= 8, !first.isEmpty, !last.isEmpty else { throw LocalIssue("Check all required fields.") }
            guard try find(email) == nil else { throw LocalIssue("Email already registered. Please log in.") }
            let u = add("User",["email":email,"firstName":first,"lastName":last,"role":"participant","accountStatus":"active","authProvider":"local"])
            _ = add("ParticipantProfile",["user":u,"displayName":first+" "+last,"profileStatus":"active"])
            let e = add("StudyEnrollment",["user":u,"enrollmentDate":Date(),"studyWeek":1,"enrollmentStatus":"active"])
            let delivery = Calendar.current.date(byAdding:.day,value:2,to:Date()) ?? Date()
            _ = add("Appointment",["enrollment":e,"title":"Sample delivery","status":"scheduled","appointmentDate":delivery,"appointmentTime":delivery])
            for channel in ["Education","Group Forum","Study Notes"] {
                _ = add("CommunicationChannel",["user":u,"channelName":channel,"status":"active"])
            }
            for (i,title) in ["Explore your reminders","Visit the study channels","Try the practice quiz"].enumerated() {
                _ = add("Tip",["user":u,"releaseWeek":i+1,"title":title,"content":["Open Reminders for your weekly check-in.","Open Chat to explore the three local channels.","Open Trivia to review five practice questions."][i],"status":"active"])
            }
            guard let id = u.value(forKey:"userId") as? UUID else { throw LocalIssue("Missing account ID.") }
            try Credential.store(password,id.uuidString)
            key = id.uuidString
        }
        if !ok, let key { SecItemDelete(Credential.query(key) as CFDictionary) }
        if ok { notice = "Account created. Please log in." }
        return ok
    }
    func login(_ email:String,_ password:String) -> Bool {
        var account:Row?
        var quiz:[Row] = []
        guard save({
            guard let u = try find(email), let id = u.value(forKey:"userId") as? UUID, try Credential.matches(password,id.uuidString) else { throw LocalIssue("Incorrect email or password for this device.") }
            account = u
            let request = NSFetchRequest<Row>(entityName:"TriviaQuestion")
            request.predicate = NSPredicate(format:"category BEGINSWITH %@", "NT42-demo-")
            quiz = try context.fetch(request)
            for (i,item) in Self.quiz.enumerated() where !quiz.contains(where:{$0.str("category") == "NT42-demo-\(i)"}) {
                let q = add("TriviaQuestion",["category":"NT42-demo-\(i)","questionText":item.0,"status":"active"])
                for answer in item.1 { _ = add("TriviaOption",["question":q,"optionText":answer,"isCorrect":answer == item.1.first]) }
                quiz.append(q)
            }
        }) else { return false }
        questions = quiz.sorted{$0.str("category") < $1.str("category")}
        user = account
        return true
    }
    static let quiz = [
        ("Which nutrient helps prevent neural tube defects?",["Folate","Vitamin C","Sodium","Fiber"]),
        ("Which nutrient helps build and repair body tissues?",["Protein","Sodium","Sugar","Water"]),
        ("Which mineral is commonly associated with healthy bones and teeth?",["Calcium","Sodium","Iron","Potassium"]),
        ("Which beverage is generally the basic choice for hydration?",["Water","Soda","Energy drink","Syrup"]),
        ("Which nutrient is a major source of energy for the body?",["Carbohydrates","Water","Minerals","Vitamins"])
    ]
}
