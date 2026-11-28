//
//  ScanView.swift
//  BookScanApp
//
//  Created by matt on 11/27/26.
//

import Foundation
import SwiftUI
import VisionKit
import Vision

struct BarcodeView: UIViewControllerRepresentable {
  
    
    
    var duringScan: (String) -> Void
    

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
        recognizedDataTypes: [.barcode(symbologies: [.ean13])],
        qualityLevel: .balanced,
        recognizesMultipleItems: false,
        isHighFrameRateTrackingEnabled: false,
        isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        return scanner
    }
    
    func updateUIViewController(_ scanner: DataScannerViewController, context: Context) {
        if !scanner.isScanning {
            try? scanner.startScanning()
        }
    }
    
    
    static func dismantleUIViewController(_ scanner: DataScannerViewController, coordinator: Coordinator) {
        scanner.stopScanning()
    }
    func makeCoordinator() -> Coordinator {
        Coordinator(duringScan: duringScan)
    }
    
    @MainActor
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let duringScan: (String) -> Void
        private var hasReported = false
        init(duringScan: @escaping (String) -> Void) {
            self.duringScan = duringScan
        }
        
        func dataScanner(_ dataScanner: DataScannerViewController,
                         didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            guard !hasReported else {return}
            for item in addedItems {
                if case .barcode(let barcode) = item, let code = barcode.payloadStringValue {
                    
                    hasReported = true
                    dataScanner.stopScanning()
                    duringScan(code)
                    return
                }
                
            }
            
        }
        
        
    }
    
}
