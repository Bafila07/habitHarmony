//
//  FirestoreManager.swift
//  Habit Building App
//
//  Created by Antigravity on 02/06/26.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

class FirestoreManager {
    static let shared = FirestoreManager()
    
    private let db: Firestore
    
    private init() {
        let settings = FirestoreSettings()
        // Native offline caching/persistence is enabled by default in Firestore iOS SDK,
        // but we explicitly define it for clean architectural transparency.
        settings.isPersistenceEnabled = true
        db = Firestore.firestore()
        db.settings = settings
    }
    
    // MARK: - User Profile Sync
    func saveUserProfile(
        uid: String,
        email: String,
        name: String,
        dob: Date?,
        gender: String,
        childName: String,
        childDob: Date?,
        childGender: String,
        childrenCount: Int,
        language: String,
        completion: @escaping (Bool) -> Void
    ) {
        let profileData: [String: Any] = [
            "email": email,
            "fullName": name,
            "dob": dob?.timeIntervalSince1970 ?? NSNull(),
            "gender": gender,
            "childName": childName,
            "childDob": childDob?.timeIntervalSince1970 ?? NSNull(),
            "childGender": childGender,
            "childrenCount": childrenCount,
            "language": language,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        db.collection("users").document(uid).setData(profileData, merge: true) { error in
            if let error = error {
                print("Error saving Firestore user profile: \(error.localizedDescription)")
                completion(false)
            } else {
                completion(true)
            }
        }
    }
    
    func fetchUserProfile(uid: String, completion: @escaping (UserProfile?) -> Void) {
        db.collection("users").document(uid).getDocument { document, error in
            guard let document = document, document.exists, let data = document.data() else {
                completion(nil)
                return
            }
            
            let email = data["email"] as? String ?? ""
            let name = data["fullName"] as? String ?? "Parent"
            let gender = data["gender"] as? String ?? "Parent"
            let childName = data["childName"] as? String ?? ""
            let childGender = data["childGender"] as? String ?? ""
            let childrenCount = data["childrenCount"] as? Int ?? 0
            let language = data["language"] as? String ?? "English"
            
            var dob: Date? = nil
            if let dobDouble = data["dob"] as? Double {
                dob = Date(timeIntervalSince1970: dobDouble)
            }
            
            var childDob: Date? = nil
            if let childDobDouble = data["childDob"] as? Double {
                childDob = Date(timeIntervalSince1970: childDobDouble)
            }
            
            let profile = UserProfile(
                name: name,
                email: email,
                dateOfBirth: dob,
                gender: gender,
                childName: childName,
                childDateOfBirth: childDob,
                childGender: childGender,
                childrenCount: childrenCount,
                language: language
            )
            completion(profile)
        }
    }
    
    // MARK: - Habit Sync
    func syncUserHabit(userId: String, habit: UserHabit) {
        let habitData: [String: Any] = [
            "id": habit.id,
            "templateId": habit.templateId ?? NSNull(),
            "title": habit.title,
            "icon": habit.icon,
            "startDate": habit.startDate.timeIntervalSince1970,
            "endDate": habit.endDate?.timeIntervalSince1970 ?? NSNull(),
            "frequency": habit.frequency.map(String.init).joined(separator: ","),
            "createdBy": habit.createdBy,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        db.collection("users").document(userId).collection("habits").document(habit.id).setData(habitData, merge: true)
    }
    
    func deleteUserHabit(userId: String, habitId: String) {
        db.collection("users").document(userId).collection("habits").document(habitId).delete()
    }
    
    // MARK: - Habit Log Sync
    func syncHabitLog(userId: String, log: HabitLog) {
        let logData: [String: Any] = [
            "id": log.id.uuidString,
            "habitId": log.habitId,
            "dateValue": log.date.timeIntervalSince1970,
            "status": log.status.rawValue,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        db.collection("users").document(userId).collection("logs").document(log.id.uuidString).setData(logData, merge: true)
    }
    
    // MARK: - Sync Initial Fetch/Pull
    func downloadAndMergeHabits(userId: String, completion: @escaping () -> Void) {
        db.collection("users").document(userId).collection("habits").getDocuments { snapshot, error in
            guard let documents = snapshot?.documents else {
                completion()
                return
            }
            
            for doc in documents {
                let data = doc.data()
                guard let id = data["id"] as? String,
                      let title = data["title"] as? String,
                      let icon = data["icon"] as? String,
                      let startDateDouble = data["startDate"] as? Double else {
                    continue
                }
                
                let templateId = data["templateId"] as? String
                let startDate = Date(timeIntervalSince1970: startDateDouble)
                
                var endDate: Date? = nil
                if let endDateDouble = data["endDate"] as? Double {
                    endDate = Date(timeIntervalSince1970: endDateDouble)
                }
                
                let freqString = data["frequency"] as? String ?? ""
                let frequency = freqString.split(separator: ",").compactMap { Int($0) }
                let createdBy = data["createdBy"] as? String ?? ""
                
                let habit = UserHabit(
                    id: id,
                    templateId: templateId,
                    title: title,
                    icon: icon,
                    startDate: startDate,
                    endDate: endDate,
                    frequency: frequency,
                    createdBy: createdBy
                )
                
                HabitPersistenceManager.shared.upsertUserHabit(habit)
            }
            
            // Now pull logs
            self.db.collection("users").document(userId).collection("logs").getDocuments { logSnapshot, _ in
                guard let logDocs = logSnapshot?.documents else {
                    completion()
                    return
                }
                
                for doc in logDocs {
                    let data = doc.data()
                    guard let idString = data["id"] as? String,
                          let id = UUID(uuidString: idString),
                          let habitId = data["habitId"] as? String,
                          let dateDouble = data["dateValue"] as? Double,
                          let statusRaw = data["status"] as? String,
                          let status = HabitStatus(rawValue: statusRaw) else {
                        continue
                    }
                    
                    let log = HabitLog(
                        id: id,
                        habitId: habitId,
                        date: Date(timeIntervalSince1970: dateDouble),
                        status: status
                    )
                    
                    HabitPersistenceManager.shared.upsertHabitLog(log)
                }
                
                completion()
            }
        }
    }
    
    // MARK: - Memory Sync
    func syncMemory(userId: String, memory: MemoryModel) {
        let memoryData: [String: Any] = [
            "id": memory.id.uuidString,
            "title": memory.title,
            "tag": memory.tag,
            "details": memory.details,
            "date": memory.date.timeIntervalSince1970,
            "imageData": memory.imageData.base64EncodedString(),
            "source": memory.source.rawValue,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        db.collection("users").document(userId).collection("memories").document(memory.id.uuidString).setData(memoryData, merge: true)
    }
    
    func deleteMemory(userId: String, memoryId: String) {
        db.collection("users").document(userId).collection("memories").document(memoryId).delete()
    }
}
