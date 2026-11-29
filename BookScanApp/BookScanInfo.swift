//
//  BookScanInfo.swift
//  BookScanApp
//
//  Created by matt on 11/24/26.
//

import Foundation

//struct with id, barcode, title, quantity used in book scan of a book in list
struct BookScanInfo: Codable, Equatable, Identifiable {
    var id = UUID()
    var barcode: String
    var title: String
    var quantity: Int
    
}

//extensions to make sure numbers of books are between 1 and 999 and valid ISBN format
extension BookScanInfo {
    static let mostQuantity = 999
    static let leastQuantity = 1
    
    //makes sure IBSN values start with 978 or 979, numbers only and equals 13 digits
    static func correctISBN(_ text: String) -> Bool {
        let numsOnly = text.allSatisfy { $0.isASCII && $0.isNumber}
        return (text.hasPrefix("979") || (text.hasPrefix("978") && text.count == 13 && numsOnly)  )
            
    }
    
}
