//
//  ViewExtensions.swift
//  AINewsApp
//
//  Created by Saif on 9/29/25.
//

import SwiftUI

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    func onTapGestureToHideKeyboard() -> some View {
        self.onTapGesture {
            hideKeyboard()
        }
    }
}

extension Color {
    static let primaryBlue = Color.blue
    static let secondaryGray = Color(.systemGray5)
    static let accentOrange = Color.orange
}
