//
//  NetworkConfig.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import Foundation

// MARK: - Network Configuration
// This file ensures proper network configuration for the app
// Make sure to add the following to your Info.plist or project settings:

/*
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
*/

// Or for production, use specific domain exceptions:
/*
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSExceptionDomains</key>
    <dict>
        <key>api.openai.com</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <false/>
            <key>NSExceptionMinimumTLSVersion</key>
            <string>TLSv1.2</string>
        </dict>
        <key>newsdata.io</key>
        <dict>
            <key>NSExceptionAllowsInsecureHTTPLoads</key>
            <false/>
            <key>NSExceptionMinimumTLSVersion</key>
            <string>TLSv1.2</string>
        </dict>
    </dict>
</dict>
*/

struct NetworkConfig {
    static let timeoutInterval: TimeInterval = 30.0
    static let maxRetryAttempts = 3
}
