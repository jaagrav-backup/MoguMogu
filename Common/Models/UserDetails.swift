//
//  UserDetails.swift
//  MoguMogu
//
//  Created by Jaagrav Seal on 24/03/26.
//

import Foundation
import Combine

final class UserDetails: ObservableObject {

    // MARK: - App Group UserDefaults (shared with widget extension)
    private static let appGroupSuite = "group.com.jaagrav.MoguMogu"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroupSuite)
    }

    // MARK: - UserDefaults keys
    private enum Keys {
        static let name       = "userName"
        static let birthday   = "userBirthday"
        static let firstDate  = "firstDate"    // must match RelationshipSpanShared
        static let gender     = "userGender"
        static let age        = "userAge"
        static let partnerName = "userPartnerName"
    }

    // MARK: - Published properties (drive the UI)
    @Published var name: String        = ""
    @Published var birthday: Date      = Date()
    @Published var firstDate: Date     = Date()

    // Non-displayed supplementary fields kept for future use
    var gender: String?
    var age: Int?
    var partnerName: String?

    // MARK: - Init
    init(name: String = "", birthday: Date = Date(), firstDate: Date = Date()) {
        self.name      = name
        self.birthday  = birthday
        self.firstDate = firstDate
    }

    // MARK: - Load from UserDefaults
    /// Returns a new UserDetails populated from the shared App Group UserDefaults.
    static func load() -> UserDetails {
        let ud = UserDetails()
        let fmt = ISO8601DateFormatter()

        ud.name = defaults?.string(forKey: Keys.name) ?? ""

        if let iso = defaults?.string(forKey: Keys.birthday),
           let date = fmt.date(from: iso) {
            ud.birthday = date
        }

        if let iso = defaults?.string(forKey: Keys.firstDate),
           let date = fmt.date(from: iso) {
            ud.firstDate = date
        }

        ud.gender      = defaults?.string(forKey: Keys.gender)
        ud.partnerName = defaults?.string(forKey: Keys.partnerName)
        if let a = defaults?.object(forKey: Keys.age) as? Int { ud.age = a }

        return ud
    }

    // MARK: - Save to UserDefaults
    func save() {
        let fmt = ISO8601DateFormatter()
        UserDetails.defaults?.set(name,                        forKey: Keys.name)
        UserDetails.defaults?.set(fmt.string(from: birthday),  forKey: Keys.birthday)
        UserDetails.defaults?.set(fmt.string(from: firstDate), forKey: Keys.firstDate)
        if let g = gender      { UserDetails.defaults?.set(g,  forKey: Keys.gender) }
        if let a = age         { UserDetails.defaults?.set(a,  forKey: Keys.age) }
        if let p = partnerName { UserDetails.defaults?.set(p,  forKey: Keys.partnerName) }
    }

    // MARK: - Clear from UserDefaults
    func clear() {
        name      = ""
        birthday  = Date()
        firstDate = Date()
        gender    = nil
        age       = nil
        partnerName = nil

        [Keys.name, Keys.birthday, Keys.firstDate,
         Keys.gender, Keys.age, Keys.partnerName].forEach {
            UserDetails.defaults?.removeObject(forKey: $0)
        }
    }

    // MARK: - Widget convenience helper
    /// Reads only firstDate from UserDefaults — safe to call from the widget extension.
    static func loadFirstDate() -> Date? {
        guard let iso = defaults?.string(forKey: Keys.firstDate) else { return nil }
        return ISO8601DateFormatter().date(from: iso)
    }
}
