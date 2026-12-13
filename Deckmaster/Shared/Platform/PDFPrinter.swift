import PDFKit
import Foundation
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

enum PDFPrinter {
    static func present(_ pdf: Data, jobName: String, actualSize: Bool) {
        #if canImport(UIKit)
        let controller = UIPrintInteractionController.shared
        let info = UIPrintInfo.printInfo()
        info.outputType = .general
        info.jobName = jobName
        controller.printInfo = info
        controller.printingItem = pdf
        controller.present(animated: true)
        #else
        // Proxies must keep their physical dimensions. A decklist can shrink to fit the paper.
        guard let operation = PDFDocument(data: pdf)?.printOperation(
            for: .shared, scalingMode: actualSize ? .pageScaleNone : .pageScaleDownToFit, autoRotate: false
        ) else { return }
        operation.jobTitle = jobName
        if let window = NSApp.keyWindow {
            operation.runModal(for: window, delegate: nil, didRun: nil, contextInfo: nil)
        } else {
            operation.run()
        }
        #endif
    }
}
