//
//  BookAddView.swift
//  BookScanApp
//
//  Created by matt on 11/27/26.
//

import SwiftUI
import VisionKit



struct BookAddView: View {
    @EnvironmentObject var inventory: BookInventory
    @Environment(\.dismiss) private var recycle
    
    @State private var textForQuantity = "1"
    @State private var textForTitle = ""
    @State private var textForBarcode = ""
    
    @State private var idOfScanner = UUID()
    @State private var scanMsg: String?
    @State private var showScanForm = false
    @State private var errorForm: String?
    
    private var scannerIsReady: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if showScanForm {
                    formView
                } else {
                    scanView
                }
            }
            .navigationTitle(showScanForm ? "Add a Book" : "Scan a Book")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {recycle() }
                }
                
            }
        }
        
    }
    
    private var scanView: some View {
        VStack(spacing: 10) {
            if !scannerIsReady {
                ContentUnavailableView {
                    Label("Scanner is unavailable", systemImage: "camera.badge.ellipsis")
                } description: {
                    Text("Scanner failure. Enter barcode manually or check permission in Settings")
                } actions: {
                    Button("Enter ISBN manually") {
                        showScanForm = true
                    } .tint(.purple)
                        .buttonStyle(.borderedProminent)
                }
            } else if let message = scanMsg {
                ContentUnavailableView {
                    Label("No scan", systemImage: "barcode.viewfinder")
                } description: {
                    Text(message)
                } actions: {
                    Button("Please try again") {
                        scanMsg = nil
                        idOfScanner = UUID()
                    }
                    .tint(.purple)
                    .buttonStyle(.borderedProminent)
                    Button("Enter ISBN manually") {showScanForm = true}
                }
                
            } else {
                BarcodeView {code in handleScan(code) }
                    .id(idOfScanner)
                Text("Place book barcode in view of scanner")
                    .foregroundStyle(.secondary)
                    .font(.footnote)
                    .padding(.bottom)
            }
        }
        
        .task(id: idOfScanner) {
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            if !Task.isCancelled && !showScanForm && scanMsg == nil && scannerIsReady {
                scanMsg = "No barcode. Try scanning again."
            }
        }
    }
    
    
    private var formView: some View {
        Form {
            Section("Book") {
                TextField("ISBN [13 digits] is ", text: $textForBarcode)
                    .keyboardType(.numberPad)
                TextField("Title (if found is )", text: $textForTitle)
            }
            Section("Quantity amount") {
                TextField("Amount of books[1-999] ", text: $textForQuantity)
                    .keyboardType(.numberPad)
            }
            if let error = errorForm {
                Section {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
            
            Section {
                Button("Scan again") {scanRestart() }
                Button("Add to list") {saveABook() }
            }
        }
    }
    
    private func scanRestart() {
        textForBarcode = ""
        textForTitle = ""
        textForQuantity = "1"
        errorForm = nil
        scanMsg = nil
        idOfScanner = UUID()
        showScanForm = false
    }
    
    private func saveABook() {
        let barcode = textForBarcode.trimmingCharacters(in: .whitespaces)
        let title = textForTitle.trimmingCharacters(in: .whitespaces)
        let amountString = textForQuantity.trimmingCharacters(in: .whitespaces)
        
        guard BookScanInfo.correctISBN(barcode) else {
            errorForm = "Please enter a 13 digit ISBN that is valid starting with 978 or 979"
            return
        }
        guard let quantity = Int(amountString),
              quantity <= BookScanInfo.mostQuantity,
              quantity >= BookScanInfo.leastQuantity else {
            errorForm = "Amount must be a number from 1 to 999"
            return
        }
        inventory.addABook(barcode: barcode, title: title, quantity: quantity)
        recycle()
    }
    
    private func handleScan(_ code:String) {
        if BookScanInfo.correctISBN(code) {
            textForBarcode = code
            showScanForm = true
            errorForm = nil
            scanMsg = nil
            
        } else {
            scanMsg = "Barcode is not a ISBN barcode for a book. Try other barcode"
        }
    }
    
    
 }

