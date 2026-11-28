//
//  BookInventory.swift
//  BookScanApp
//
//  Created by matt on 11/24/26.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class BookInventory: ObservableObject {
    @Published var books: [BookScanInfo] = []
    @Published var errorMsg: String?
    
    private let savedBookKey = "savedBooks"
    init() {
        loadList()
    }
    


func loadList() {
    guard let data = UserDefaults.standard.data(forKey: savedBookKey) else {return}
    do {
        books = try JSONDecoder().decode([BookScanInfo].self, from: data)
    } catch {
        errorMsg = "Saved Books are unable to be loaded."
    }
}

private func saveList() {
    do {
        let data = try JSONEncoder().encode(books)
        UserDefaults.standard.set(data, forKey: savedBookKey)
    } catch {
        errorMsg = "Changes unable to be saved."
    }
}

func addABook(barcode: String, title: String, quantity: Int) {
    if let index = books.firstIndex(where: {$0.barcode == barcode}) {
        let nextQuantity = books[index].quantity + quantity
        books[index].quantity = min(nextQuantity, BookScanInfo.mostQuantity)
        if books[index].title.isEmpty && !title.isEmpty {
            books[index].title = title
        }
        
    } else {
        books.append(BookScanInfo(barcode: barcode, title: title, quantity: quantity))
    }
    saveList()
}
    
func deleteABook(id: UUID) {
    books.removeAll { $0.id == id }
    saveList()
}
    
func setABookQuantity(id: UUID, to nextQuantity: Int) {
    guard let index = books.firstIndex(where: {$0.id == id}) else {return}
    let limitedList = min(max(nextQuantity, BookScanInfo.leastQuantity),
                          BookScanInfo.mostQuantity)
    books[index].quantity = limitedList
    saveList()
    }

}


