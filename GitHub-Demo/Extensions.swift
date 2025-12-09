//
//  Extensions.swift
//  GitHub-Demo
//
//  Created by Richard Bakay on 2025.12.08.
//

import SwiftUI

extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                        to: nil, from: nil, for: nil)
    }
}
