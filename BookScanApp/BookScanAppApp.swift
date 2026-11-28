//
//  BookScanAppApp.swift
//  BookScanApp
//
//  Created by matt on 11/24/26.
//

import SwiftUI

@main
struct BookScanAppApp: App {
    @StateObject private var inventory = BookInventory()
    
    
    
    
    var body: some Scene {
        WindowGroup {
            BookListView()
                .environmentObject(inventory)
            
            
        }
    }
}
