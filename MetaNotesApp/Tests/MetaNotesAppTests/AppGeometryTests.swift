import XCTest
@testable import MetaNotesApp

final class AppGeometryTests: XCTestCase {
    func testNativeWindowIsDerivedFromLockedBaseWindow() {
        XCTAssertEqual(AppGeometry.nativeWindowSize.width, 657.8, accuracy: 0.001)
        XCTAssertEqual(AppGeometry.nativeWindowSize.height, 546.2496, accuracy: 0.001)
        XCTAssertEqual(AppGeometry.nativeWindowBar.height, 60.0873, accuracy: 0.001)
        XCTAssertEqual(AppGeometry.nativeBody.height, 486.1623, accuracy: 0.001)
    }

    func testAddFilesPanelsUseAppOnlyCoordinatesInsideBody() {
        let geometry = AppGeometry.nativeAddFiles
        let dropZone = AppGeometry.bodyLocalRect(geometry.dropZone)
        let filePanel = AppGeometry.bodyLocalRect(geometry.filePanel)
        let nextPanel = AppGeometry.bodyLocalRect(geometry.nextPanel)

        XCTAssertEqual(dropZone.minX, 18.421, accuracy: 0.001)
        XCTAssertEqual(dropZone.minY, 23.6847, accuracy: 0.001)
        XCTAssertEqual(dropZone.width, 226.278, accuracy: 0.001)
        XCTAssertEqual(dropZone.height, 430.898, accuracy: 0.001)

        XCTAssertEqual(filePanel.minX, 290.745, accuracy: 0.001)
        XCTAssertEqual(filePanel.minY, 23.6847, accuracy: 0.001)
        XCTAssertEqual(filePanel.width, 339.43, accuracy: 0.001)
        XCTAssertEqual(filePanel.height, 297.323, accuracy: 0.001)

        XCTAssertEqual(nextPanel.minX, 290.745, accuracy: 0.001)
        XCTAssertEqual(nextPanel.minY, 351.1677, accuracy: 0.001)
        XCTAssertEqual(nextPanel.width, 339.43, accuracy: 0.001)
        XCTAssertEqual(nextPanel.height, 103.415, accuracy: 0.001)

        XCTAssertEqual(dropZone.minY, filePanel.minY, accuracy: 0.001)
        XCTAssertEqual(dropZone.maxY, nextPanel.maxY, accuracy: 0.001)
    }

    func testBaseAndNativeGeometryShareTheSameScaleRule() {
        XCTAssertEqual(
            AppGeometry.nativeAddFiles.dropZone.width,
            AppGeometry.baseAddFiles.dropZone.width * AppGeometry.nativeScale,
            accuracy: 0.001
        )
        XCTAssertEqual(
            AppGeometry.nativeAddFiles.filePanel.height,
            AppGeometry.baseAddFiles.filePanel.height * AppGeometry.nativeScale,
            accuracy: 0.001
        )
        XCTAssertEqual(
            AppGeometry.nativeAddFiles.nextPanel.minY,
            AppGeometry.baseAddFiles.nextPanel.minY * AppGeometry.nativeScale,
            accuracy: 0.001
        )
    }

    func testFoundationInterfacesUseTheLockedAppOnlySurface() {
        let expected = AppGeometry.nativeColumnsMapping.mappingSurface

        XCTAssertEqual(AppGeometry.nativeQAutoFill.surface, expected)
        XCTAssertEqual(AppGeometry.nativeGenerateVerify, expected)
        XCTAssertEqual(AppGeometry.nativeSaveExport, expected)

        let bodyLocal = AppGeometry.bodyLocalRect(expected)
        XCTAssertEqual(bodyLocal.minX, 46.046, accuracy: 0.001)
        XCTAssertEqual(bodyLocal.minY, 32.8887, accuracy: 0.001)
        XCTAssertEqual(bodyLocal.width, 565.708, accuracy: 0.001)
        XCTAssertEqual(bodyLocal.height, 420.381, accuracy: 0.001)
    }

    func testWorkflowInterfacesShareTheVerticalActionBarInset() {
        XCTAssertEqual(AppGeometry.nativeColumnsMappingInset.width, 28.2854, accuracy: 0.001)
        XCTAssertEqual(AppGeometry.nativeColumnsMappingInset.height, 25.4569, accuracy: 0.001)
        XCTAssertEqual(AppGeometry.nativeQAutoFillInset.width, 28.2854, accuracy: 0.001)
        XCTAssertEqual(AppGeometry.nativeQAutoFillInset.height, 25.4569, accuracy: 0.001)
        XCTAssertEqual(AppGeometry.nativeGenerateVerifyInset, AppGeometry.nativeQAutoFillInset)
        XCTAssertEqual(AppGeometry.nativeSaveExportInset, AppGeometry.nativeQAutoFillInset)
        XCTAssertEqual(AppGeometry.nativeColumnsMappingInset.height, AppGeometry.nativeQAutoFillInset.height)
    }
}
