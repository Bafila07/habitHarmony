//
//  AuthManager.swift
//  Habit Building App
//
//  Created by Antigravity on 02/06/26.
//

import Foundation
import FirebaseAuth

class AuthManager {
    static let shared = AuthManager()
    
    private let currentUserEmailKey = "habitHarmony.currentUserEmail"
    
    private init() {}
    
    var currentUser: User? {
        return Auth.auth().currentUser
    }
    
    var isLoggedIn: Bool {
        return currentUser != nil
    }
    
    var currentEmail: String? {
        return currentUser?.email ?? UserDefaults.standard.string(forKey: currentUserEmailKey)
    }
    
    func signUp(email: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        Auth.auth().createUser(withEmail: email, password: password) { authResult, error in
            if let error = error {
                completion(.failure(error))
            } else if let user = authResult?.user {
                UserDefaults.standard.set(email, forKey: self.currentUserEmailKey)
                UserDefaults.standard.set(true, forKey: "isLoggedIn")
                completion(.success(user))
            } else {
                completion(.failure(NSError(domain: "AuthManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unknown error during registration"])))
            }
        }
    }
    
    func logIn(email: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        Auth.auth().signIn(withEmail: email, password: password) { authResult, error in
            if let error = error {
                completion(.failure(error))
            } else if let user = authResult?.user {
                UserDefaults.standard.set(email, forKey: self.currentUserEmailKey)
                UserDefaults.standard.set(true, forKey: "isLoggedIn")
                completion(.success(user))
            } else {
                completion(.failure(NSError(domain: "AuthManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unknown error during login"])))
            }
        }
    }
    
    func logOut() throws {
        try Auth.auth().signOut()
        UserDefaults.standard.removeObject(forKey: currentUserEmailKey)
        UserDefaults.standard.set(false, forKey: "isLoggedIn")
    }
}
