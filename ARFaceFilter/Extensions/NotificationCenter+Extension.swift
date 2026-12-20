//
//  NotificationCenter+Extension.swift
//  AR-Face Filter
//
//  Created by Shahriar Robin on 21/9/25.
//

import Foundation

extension Notification.Name {
    static var appleLoginSuccess: Notification.Name {
        return .init(rawValue: "com.user.appleLogin.success") }
    static var logoutSuccess: Notification.Name {
        return .init(rawValue: "com.user.logoutOrDeleteAccount.success") }
    static var channelKickOffSuccess: Notification.Name {
        return .init(rawValue: "com.user.channelKickOff.success") }
    static var channelExitSuccess: Notification.Name {
        return .init(rawValue: "com.user.channelExit.success") }
    static var guestToAppleLoginSuccess: Notification.Name {
        return .init(rawValue: "com.user.guestToAppleLogin.success") }
}
