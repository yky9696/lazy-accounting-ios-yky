import Foundation
import Vision
import UIKit
import Combine

@MainActor
class OCRService: ObservableObject {
    static let shared = OCRService()

    @Published var isProcessing = false
    @Published var recognizedText = ""

    nonisolated private init() {}

    func recognizeText(from image: UIImage) async throws -> String {
        guard let cgImage = image.cgImage else {
            throw OCRError.invalidImage
        }

        isProcessing = true
        defer { isProcessing = false }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    continuation.resume(returning: "")
                    return
                }

                let text = observations.compactMap { observation in
                    observation.topCandidates(1).first?.string
                }.joined(separator: "\n")

                Task { @MainActor in
                    self.recognizedText = text
                }
                continuation.resume(returning: text)
            }

            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["zh-Hans", "zh-Hant", "en"]
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    func recognizeAndParse(from image: UIImage) async throws -> ParsedExpenseResult {
        let text = try await recognizeText(from: image)
        guard !text.isEmpty else {
            throw OCRError.noTextFound
        }
        let results = try AIService.shared.parseLocallyMultiple(from: text)
        return results.first ?? ParsedExpenseResult(
            amount: nil,
            category: "其他",
            note: text,
            date: nil,
            isIncome: false
        )
    }
}

enum OCRError: LocalizedError {
    case invalidImage
    case noTextFound
    case processingFailed

    var errorDescription: String? {
        switch self {
        case .invalidImage: return "无效的图片"
        case .noTextFound: return "未识别到文字"
        case .processingFailed: return "识别处理失败"
        }
    }
}
