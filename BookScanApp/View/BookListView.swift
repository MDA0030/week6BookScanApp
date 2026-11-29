//
//  BookListView.swift
//  BookScanApp
//
//  Created by matt on 11/24/26.
//

import SwiftUI

// struct for books in vertical list format
struct BookListView: View {
    @EnvironmentObject var inventory: BookInventory
    @State private var showAddedBook = false
    @State private var searchBar = ""
    @State private var editBook: BookScanInfo?
    
    //keeps the number of books in the list
    private var totalBookAmount: Int {
        filteredBookList.reduce(0) { $0 + $1.quantity }
    }
    
    //displays book that it returns
    private var filteredBookList:[BookScanInfo] {
        let text = searchBar.trimmingCharacters(in: .whitespaces)
        if text.isEmpty {
            return inventory.books
        }
        return inventory.books.filter { book in book.barcode.contains(text)
        }
    }
    
    
    
    
    
    var body: some View {
        NavigationStack {
            VStack {
                if let error = inventory.errorMsg {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                        .padding()
                }
                if inventory.books.isEmpty {
                    ContentUnavailableView {
                        Label("No saved books yet", systemImage: "books.vertical")
                    } description: {
                        Text("Tap the + button to scan a book")
                    } actions: {
                        Button("Please scan a book") {showAddedBook = true}
                            .tint(.purple)
                            .buttonStyle(.borderedProminent)
                    }
                } else if filteredBookList.isEmpty {
                    ContentUnavailableView.search(text: searchBar)
                } else {
                    List {
                        ForEach(filteredBookList) { book in bookRow(book) }
                            .onDelete(perform: deleteSwipedBooks)
                    }
                }
            }
            .navigationTitle("Book Scanner")
            .searchable(text: $searchBar, prompt: "Filter by ISBN")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !inventory.books.isEmpty {
                        EditButton()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddedBook = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !inventory.books.isEmpty {
                    totalCopiesBar
                }
            }
            .sheet(isPresented: $showAddedBook) {
                BookAddView()
            }
            .sheet(item: $editBook) {
                book in BookEditView(book: book)
            }
        }
    }
    
    //makes one row of the list
    private func bookRow(_ book: BookScanInfo) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(book.title.isEmpty ? "No Title" : book.title)
                    .font(.headline)
                Text("ISBN\(book.barcode)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text("Amount: \(book.quantity)")
                .font(.subheadline)
                .monospacedDigit()
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            editBook = book
        }
    }
    
    
    //handles deleting a book from the list
    private func deleteSwipedBooks(at offsets: IndexSet) {
        let deleteIds = offsets.map { filteredBookList[$0].id }
        for id in deleteIds {
            inventory.deleteABook(id: id)
        }
    }
    
    //shows number of titles in the list and total number of copies
    private var totalCopiesBar: some View {
        HStack {
            Text("\(filteredBookList.count) titles")
                .foregroundStyle(.secondary)
            Spacer()
            Text("Total copies is: \(totalBookAmount)")
                .font(.headline)
                .monospacedDigit()
        }
        .padding()
        .background(.ultraThinMaterial)
    }
            
            
}
    

