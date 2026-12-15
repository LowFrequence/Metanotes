import CoreGraphics

struct AppSurfaceGeometry {
    let dropZone: CGRect
    let filePanel: CGRect
    let nextPanel: CGRect
}

struct ColumnsMappingGeometry {
    let mappingSurface: CGRect
    let mappingContent: CGRect
    let columnMiniPanelRow: CGSize
    let sourceDropField: CGSize
}

struct QAutoFillGeometry {
    let surface: CGRect
    let content: CGRect
}

enum AppGeometry {
    static let nativeScale: CGFloat = 1.3

    static let baseWindowSize = CGSize(width: 506, height: 420.192)
    static let baseWindowBar = CGRect(x: 0, y: 0, width: 506, height: 46.221)
    static let baseBody = CGRect(x: 0, y: 46.221, width: 506, height: 373.971)

    static let nativeWindowSize = CGSize(
        width: baseWindowSize.width * nativeScale,
        height: baseWindowSize.height * nativeScale
    )
    static let nativeWindowBar = scale(baseWindowBar)
    static let nativeBody = scale(baseBody)

    static let baseAddFiles = AppSurfaceGeometry(
        dropZone: CGRect(x: 14.17, y: 64.44, width: 174.06, height: 331.46),
        filePanel: CGRect(x: 223.65, y: 64.44, width: 261.10, height: 228.71),
        nextPanel: CGRect(x: 223.65, y: 316.35, width: 261.10, height: 79.55)
    )

    static let nativeAddFiles = AppSurfaceGeometry(
        dropZone: scale(baseAddFiles.dropZone),
        filePanel: scale(baseAddFiles.filePanel),
        nextPanel: scale(baseAddFiles.nextPanel)
    )

    static let baseReviewFiles = baseAddFiles
    static let nativeReviewFiles = nativeAddFiles

    static let baseColumnsMapping = ColumnsMappingGeometry(
        mappingSurface: CGRect(x: 35.42, y: 71.52, width: 435.16, height: 323.37),
        mappingContent: CGRect(x: 57.18, y: 88.93, width: 391.64, height: 288.56),
        columnMiniPanelRow: CGSize(width: 391.64, height: 21),
        sourceDropField: CGSize(width: 165.21, height: 13)
    )

    static let nativeColumnsMapping = ColumnsMappingGeometry(
        mappingSurface: scale(baseColumnsMapping.mappingSurface),
        mappingContent: scale(baseColumnsMapping.mappingContent),
        columnMiniPanelRow: scale(baseColumnsMapping.columnMiniPanelRow),
        sourceDropField: scale(baseColumnsMapping.sourceDropField)
    )
    static let nativeColumnsMappingInset = CGSize(
        width: nativeColumnsMapping.mappingSurface.width * 0.05,
        height: nativeColumnsMapping.mappingSurface.width * 0.045
    )

    static let baseQAutoFill = QAutoFillGeometry(
        surface: CGRect(x: 35.42, y: 71.52, width: 435.16, height: 323.37),
        content: CGRect(x: 57.18, y: 91.10, width: 391.64, height: 284.21)
    )

    static let nativeQAutoFill = QAutoFillGeometry(
        surface: scale(baseQAutoFill.surface),
        content: scale(baseQAutoFill.content)
    )
    static let nativeQAutoFillInset = CGSize(
        width: nativeQAutoFill.surface.width * 0.05,
        height: nativeQAutoFill.surface.width * 0.045
    )

    static let baseGenerateVerify = CGRect(x: 35.42, y: 71.52, width: 435.16, height: 323.37)
    static let nativeGenerateVerify = scale(baseGenerateVerify)
    static let nativeGenerateVerifyInset = CGSize(
        width: nativeGenerateVerify.width * 0.05,
        height: nativeGenerateVerify.width * 0.045
    )

    static let baseSaveExport = CGRect(x: 35.42, y: 71.52, width: 435.16, height: 323.37)
    static let nativeSaveExport = scale(baseSaveExport)
    static let nativeSaveExportInset = CGSize(
        width: nativeSaveExport.width * 0.05,
        height: nativeSaveExport.width * 0.045
    )

    // Stage 2G and 2H share one content split so the vertical groove remains fixed between states.
    static let workflowSummaryFraction: CGFloat = 0.9
    static let workflowReportFraction: CGFloat = 1.1

    static func scale(_ value: CGRect) -> CGRect {
        CGRect(
            x: value.origin.x * nativeScale,
            y: value.origin.y * nativeScale,
            width: value.size.width * nativeScale,
            height: value.size.height * nativeScale
        )
    }

    static func scale(_ value: CGSize) -> CGSize {
        CGSize(width: value.width * nativeScale, height: value.height * nativeScale)
    }

    static func bodyLocalRect(_ appRect: CGRect) -> CGRect {
        CGRect(
            x: appRect.origin.x,
            y: appRect.origin.y - nativeBody.minY,
            width: appRect.width,
            height: appRect.height
        )
    }
}
