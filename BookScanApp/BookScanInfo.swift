//
//  BookScanInfo.swift
//  BookScanApp
//
//  Created by matt on 11/24/26.
//

import Foundation

struct BookScanInfo: Codable, Equatable, Identifiable {
    var id = UUID()
    var barcode: String
    var title: String
    var quantity: Int
    
}

extension BookScanInfo {
    static let mostQuantity = 500
    static let leastQuantity = 1
    
    static func correctISBN(_ text: String) -> Bool {
        let numsOnly = text.allSatisfy { $0.isASCII && $0.isNumber}
        return (text.hasPrefix("979") || (text.hasPrefix("978") && text.count == 13 && numsOnly)  )
            
    }
    
}
