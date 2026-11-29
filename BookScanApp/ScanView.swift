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

//UIView using barcode scanner
struct BarcodeView: UIViewControllerRepresentable {
  
    
    
    var duringScan: (String) -> Void
    

    //looks for ean-13 barcodes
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
    
    //starts camera scanning when view updates
    func updateUIViewController(_ scanner: DataScannerViewController, context: Context) {
        if !scanner.isScanning {
            try? scanner.startScanning()
        }
    }
    
    //stops camera when scanner view ends
    static func dismantleUIViewController(_ scanner: DataScannerViewController, coordinator: Coordinator) {
        scanner.stopScanning()
    }
    //calls duringScan if there is a barcode
    func makeCoordinator() -> Coordinator {
        Coordinator(duringScan: duringScan)
    }
    
    @MainActor
    //class to send data from scanner to SwiftUI
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let duringScan: (String) -> Void
        private var hasReported = false
        //receives barcode text if there is a barcode
        init(duringScan: @escaping (String) -> Void) {
            self.duringScan = duringScan
        }
        
        //scans for a barcode and passes barcode number to duringScan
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
