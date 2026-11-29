//
//  BookEditView.swift
//  BookScanApp
//
//  Created by matt on 11/28/26.
//

import SwiftUI
import Combine

//struct to allow editing of number of books in a row
struct BookEditView: View {
    
    @Environment(\.dismiss) private var recycle
    @EnvironmentObject var inventory: BookInventory
    
    let book: BookScanInfo
    
    @State private var errorForm: String?
    @State private var textForQuantity: String
    
    //initializes with last number of books
    init(book: BookScanInfo) {
        self.book = book
        _textForQuantity = State(initialValue: String(book.quantity))
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Book") {
                    Text(book.title.isEmpty ? "No Title listed" : book.title)
                        .font(.headline)
                    Text("ISBN is \(book.barcode)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Section("Quantity amount") {
                    TextField("Amount of books [1-999]", text: $textForQuantity)
                        .keyboardType(.numberPad)
                }
                //error warning if error
                if let error = errorForm {
                    Section {
                        Text(error)
                            .foregroundStyle(.red)
                            .font(.footnote)
                    }
                }
                Section {
                    //Save button for the amount
                    Button("Save amount") {saveQuantity() }
                }
            }
            .navigationTitle("Edit Amount")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    //Cancel button
                    Button("Cancel") {recycle()}
                }
            }
            
        }
    }
    //makes sure saved amount of books is whole number from 1 to 999
    private func saveQuantity() {
        let amountString = textForQuantity.trimmingCharacters(in: .whitespaces)
        guard let quantity = Int(amountString),
              quantity <= BookScanInfo.mostQuantity,
              quantity >= BookScanInfo.leastQuantity else {
            errorForm = "Amount must be from 1 to 999"
            return
        }
        inventory.changeQuantity(id: book.id, to: quantity)
        recycle()
    }
    
}

