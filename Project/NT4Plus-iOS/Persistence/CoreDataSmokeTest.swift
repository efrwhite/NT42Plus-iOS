import CoreData
import Foundation

/// Synthetic records only. Runs against a disposable SQLite store, never the app store.
@MainActor
enum CoreDataSmokeTest {
    static func run() throws -> String {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("NT42Smoke.sqlite")
        let now = Date()
        var ids: [String: UUID] = [:]
        do {
            let persistence = PersistenceController(storeURL: url)
            if let error = persistence.loadError { throw error }
            let context = persistence.container.viewContext
            var records: [String: NSManagedObject] = [:]
            let objAppointment = NSEntityDescription.insertNewObject(forEntityName: "Appointment", into: context)
            records["Appointment"] = objAppointment
            objAppointment.setValue(now, forKey: "appointmentDate")
            let idAppointment = UUID()
            ids["Appointment"] = idAppointment
            objAppointment.setValue(idAppointment, forKey: "appointmentId")
            objAppointment.setValue(now, forKey: "appointmentTime")
            objAppointment.setValue(now, forKey: "createdAt")
            objAppointment.setValue("mock", forKey: "status")
            objAppointment.setValue("Mock title", forKey: "title")
            objAppointment.setValue(now, forKey: "updatedAt")
            let objCheckIn = NSEntityDescription.insertNewObject(forEntityName: "CheckIn", into: context)
            records["CheckIn"] = objCheckIn
            objCheckIn.setValue(now, forKey: "availableDate")
            let idCheckIn = UUID()
            ids["CheckIn"] = idCheckIn
            objCheckIn.setValue(idCheckIn, forKey: "checkInId")
            objCheckIn.setValue(now, forKey: "createdAt")
            objCheckIn.setValue(now, forKey: "dueDate")
            objCheckIn.setValue("mock", forKey: "status")
            objCheckIn.setValue(Int16(1), forKey: "studyWeek")
            objCheckIn.setValue("Mock title", forKey: "title")
            let objCheckInResponse = NSEntityDescription.insertNewObject(forEntityName: "CheckInResponse", into: context)
            records["CheckInResponse"] = objCheckInResponse
            objCheckInResponse.setValue("{}", forKey: "responseData")
            let idCheckInResponse = UUID()
            ids["CheckInResponse"] = idCheckInResponse
            objCheckInResponse.setValue(idCheckInResponse, forKey: "responseId")
            objCheckInResponse.setValue("mock", forKey: "responseStatus")
            let objCommunicationChannel = NSEntityDescription.insertNewObject(forEntityName: "CommunicationChannel", into: context)
            records["CommunicationChannel"] = objCommunicationChannel
            let idCommunicationChannel = UUID()
            ids["CommunicationChannel"] = idCommunicationChannel
            objCommunicationChannel.setValue(idCommunicationChannel, forKey: "channelId")
            objCommunicationChannel.setValue("Mock channelName", forKey: "channelName")
            objCommunicationChannel.setValue(now, forKey: "createdAt")
            objCommunicationChannel.setValue("mock", forKey: "status")
            objCommunicationChannel.setValue(now, forKey: "updatedAt")
            let objMessage = NSEntityDescription.insertNewObject(forEntityName: "Message", into: context)
            records["Message"] = objMessage
            let idMessage = UUID()
            ids["Message"] = idMessage
            objMessage.setValue(idMessage, forKey: "messageId")
            objMessage.setValue("Mock messageText", forKey: "messageText")
            objMessage.setValue(now, forKey: "sentAt")
            objMessage.setValue("mock", forKey: "status")
            let objParticipantProfile = NSEntityDescription.insertNewObject(forEntityName: "ParticipantProfile", into: context)
            records["ParticipantProfile"] = objParticipantProfile
            objParticipantProfile.setValue(now, forKey: "createdAt")
            objParticipantProfile.setValue("Mock displayName", forKey: "displayName")
            let idParticipantProfile = UUID()
            ids["ParticipantProfile"] = idParticipantProfile
            objParticipantProfile.setValue(idParticipantProfile, forKey: "profileId")
            objParticipantProfile.setValue("mock", forKey: "profileStatus")
            objParticipantProfile.setValue(now, forKey: "updatedAt")
            let objReminder = NSEntityDescription.insertNewObject(forEntityName: "Reminder", into: context)
            records["Reminder"] = objReminder
            objReminder.setValue(now, forKey: "createdAt")
            let idReminder = UUID()
            ids["Reminder"] = idReminder
            objReminder.setValue(idReminder, forKey: "reminderId")
            objReminder.setValue("Mock reminderType", forKey: "reminderType")
            objReminder.setValue(now, forKey: "scheduledDate")
            objReminder.setValue("mock", forKey: "status")
            objReminder.setValue("Mock title", forKey: "title")
            let objStudyEnrollment = NSEntityDescription.insertNewObject(forEntityName: "StudyEnrollment", into: context)
            records["StudyEnrollment"] = objStudyEnrollment
            objStudyEnrollment.setValue(now, forKey: "createdAt")
            objStudyEnrollment.setValue(now, forKey: "enrollmentDate")
            let idStudyEnrollment = UUID()
            ids["StudyEnrollment"] = idStudyEnrollment
            objStudyEnrollment.setValue(idStudyEnrollment, forKey: "enrollmentId")
            objStudyEnrollment.setValue("mock", forKey: "enrollmentStatus")
            objStudyEnrollment.setValue(now, forKey: "updatedAt")
            let objTip = NSEntityDescription.insertNewObject(forEntityName: "Tip", into: context)
            records["Tip"] = objTip
            objTip.setValue("Mock content", forKey: "content")
            objTip.setValue(now, forKey: "createdAt")
            objTip.setValue(Int16(1), forKey: "releaseWeek")
            objTip.setValue("mock", forKey: "status")
            let idTip = UUID()
            ids["Tip"] = idTip
            objTip.setValue(idTip, forKey: "tipId")
            objTip.setValue("Mock title", forKey: "title")
            objTip.setValue(now, forKey: "updatedAt")
            let objTriviaOption = NSEntityDescription.insertNewObject(forEntityName: "TriviaOption", into: context)
            records["TriviaOption"] = objTriviaOption
            objTriviaOption.setValue(now, forKey: "createdAt")
            objTriviaOption.setValue(true, forKey: "isCorrect")
            let idTriviaOption = UUID()
            ids["TriviaOption"] = idTriviaOption
            objTriviaOption.setValue(idTriviaOption, forKey: "optionId")
            objTriviaOption.setValue("Mock optionText", forKey: "optionText")
            objTriviaOption.setValue(now, forKey: "updatedAt")
            let objTriviaQuestion = NSEntityDescription.insertNewObject(forEntityName: "TriviaQuestion", into: context)
            records["TriviaQuestion"] = objTriviaQuestion
            objTriviaQuestion.setValue("Mock category", forKey: "category")
            objTriviaQuestion.setValue(now, forKey: "createdAt")
            let idTriviaQuestion = UUID()
            ids["TriviaQuestion"] = idTriviaQuestion
            objTriviaQuestion.setValue(idTriviaQuestion, forKey: "questionId")
            objTriviaQuestion.setValue("Mock questionText", forKey: "questionText")
            objTriviaQuestion.setValue("mock", forKey: "status")
            objTriviaQuestion.setValue(now, forKey: "updatedAt")
            let objTriviaResponse = NSEntityDescription.insertNewObject(forEntityName: "TriviaResponse", into: context)
            records["TriviaResponse"] = objTriviaResponse
            objTriviaResponse.setValue(now, forKey: "createdAt")
            objTriviaResponse.setValue(true, forKey: "isCorrect")
            let idTriviaResponse = UUID()
            ids["TriviaResponse"] = idTriviaResponse
            objTriviaResponse.setValue(idTriviaResponse, forKey: "responseId")
            let objUser = NSEntityDescription.insertNewObject(forEntityName: "User", into: context)
            records["User"] = objUser
            objUser.setValue("mock", forKey: "accountStatus")
            objUser.setValue("mock", forKey: "authProvider")
            objUser.setValue(now, forKey: "createdAt")
            objUser.setValue("nt42-smoke@example.invalid", forKey: "email")
            objUser.setValue("Test", forKey: "firstName")
            objUser.setValue("Participant", forKey: "lastName")
            objUser.setValue("participant", forKey: "role")
            objUser.setValue(now, forKey: "updatedAt")
            let idUser = UUID()
            ids["User"] = idUser
            objUser.setValue(idUser, forKey: "userId")
            objAppointment.setValue(objStudyEnrollment, forKey: "enrollment")
            objCheckIn.setValue(objStudyEnrollment, forKey: "enrollment")
            objCheckInResponse.setValue(objCheckIn, forKey: "checkIn")
            objCheckInResponse.setValue(objUser, forKey: "user")
            objCommunicationChannel.setValue(objUser, forKey: "user")
            objMessage.setValue(objCommunicationChannel, forKey: "channel")
            objMessage.setValue(objUser, forKey: "sender")
            objParticipantProfile.setValue(objUser, forKey: "user")
            objReminder.setValue(objStudyEnrollment, forKey: "enrollment")
            objStudyEnrollment.setValue(objUser, forKey: "user")
            objTip.setValue(objUser, forKey: "user")
            objTriviaOption.setValue(objTriviaQuestion, forKey: "question")
            objTriviaResponse.setValue(objTriviaOption, forKey: "option")
            objTriviaResponse.setValue(objUser, forKey: "user")
            objUser.setValue(objParticipantProfile, forKey: "profile")
            try context.save()
            context.reset()
            for store in persistence.container.persistentStoreCoordinator.persistentStores {
                try persistence.container.persistentStoreCoordinator.remove(store)
            }
        }
        let reopened = PersistenceController(storeURL: url)
        if let error = reopened.loadError { throw error }
        let context = reopened.container.viewContext
        var fetched: [String: NSManagedObject] = [:]
        for (entity, id) in ids {
            let request = NSFetchRequest<NSManagedObject>(entityName: entity)
            let rows = try context.fetch(request)
            guard rows.count == 1, let row = rows.first,
                  let idAttribute = row.entity.uniquenessConstraints.first?.first as? String,
                  row.value(forKey: idAttribute) as? UUID == id else {
                throw failure("Fetch or identity mismatch: \(entity)")
            }
            fetched[entity] = row
        }
        guard (fetched["Appointment"]!.value(forKey: "enrollment") as? NSManagedObject)?.objectID == fetched["StudyEnrollment"]!.objectID else { throw failure("Relationship Appointment.enrollment") }
        guard (fetched["CheckIn"]!.value(forKey: "enrollment") as? NSManagedObject)?.objectID == fetched["StudyEnrollment"]!.objectID else { throw failure("Relationship CheckIn.enrollment") }
        guard (fetched["CheckIn"]!.value(forKey: "responses") as? NSSet)?.contains(fetched["CheckInResponse"]!) == true else { throw failure("Relationship CheckIn.responses") }
        guard (fetched["CheckInResponse"]!.value(forKey: "checkIn") as? NSManagedObject)?.objectID == fetched["CheckIn"]!.objectID else { throw failure("Relationship CheckInResponse.checkIn") }
        guard (fetched["CheckInResponse"]!.value(forKey: "user") as? NSManagedObject)?.objectID == fetched["User"]!.objectID else { throw failure("Relationship CheckInResponse.user") }
        guard (fetched["CommunicationChannel"]!.value(forKey: "messages") as? NSSet)?.contains(fetched["Message"]!) == true else { throw failure("Relationship CommunicationChannel.messages") }
        guard (fetched["CommunicationChannel"]!.value(forKey: "user") as? NSManagedObject)?.objectID == fetched["User"]!.objectID else { throw failure("Relationship CommunicationChannel.user") }
        guard (fetched["Message"]!.value(forKey: "channel") as? NSManagedObject)?.objectID == fetched["CommunicationChannel"]!.objectID else { throw failure("Relationship Message.channel") }
        guard (fetched["Message"]!.value(forKey: "sender") as? NSManagedObject)?.objectID == fetched["User"]!.objectID else { throw failure("Relationship Message.sender") }
        guard (fetched["ParticipantProfile"]!.value(forKey: "user") as? NSManagedObject)?.objectID == fetched["User"]!.objectID else { throw failure("Relationship ParticipantProfile.user") }
        guard (fetched["Reminder"]!.value(forKey: "enrollment") as? NSManagedObject)?.objectID == fetched["StudyEnrollment"]!.objectID else { throw failure("Relationship Reminder.enrollment") }
        guard (fetched["StudyEnrollment"]!.value(forKey: "appointments") as? NSSet)?.contains(fetched["Appointment"]!) == true else { throw failure("Relationship StudyEnrollment.appointments") }
        guard (fetched["StudyEnrollment"]!.value(forKey: "checkIns") as? NSSet)?.contains(fetched["CheckIn"]!) == true else { throw failure("Relationship StudyEnrollment.checkIns") }
        guard (fetched["StudyEnrollment"]!.value(forKey: "reminders") as? NSSet)?.contains(fetched["Reminder"]!) == true else { throw failure("Relationship StudyEnrollment.reminders") }
        guard (fetched["StudyEnrollment"]!.value(forKey: "user") as? NSManagedObject)?.objectID == fetched["User"]!.objectID else { throw failure("Relationship StudyEnrollment.user") }
        guard (fetched["Tip"]!.value(forKey: "user") as? NSManagedObject)?.objectID == fetched["User"]!.objectID else { throw failure("Relationship Tip.user") }
        guard (fetched["TriviaOption"]!.value(forKey: "question") as? NSManagedObject)?.objectID == fetched["TriviaQuestion"]!.objectID else { throw failure("Relationship TriviaOption.question") }
        guard (fetched["TriviaOption"]!.value(forKey: "responses") as? NSSet)?.contains(fetched["TriviaResponse"]!) == true else { throw failure("Relationship TriviaOption.responses") }
        guard (fetched["TriviaQuestion"]!.value(forKey: "options") as? NSSet)?.contains(fetched["TriviaOption"]!) == true else { throw failure("Relationship TriviaQuestion.options") }
        guard (fetched["TriviaResponse"]!.value(forKey: "option") as? NSManagedObject)?.objectID == fetched["TriviaOption"]!.objectID else { throw failure("Relationship TriviaResponse.option") }
        guard (fetched["TriviaResponse"]!.value(forKey: "user") as? NSManagedObject)?.objectID == fetched["User"]!.objectID else { throw failure("Relationship TriviaResponse.user") }
        guard (fetched["User"]!.value(forKey: "channels") as? NSSet)?.contains(fetched["CommunicationChannel"]!) == true else { throw failure("Relationship User.channels") }
        guard (fetched["User"]!.value(forKey: "checkInResponses") as? NSSet)?.contains(fetched["CheckInResponse"]!) == true else { throw failure("Relationship User.checkInResponses") }
        guard (fetched["User"]!.value(forKey: "enrollments") as? NSSet)?.contains(fetched["StudyEnrollment"]!) == true else { throw failure("Relationship User.enrollments") }
        guard (fetched["User"]!.value(forKey: "profile") as? NSManagedObject)?.objectID == fetched["ParticipantProfile"]!.objectID else { throw failure("Relationship User.profile") }
        guard (fetched["User"]!.value(forKey: "sentMessages") as? NSSet)?.contains(fetched["Message"]!) == true else { throw failure("Relationship User.sentMessages") }
        guard (fetched["User"]!.value(forKey: "tips") as? NSSet)?.contains(fetched["Tip"]!) == true else { throw failure("Relationship User.tips") }
        guard (fetched["User"]!.value(forKey: "triviaResponses") as? NSSet)?.contains(fetched["TriviaResponse"]!) == true else { throw failure("Relationship User.triviaResponses") }
        context.reset()
        for store in reopened.container.persistentStoreCoordinator.persistentStores {
            try reopened.container.persistentStoreCoordinator.remove(store)
        }
        return "PASS: saved and re-fetched 13 synthetic entities; verified 28 relationships after reopening SQLite."
    }

    private static func failure(_ message: String) -> NSError {
        NSError(domain: "NT42.CoreDataSmokeTest", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
