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
//handles changing an amount, adding, deleting or saving
final class BookInventory: ObservableObject {
    @Published var books: [BookScanInfo] = []
    @Published var errorMsg: String?
    
    private let savedBookKey = "savedBooks"
    //loads list of previously saved books if any
    init() {
        loadList()
    }
    

//loads any saved data from list if any
func loadList() {
    guard let data = UserDefaults.standard.data(forKey: savedBookKey) else {return}
    do {
        books = try JSONDecoder().decode([BookScanInfo].self, from: data)
    } catch {
        errorMsg = "Saved Books are unable to be loaded."
    }
}

//saves list through UserDefaults
private func saveList() {
    do {
        let data = try JSONEncoder().encode(books)
        UserDefaults.standard.set(data, forKey: savedBookKey)
    } catch {
        errorMsg = "Changes unable to be saved."
    }
}

//adds a book to list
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
    
//deletes a book from the list
func deleteABook(id: UUID) {
    books.removeAll { $0.id == id }
    saveList()
}
    
    //changes a quantity for a book to a new value
    func changeQuantity(id: UUID, to newQuantity: Int) {
        guard let index = books.firstIndex(where: { $0.id == id}) else {
            return }
        books[index].quantity = newQuantity
        saveList()
    }
    
//sets quantity of a book
func setABookQuantity(id: UUID, to nextQuantity: Int) {
    guard let index = books.firstIndex(where: {$0.id == id}) else {return}
    let limitedList = min(max(nextQuantity, BookScanInfo.leastQuantity),
                          BookScanInfo.mostQuantity)
    books[index].quantity = limitedList
    saveList()
    }

}


