import XCTest
@testable import MetaNotesApp

@MainActor
final class WorkflowStoreTests: XCTestCase {
    func testNewSessionStartsAtAddFilesAndIsGated() {
        let store = WorkflowStore()

        XCTAssertEqual(store.currentStep, .addFiles)
        XCTAssertFalse(store.canContinue)
        XCTAssertTrue(store.session.sourceFiles.isEmpty)
        XCTAssertEqual(store.session.selectedFormats, [.csv])
    }

    func testResetWorkflowReturnsToBlankAddFilesWithCSVDefault() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Clip Name,Value\nA_0031C001,raw\n"
        )
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))
        store.toggleFormat(.csv)

        store.resetWorkflow()

        XCTAssertEqual(store.currentStep, .addFiles)
        XCTAssertTrue(store.session.sourceFiles.isEmpty)
        XCTAssertTrue(store.session.sourceHeaders.isEmpty)
        XCTAssertTrue(store.session.outputColumns.isEmpty)
        XCTAssertNil(store.session.qValue)
        XCTAssertEqual(store.session.selectedFormats, [.csv])
        XCTAssertEqual(store.session.destination, .sourceFolder)
        XCTAssertEqual(store.saveState, .ready)
    }

    func testSupportedFileIsAddedAndDuplicateIsIgnored() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(extension: "csv")
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))
        store.handleImportedFiles(.success([csvURL]))

        XCTAssertEqual(store.session.sourceFiles.count, 1)
        XCTAssertEqual(store.session.sourceFiles.first?.url, csvURL)
        XCTAssertTrue(store.lastImportError?.contains("Already added") == true)
    }

    func testUnsupportedFileIsNotAdded() throws {
        let store = WorkflowStore()
        let textURL = try makeTemporaryFile(extension: "txt")
        defer { removeTemporaryFile(textURL) }

        store.handleImportedFiles(.success([textURL]))

        XCTAssertTrue(store.session.sourceFiles.isEmpty)
        XCTAssertTrue(store.lastImportError?.contains("unsupported") == true)
    }

    func testAllPassedFileImportAdvancesDirectlyToMappingGate() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Clip Name,Value\nA_0031C001,raw\n"
        )
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))
        XCTAssertTrue(store.canContinue)
        XCTAssertFalse(store.isLoadingTemplate)
        XCTAssertNil(store.session.templateStructure)

        store.advance()
        XCTAssertEqual(store.currentStep, .columnsAndMapping)
        XCTAssertFalse(store.canContinue)
    }

    func testRemovingSourceFileRemovesRelatedSourceStructure() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(extension: "csv")
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))
        let sourceFileID = try XCTUnwrap(store.session.sourceFiles.first?.id)
        let sheet = SourceSheet(sourceFileID: sourceFileID, name: "Metadata")
        let header = SourceHeader(sourceFileID: sourceFileID, sheetID: sheet.id, columnIndex: 0, name: "Clip Name")
        store.setSourceStructure(sheets: [sheet], headers: [header])

        store.removeSourceFile(try XCTUnwrap(store.session.sourceFiles.first))

        XCTAssertTrue(store.session.sourceSheets.isEmpty)
        XCTAssertTrue(store.session.sourceHeaders.isEmpty)
        XCTAssertTrue(store.session.sourceRows.isEmpty)
    }

    func testCSVHeadersPreserveRawNamesAndQuotedFields() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Clip Name,\"Note, 1\",  Take,\"Long\nHeader\"\nA_0031C001,hello,1,value\n"
        )
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))

        XCTAssertEqual(
            store.session.sourceHeaders.map(\.name),
            ["Clip Name", "Note, 1", "  Take", "Long\nHeader"]
        )
        XCTAssertEqual(store.session.sourceSheets.count, 1)
        XCTAssertEqual(store.session.sourceRows.count, 1)
        XCTAssertEqual(store.session.sourceRows[0].values, ["A_0031C001", "hello", "1", "value"])
        XCTAssertNil(store.lastImportError)
    }

    func testMissingClipHeaderBlocksReviewGate() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Value\nraw\n"
        )
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))

        XCTAssertEqual(store.session.validationIssues.count, 1)
        XCTAssertTrue(
            store.session.validationIssues[0].message.contains("auto-detect a clip name")
        )
        XCTAssertEqual(store.session.sourceFiles.first?.validationState, .blocked)

        store.advance()

        XCTAssertFalse(store.canContinue)
    }

    func testBlankClipValueBlocksReviewGate() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Clip Name,Value\nA_0031C001,raw\n,blank\n"
        )
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))

        XCTAssertTrue(
            store.session.validationIssues.contains {
                $0.severity == .blocking && $0.message.contains("could not be parsed: blank")
            }
        )
        XCTAssertEqual(store.session.sourceFiles.first?.validationState, .blocked)

        store.advance()

        XCTAssertFalse(store.canContinue)
    }

    func testEmptySourceFileBlocksReviewGate() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(extension: "csv", contents: "")
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))

        XCTAssertEqual(store.session.sourceFiles.first?.validationState, .blocked)
        XCTAssertEqual(store.session.validationIssues.count, 1)
        XCTAssertTrue(store.session.validationIssues[0].message.contains("CSV file is empty"))

        store.advance()

        XCTAssertFalse(store.canContinue)
    }

    func testUnreadableSourceFileBlocksReviewGate() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Clip Name,Value\nA_0031C001,raw\n"
        )
        defer {
            try? FileManager.default.setAttributes(
                [.posixPermissions: NSNumber(value: 0o644)],
                ofItemAtPath: csvURL.path
            )
            removeTemporaryFile(csvURL)
        }

        try FileManager.default.setAttributes(
            [.posixPermissions: NSNumber(value: 0o000)],
            ofItemAtPath: csvURL.path
        )

        store.handleImportedFiles(.success([csvURL]))

        XCTAssertEqual(store.session.sourceFiles.first?.validationState, .blocked)
        XCTAssertEqual(store.session.validationIssues.count, 1)
        XCTAssertTrue(store.session.validationIssues[0].message.contains(csvURL.lastPathComponent))

        store.advance()

        XCTAssertFalse(store.canContinue)
    }

    func testValidationConfigurationAutoDetectsClipHeaderAndCommonHeaders() throws {
        let firstSheet = SourceSheet(sourceFileID: "one", name: "one.csv")
        let secondSheet = SourceSheet(sourceFileID: "two", name: "two.csv")
        let tables = [
            SourceTable(
                sheet: firstSheet,
                headers: [
                    SourceHeader(sourceFileID: "one", sheetID: firstSheet.id, columnIndex: 0, name: "Name"),
                    SourceHeader(sourceFileID: "one", sheetID: firstSheet.id, columnIndex: 1, name: "Value"),
                    SourceHeader(sourceFileID: "one", sheetID: firstSheet.id, columnIndex: 2, name: "Only One")
                ],
                rows: [SourceRow(sourceFileID: "one", sheetID: firstSheet.id, rowNumber: 2, values: ["A_0031C001", "same", "one"])]
            ),
            SourceTable(
                sheet: secondSheet,
                headers: [
                    SourceHeader(sourceFileID: "two", sheetID: secondSheet.id, columnIndex: 0, name: "Value"),
                    SourceHeader(sourceFileID: "two", sheetID: secondSheet.id, columnIndex: 1, name: "Name"),
                    SourceHeader(sourceFileID: "two", sheetID: secondSheet.id, columnIndex: 2, name: "Only Two")
                ],
                rows: [SourceRow(sourceFileID: "two", sheetID: secondSheet.id, rowNumber: 2, values: ["same", "A_0031C001", "two"])]
            )
        ]

        let configuration = try SourceValidationConfigurationDetector.detect(tables: tables)

        XCTAssertEqual(configuration.clipNameHeaderName, "Name")
        XCTAssertEqual(configuration.comparedHeaderNames, ["Value"])
    }

    func testCSVImportAutomaticallyValidatesUsingDetectedConfiguration() throws {
        let firstURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Name,Value\nA_0031C001,first\n"
        )
        let secondURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Value,Name\nsecond,A_0031C001\n"
        )
        defer {
            removeTemporaryFile(firstURL)
            removeTemporaryFile(secondURL)
        }

        let store = makeIsolatedStore()
        store.handleImportedFiles(.success([firstURL, secondURL]))

        XCTAssertEqual(store.session.validationConfiguration?.clipNameHeaderName, "Name")
        XCTAssertEqual(store.session.validationConfiguration?.comparedHeaderNames, ["Value"])
        XCTAssertEqual(store.session.validationIssues.count, 2)

        store.advance()
        XCTAssertEqual(store.currentStep, .addFiles)
        XCTAssertFalse(store.canContinue)
    }

    func testSanitizedMetadataFixturesUseExactCommonHeadersAndPreserveRawRows() throws {
        let tables = try loadSanitizedMetadataTables()
        let configuration = try SourceValidationConfigurationDetector.detect(tables: tables)

        XCTAssertEqual(configuration.clipNameHeaderName, "Name")
        XCTAssertEqual(configuration.comparedHeaderNames.count, 37)
        XCTAssertFalse(configuration.comparedHeaderNames.contains("Name"))
        XCTAssertTrue(configuration.comparedHeaderNames.contains("Camera Roll [°]"))
        XCTAssertTrue(configuration.comparedHeaderNames.contains("QC Note"))

        let result = SourceValidationEngine.validate(
            tables: tables,
            configuration: configuration
        )
        let sourceRows = tables.flatMap(\.rows)

        XCTAssertTrue(result.issues.isEmpty)
        XCTAssertEqual(sourceRows.count, 221)
        XCTAssertEqual(result.preparedRows.count, sourceRows.count)
        XCTAssertEqual(Set(result.fileStates.values), [.passed])
        XCTAssertEqual(
            Set(result.preparedRows.map(\.id)),
            Set(sourceRows.map(\.id))
        )

        let sourceRowsByID = Dictionary(uniqueKeysWithValues: sourceRows.map { ($0.id, $0) })
        for preparedRow in result.preparedRows {
            XCTAssertEqual(preparedRow.values, sourceRowsByID[preparedRow.id]?.values)
        }

        let preparedClipNames = result.preparedRows.map { row in
            clipName(for: row, in: tables, headerName: configuration.clipNameHeaderName)
        }
        XCTAssertEqual(preparedClipNames.first, "A_0001C001")
        XCTAssertEqual(preparedClipNames.last, "I_0044C001")
        XCTAssertTrue(isSortedByClipName(preparedClipNames))
    }

    func testSanitizedMetadataImportAutomaticallyValidatesAllFiles() throws {
        let store = makeIsolatedStore()
        let urls = try sanitizedMetadataURLs()
        defer { urls.forEach(removeTemporaryFile) }
        store.handleImportedFiles(.success(urls))

        XCTAssertNil(store.lastImportError)
        XCTAssertEqual(store.session.sourceFiles.count, 3)
        XCTAssertEqual(store.session.sourceRows.count, 221)
        XCTAssertEqual(store.session.preparedSourceRows.count, 221)
        XCTAssertEqual(store.session.validationConfiguration?.clipNameHeaderName, "Name")
        XCTAssertEqual(store.session.validationConfiguration?.comparedHeaderNames.count, 37)
        XCTAssertTrue(store.session.validationIssues.isEmpty)
        XCTAssertTrue(store.session.sourceFiles.allSatisfy { $0.validationState == .passed })

        store.advance()

        XCTAssertEqual(store.currentStep, .columnsAndMapping)
        XCTAssertFalse(store.canContinue)
    }

    func testSanitizedMetadataUsesApprovedMappingsAndLeavesOtherColumnsBlank() throws {
        let store = makeIsolatedStore()
        let urls = try sanitizedMetadataURLs()
        defer { urls.forEach(removeTemporaryFile) }
        store.handleImportedFiles(.success(urls))
        try store.setTemplateStructure(
            TemplateStructure(
                titleRow: ["Shot Notes X Shot Log v4"],
                headerNames: ["Clip Name or Filename", "Timecode For Matching", "VFX", "Camera Name"]
            )
        )

        store.advance()

        XCTAssertEqual(store.currentStep, .columnsAndMapping)
        XCTAssertEqual(store.session.outputColumns[0].sourceHeaderID, "Name")
        XCTAssertNil(store.session.outputColumns[1].sourceHeaderID)
        XCTAssertNil(store.session.outputColumns[2].sourceHeaderID)
        XCTAssertTrue(store.canContinue)

        store.advance()
        store.setQValue("Q5")
        store.advance()
        XCTAssertTrue(store.canGenerateAndVerify)

        store.generateAndVerify()

        XCTAssertEqual(store.session.verificationState, .passed)
        XCTAssertEqual(store.session.generatedOutputRows.count, 221)
        XCTAssertEqual(store.session.generatedOutputRows.first?.values[0], "A_0001C001")
        XCTAssertEqual(store.session.generatedOutputRows.first?.values[1], "")
    }

    func testColumnsMappingCanContinueWithUnmappedAddedColumn() throws {
        let store = makeIsolatedStore()
        let urls = try sanitizedMetadataURLs()
        defer { urls.forEach(removeTemporaryFile) }
        store.handleImportedFiles(.success(urls))
        try store.setTemplateStructure(
            TemplateStructure(
                titleRow: ["Shot Notes X Shot Log v4"],
                headerNames: ["Clip Name or Filename", "VFX"]
            )
        )

        store.advance()
        store.addOutputColumn(named: "Editorial Note")

        XCTAssertFalse(store.session.hasCompleteMappings)
        XCTAssertTrue(store.canContinue)

        store.advance()

        XCTAssertEqual(store.currentStep, .qAndAutoFill)
        XCTAssertFalse(store.canGenerateAndVerify)
    }

    func testApprovedSemanticMappingsUseRawSourceHeadersAndRemainEditable() throws {
        let store = makeIsolatedStore()
        let urls = try sanitizedMetadataURLs()
        defer { urls.forEach(removeTemporaryFile) }
        store.handleImportedFiles(.success(urls))
        try store.setTemplateStructure(
            TemplateStructure(
                titleRow: ["Shot Notes X Shot Log v4"],
                headerNames: [
                    "Clip Name or Filename",
                    "White Balance",
                    "Native Resolution",
                    "Native ISO",
                    "Camera Tilt Angle",
                    "Camera Roll Angle",
                    "VFX"
                ]
            )
        )

        let mappings = Dictionary(
            uniqueKeysWithValues: store.session.outputColumns.map { ($0.name, $0.sourceHeaderID) }
        )

        XCTAssertEqual(mappings["Clip Name or Filename"], "Name")
        XCTAssertEqual(mappings["White Balance"], "WB (clip)")
        XCTAssertEqual(mappings["Native Resolution"], "Resolution")
        XCTAssertEqual(mappings["Native ISO"], "EI/ISO (clip)")
        XCTAssertEqual(mappings["Camera Tilt Angle"], "Camera Tilt [°]")
        XCTAssertEqual(mappings["Camera Roll Angle"], "Camera Roll [°]")

        let whiteBalanceColumnID = try XCTUnwrap(
            store.session.outputColumns.first(where: { $0.name == "White Balance" })?.id
        )
        store.setOutputColumnSource(id: whiteBalanceColumnID, sourceHeaderName: "Shutter")

        XCTAssertEqual(
            store.session.outputColumns.first(where: { $0.name == "White Balance" })?.sourceHeaderID,
            "Shutter"
        )
    }

    func testAmbiguousSemanticSuggestionsRemainBlank() {
        let outputColumns = [
            OutputColumn(id: "white-balance", name: "White Balance", kind: .template)
        ]
        let sourceHeaders = [
            SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 0, name: "WB"),
            SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 1, name: "WB (clip)")
        ]

        let mappedColumns = SourceHeaderMapper.apply(
            to: outputColumns,
            sourceHeaders: sourceHeaders
        )

        XCTAssertNil(mappedColumns.first?.sourceHeaderID)
    }

    func testSystemGeneratedColumnsAreNeverMappedBySemanticSuggestions() {
        let outputColumns = [
            OutputColumn(
                id: "camera-name",
                name: "Camera Name",
                kind: .systemGenerated,
                systemField: .cameraName
            )
        ]
        let sourceHeaders = [
            SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 0, name: "Camera Name")
        ]

        let mappedColumns = SourceHeaderMapper.apply(
            to: outputColumns,
            sourceHeaders: sourceHeaders
        )

        XCTAssertNil(mappedColumns.first?.sourceHeaderID)
    }

    func testHighRowCountImportValidationPerformance() throws {
        let sanitizedTables = try loadSanitizedMetadataTables()
        let highRowTables = sanitizedTables.map { table in
            let nameIndex = table.headers.first(where: { $0.name == "Name" })?.columnIndex
            let rows = (0..<5).flatMap { batch in
                table.rows.map { row in
                    var values = row.values
                    if let nameIndex, nameIndex < values.count {
                        values[nameIndex] += "_PERF\(batch + 1)"
                    }
                    return SourceRow(
                        sourceFileID: row.sourceFileID,
                        sheetID: row.sheetID,
                        rowNumber: row.rowNumber + (batch * 10_000),
                        values: values
                    )
                }
            }
            return SourceTable(sheet: table.sheet, headers: table.headers, rows: rows)
        }
        let configuration = try SourceValidationConfigurationDetector.detect(tables: highRowTables)

        let started = Date()
        let result = SourceValidationEngine.validate(
            tables: highRowTables,
            configuration: configuration
        )
        let elapsed = Date().timeIntervalSince(started)
        print(String(format: "S6-T06 import validation: %.3f seconds for %d rows", elapsed, result.preparedRows.count))

        XCTAssertTrue(result.issues.isEmpty)
        XCTAssertEqual(result.preparedRows.count, 1_105)
    }

    func testExactMappingUsesRawHeaderNamesOnly() {
        let store = makeIsolatedStore()
        store.setTemplateColumns([
            TemplateColumn(id: "name", name: "Name", isRequired: true, kind: .template),
            TemplateColumn(id: "clip", name: "Clip Name or Filename", isRequired: false, kind: .template),
            TemplateColumn(id: "camera", name: "Camera Name", isRequired: true, kind: .systemGenerated)
        ])
        store.setSourceStructure(
            sheets: [],
            headers: [
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 0, name: "Name"),
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 1, name: "name")
            ]
        )

        XCTAssertEqual(store.session.outputColumns[0].sourceHeaderID, "Name")
        XCTAssertNil(store.session.outputColumns[1].sourceHeaderID)
        XCTAssertNil(store.session.outputColumns[2].sourceHeaderID)
    }

    func testManualMappingSurvivesOutputRenameAndRejectsUnknownSourceHeader() {
        let store = makeIsolatedStore()
        store.setTemplateColumns([
            TemplateColumn(id: "clip", name: "Clip Name or Filename", isRequired: true, kind: .template)
        ])
        store.setSourceStructure(
            sheets: [],
            headers: [SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 0, name: "Name")]
        )

        store.setOutputColumnSource(id: "clip", sourceHeaderName: "Name")
        store.setOutputColumnSource(id: "clip", sourceHeaderName: "Unknown")
        store.renameOutputColumn(id: "clip", to: "Clip")

        XCTAssertEqual(store.session.outputColumns.first?.sourceHeaderID, "Name")
        XCTAssertEqual(store.session.outputColumns.first?.name, "Clip")
    }

    func testAppPreferencesPersistsTemplateURL() throws {
        let suiteName = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let preferences = AppPreferences(defaults: defaults)
        let templateURL = authoritativeTemplateURL()

        preferences.templateURL = templateURL

        let restored = AppPreferences(defaults: defaults)
        XCTAssertEqual(restored.templateURL, templateURL)
    }

    func testStandardShotLogPresetPersistsColumnStructureAndMappings() throws {
        let suiteName = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = WorkflowStore(preferences: AppPreferences(defaults: defaults))
        store.setSourceStructure(
            sheets: [],
            headers: [
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 0, name: "Name"),
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 1, name: "WB (clip)"),
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 2, name: "Shutter")
            ]
        )
        store.setTemplateColumns([
            TemplateColumn(id: "clip", name: "Clip Name or Filename", isRequired: true, kind: .template),
            TemplateColumn(id: "balance", name: "White Balance", isRequired: false, kind: .template)
        ])
        store.validateSourceRows(
            using: SourceValidationConfiguration(
                clipNameHeaderName: "Name",
                comparedHeaderNames: []
            )
        )
        store.addOutputColumn(named: "New Column")

        let addedColumnID = try XCTUnwrap(
            store.session.outputColumns.first(where: { $0.name == "New Column" })?.id
        )
        store.renameOutputColumn(id: addedColumnID, to: "Exposure Note")
        store.setOutputColumnSource(id: addedColumnID, sourceHeaderName: "Shutter")
        store.moveOutputColumn(from: IndexSet(integer: 2), to: 0)
        store.saveStandardShotLogPreset()

        store.renameOutputColumn(id: "clip", to: "Changed")
        store.setOutputColumnSource(id: "balance", sourceHeaderName: nil)
        store.removeOutputColumn(id: addedColumnID)

        let restoredStore = WorkflowStore(preferences: AppPreferences(defaults: defaults))
        restoredStore.setSourceStructure(
            sheets: [],
            headers: [
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 0, name: "Name"),
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 1, name: "WB (clip)"),
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 2, name: "Shutter")
            ]
        )
        restoredStore.loadStandardShotLogPreset()

        XCTAssertTrue(restoredStore.hasSavedStandardShotLogPreset)
        XCTAssertEqual(
            restoredStore.session.outputColumns.map(\.name),
            ["Exposure Note", "Clip Name or Filename", "White Balance"]
        )
        XCTAssertEqual(restoredStore.session.outputColumns[0].sourceHeaderID, "Shutter")
        XCTAssertEqual(restoredStore.session.outputColumns[1].sourceHeaderID, "Name")
        XCTAssertEqual(restoredStore.session.outputColumns[2].sourceHeaderID, "WB (clip)")
    }

    func testNamedPresetIsAddedAndRestoresItsColumnsAndMappings() throws {
        let suiteName = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = WorkflowStore(preferences: AppPreferences(defaults: defaults))
        store.setSourceStructure(
            sheets: [],
            headers: [
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 0, name: "Clip"),
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 1, name: "Scene")
            ]
        )
        store.setTemplateColumns([
            TemplateColumn(id: "clip", name: "Clip", isRequired: true, kind: .template),
            TemplateColumn(id: "scene", name: "Scene", isRequired: false, kind: .template)
        ])
        store.setOutputColumnSource(id: "scene", sourceHeaderName: "Scene")

        store.savePreset(named: "Editorial Review")

        XCTAssertEqual(store.availablePresetNames, ["Standard Shot Log", "Editorial Review"])
        XCTAssertTrue(store.hasSavedPreset(named: "Editorial Review"))

        store.renameOutputColumn(id: "clip", to: "Changed")
        store.setOutputColumnSource(id: "scene", sourceHeaderName: nil)

        store.loadPreset(named: "Editorial Review")

        XCTAssertEqual(
            store.session.outputColumns.map(\.name),
            ["Clip", "Scene"]
        )
        XCTAssertEqual(store.session.outputColumns[1].sourceHeaderID, "Scene")
    }

    func testCustomPresetCanBeUpdatedWithoutChangingItsIdentity() throws {
        let suiteName = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = WorkflowStore(preferences: AppPreferences(defaults: defaults))
        store.setTemplateColumns([
            TemplateColumn(id: "clip", name: "Clip", isRequired: true, kind: .template)
        ])
        let savedPreset = try XCTUnwrap(store.savePresetAsNew(named: "Editorial Review"))

        store.renameOutputColumn(id: "clip", to: "Clip Name")

        XCTAssertTrue(store.updatePreset(id: savedPreset.id))

        let restoredStore = WorkflowStore(preferences: AppPreferences(defaults: defaults))
        restoredStore.loadPreset(id: savedPreset.id)

        XCTAssertEqual(restoredStore.availablePresetNames, ["Standard Shot Log", "Editorial Review"])
        XCTAssertEqual(restoredStore.session.outputColumns.map(\.name), ["Clip Name"])
        XCTAssertEqual(restoredStore.preset(named: "Editorial Review")?.id, savedPreset.id)
    }

    func testSaveAsNewRejectsDuplicateNameWithoutReplacingExistingPreset() throws {
        let store = makeIsolatedStore()
        store.setTemplateColumns([
            TemplateColumn(id: "clip", name: "Clip", isRequired: true, kind: .template)
        ])
        let savedPreset = try XCTUnwrap(store.savePresetAsNew(named: "Editorial Review"))

        store.renameOutputColumn(id: "clip", to: "Changed")

        XCTAssertNil(store.savePresetAsNew(named: "Editorial Review"))
        store.loadPreset(id: savedPreset.id)
        XCTAssertEqual(store.session.outputColumns.map(\.name), ["Clip"])
    }

    func testCustomPresetCanBeDeletedButBuiltInStandardCannot() throws {
        let store = makeIsolatedStore()
        store.setTemplateColumns([
            TemplateColumn(id: "clip", name: "Clip", isRequired: true, kind: .template)
        ])
        let savedPreset = try XCTUnwrap(store.savePresetAsNew(named: "Editorial Review"))

        XCTAssertTrue(store.deletePreset(id: savedPreset.id))
        XCTAssertEqual(store.availablePresetNames, ["Standard Shot Log"])
        XCTAssertFalse(store.deletePreset(id: store.standardPresetID))
    }

    func testNewOutputColumnCanBeRenamed() throws {
        let store = makeIsolatedStore()
        store.setTemplateColumns([
            TemplateColumn(id: "template", name: "Name", isRequired: false, kind: .template)
        ])
        store.addOutputColumn()

        let addedColumnID = try XCTUnwrap(
            store.session.outputColumns.first(where: { $0.name == "New Column" })?.id
        )
        store.renameOutputColumn(id: addedColumnID, to: "Editorial Note")

        XCTAssertEqual(
            store.session.outputColumns.first(where: { $0.id == addedColumnID })?.name,
            "Editorial Note"
        )
    }

    func testNewOutputColumnCanBeClearedAndRenamedInOneEdit() throws {
        let store = makeIsolatedStore()
        store.addOutputColumn()

        let addedColumnID = try XCTUnwrap(store.session.outputColumns.first?.id)
        store.renameOutputColumn(id: addedColumnID, to: "")

        XCTAssertEqual(store.session.outputColumns.first?.name, "")
        XCTAssertFalse(store.session.hasCompleteMappings)

        store.renameOutputColumn(id: addedColumnID, to: "Editorial Note")

        XCTAssertEqual(store.session.outputColumns.first?.name, "Editorial Note")
    }

    func testWorkflowStoreRestoresTemplateURLWithoutHiddenMapping() throws {
        let suiteName = UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let preferences = AppPreferences(defaults: defaults)
        let templateURL = authoritativeTemplateURL()
        preferences.templateURL = templateURL

        let store = WorkflowStore(preferences: AppPreferences(defaults: defaults))
        store.setSourceStructure(
            sheets: [],
            headers: [
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 0, name: "Raw Clip"),
                SourceHeader(sourceFileID: "file", sheetID: "sheet", columnIndex: 1, name: "Clip")
            ]
        )
        store.setTemplateColumns([
            TemplateColumn(id: "clip", name: "Clip Name or Filename", isRequired: true, kind: .template)
        ])

        XCTAssertEqual(store.session.templateURL, templateURL)
        XCTAssertNil(store.session.outputColumns.first?.sourceHeaderID)
    }

    func testTemplateImporterReportsEmptySelection() {
        let store = WorkflowStore()

        store.handleImportedTemplate(.success([]))

        XCTAssertEqual(store.lastTemplateError, "No CSV template was selected.")
    }

    func testAuthoritativeTemplateStructureCreatesLockedColumns() throws {
        let store = WorkflowStore()
        try store.setTemplateStructure(
            TemplateStructure(
                titleRow: ["Shot Notes X Shot Log v4"],
                headerNames: ["Clip Name or Filename", "Timecode For Matching", "Q", "VFX", "Camera Angle", "Camera Name"]
            )
        )

        XCTAssertEqual(store.session.outputColumns.count, 6)
        XCTAssertTrue(store.session.outputColumns[0].isRequired)
        XCTAssertTrue(store.session.outputColumns[1].isRequired)
        XCTAssertEqual(store.session.outputColumns[2].systemField, .q)
        XCTAssertEqual(store.session.outputColumns[4].systemField, .cameraAngle)
        XCTAssertEqual(store.session.outputColumns[5].systemField, .cameraName)
        XCTAssertTrue(store.session.outputColumns[3].isRemovable)
        XCTAssertEqual(store.session.templateStructure?.headerNames, ["Clip Name or Filename", "Timecode For Matching", "Q", "VFX", "Camera Angle", "Camera Name"])
    }

    func testAuthoritativeTemplateStructureRejectsWrongTitleAndMissingVFX() {
        XCTAssertThrowsError(
            try ShotLogTemplateColumns.make(
                from: TemplateStructure(titleRow: ["Other title"], headerNames: ["VFX"])
            )
        ) { error in
            XCTAssertEqual(error as? TemplateStructureError, .invalidTitle("Other title"))
        }

        XCTAssertThrowsError(
            try ShotLogTemplateColumns.make(
                from: TemplateStructure(titleRow: ["Shot Notes X Shot Log v4"], headerNames: ["Clip Name"])
            )
        ) { error in
            XCTAssertEqual(error as? TemplateStructureError, .missingVFXColumn)
        }
    }

    func testAuthoritativeCSVTemplateReadsAndValidates() throws {
        let templateURL = authoritativeTemplateURL()
        guard FileManager.default.fileExists(atPath: templateURL.path) else {
            throw XCTSkip("The authoritative CSV template is not available.")
        }

        let structure = try CSVTemplateReader.readValidated(from: templateURL)

        XCTAssertEqual(structure.titleRow.first, ShotLogTemplateColumns.expectedTitle)
        XCTAssertEqual(structure.headerNames.count, 32)
        XCTAssertTrue(structure.headerNames.contains("VFX"))
    }

    func testOutputVerificationRejectsRowLossAndUnmappedAddedColumns() {
        let expectedRows = [
            SourceRow(sourceFileID: "file", sheetID: "sheet", rowNumber: 2, values: ["A_0031C001"]),
            SourceRow(sourceFileID: "file", sheetID: "sheet", rowNumber: 3, values: ["A_0031C002"])
        ]
        let generatedRows = [
            GeneratedOutputRow(sourceRowID: expectedRows[0].id, values: ["A_0031C001"])
        ]
        let outputColumns = [
            OutputColumn(id: "clip", name: "Clip Name or Filename", kind: .template),
            OutputColumn(id: "added", name: "New Column", kind: .added)
        ]

        let result = OutputVerificationEngine.verify(
            expectedRows: expectedRows,
            generatedRows: generatedRows,
            outputColumns: outputColumns
        )

        XCTAssertFalse(result.passed)
        XCTAssertTrue(result.issues.contains { $0.message.contains("not mapped") })
        XCTAssertTrue(result.issues.contains { $0.message.contains("row count") })
        XCTAssertTrue(result.issues.contains { $0.message.contains("missing from generated") })
    }

    func testOutputVerificationAcceptsBlankValuesAndExactRowCoverage() {
        let sourceRow = SourceRow(sourceFileID: "file", sheetID: "sheet", rowNumber: 2, values: ["A_0031C001", ""])
        let outputColumn = OutputColumn(
            id: "blankable",
            name: "VFX",
            sourceHeaderID: "VFX",
            kind: .template
        )

        let result = OutputVerificationEngine.verify(
            expectedRows: [sourceRow],
            generatedRows: [GeneratedOutputRow(sourceRowID: sourceRow.id, values: [""])],
            outputColumns: [outputColumn]
        )

        XCTAssertTrue(result.passed)
    }

    func testStoreCompletesNormalPathThroughGenerateAndVerify() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Name,VFX\nA_0031C001,\n"
        )
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))
        try store.setTemplateStructure(
            TemplateStructure(
                titleRow: ["Shot Notes X Shot Log v4"],
                headerNames: ["Clip Name or Filename", "VFX"]
            )
        )
        store.setOutputColumnSource(id: "template-0", sourceHeaderName: "Name")

        store.advance()
        store.validateSourceRows(
            using: SourceValidationConfiguration(
                clipNameHeaderName: "Name",
                comparedHeaderNames: ["VFX"]
            )
        )
        store.advance()
        store.advance()
        store.setQValue("Q5")
        store.advance()

        XCTAssertTrue(store.canGenerateAndVerify)
        store.generateAndVerify()

        XCTAssertEqual(store.session.verificationState, .passed)
        XCTAssertTrue(store.canContinue)
        XCTAssertEqual(store.session.generatedOutputRows.count, 1)
        XCTAssertEqual(store.session.generatedOutputRows[0].values, ["A_0031C001", ""])
    }

    func testStoreMarksVerificationBlockedWhenGeneratedOutputFailsCoverage() throws {
        let store = WorkflowStore()
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Name,VFX\nA_0031C001,\n"
        )
        defer { removeTemporaryFile(csvURL) }

        store.handleImportedFiles(.success([csvURL]))
        try store.setTemplateStructure(
            TemplateStructure(
                titleRow: ["Shot Notes X Shot Log v4"],
                headerNames: ["Clip Name or Filename", "VFX"]
            )
        )
        store.setOutputColumnSource(id: "template-0", sourceHeaderName: "Name")
        store.setOutputColumnSource(id: "template-1", sourceHeaderName: "VFX")

        store.advance()
        store.validateSourceRows(
            using: SourceValidationConfiguration(
                clipNameHeaderName: "Name",
                comparedHeaderNames: ["VFX"]
            )
        )
        store.advance()
        store.advance()
        store.setQValue("Q5")
        store.advance()

        XCTAssertTrue(store.canGenerateAndVerify)
        let result = store.verifyGeneratedOutput([])

        XCTAssertFalse(result.passed)
        XCTAssertEqual(store.session.verificationState, .blocked)
        XCTAssertFalse(store.canContinue)
        XCTAssertFalse(store.canGenerateAndVerify)
        XCTAssertTrue(store.session.outputVerificationIssues.contains { $0.message.contains("row count") })
    }

    func testOutputSaveFailureMappingAndRetryPolicy() {
        let destinationError = OutputSaveFailure(
            error: OutputSaveError.destinationNotFound(URL(fileURLWithPath: "/missing"))
        )
        XCTAssertEqual(destinationError.title, "Destination unavailable")
        XCTAssertFalse(destinationError.allowsRetry)

        let saveError = OutputSaveFailure(
            error: OutputSaveError.roundTripFailed("CSV cell mismatch")
        )
        XCTAssertEqual(saveError.title, "Save failed")
        XCTAssertTrue(saveError.allowsRetry)

        let incompleteError = OutputSaveFailure(
            error: OutputSaveError.incomplete("Shot Log Q05.csv remains")
        )
        XCTAssertEqual(incompleteError.title, "Save incomplete")
        XCTAssertFalse(incompleteError.allowsRetry)
        XCTAssertEqual(incompleteError.message, "Shot Log Q05.csv remains")
    }

    func testOutputSaveStateDoesNotReportSuccessBeforeRoundTrip() {
        let failure = OutputSaveFailure(error: OutputSaveError.roundTripFailed("Round-trip mismatch"))
        let state = OutputSaveState.failed(failure)

        XCTAssertNotEqual(state, .saved)
        XCTAssertEqual(state.failure, failure)
        XCTAssertTrue(state.allowsSave)
    }

    func testSavedOutputCanBeSavedAgainToAnotherDestination() {
        XCTAssertTrue(OutputSaveState.saved.allowsSave)
    }

    func testCSVOutputBuilderPreservesTitleHeadersAndRawFields() throws {
        let columns = [
            OutputColumn(id: "clip", name: "Clip Name or Filename", sourceHeaderID: "Name", kind: .template),
            OutputColumn(id: "note", name: "Note 1", sourceHeaderID: "Note 1", kind: .template)
        ]
        let rows = [
            GeneratedOutputRow(sourceRowID: "row-1", values: ["A_0031C001", "quoted, \"raw\"\nvalue"])
        ]

        let data = try CSVOutputBuilder.makeData(columns: columns, rows: rows)
        let text = try XCTUnwrap(String(data: data, encoding: .utf8))

        XCTAssertEqual(
            text,
            "Shot Notes X Shot Log v4,\nClip Name or Filename,Note 1\nA_0031C001,\"quoted, \"\"raw\"\"\nvalue\"\n"
        )
        XCTAssertEqual(CSVOutputBuilder.title, ShotLogTemplateColumns.expectedTitle)
    }

    func testExportPlanRequiresVerifiedOutputAndUsesCSV() throws {
        var session = ImportSession()
        session.verificationState = .passed
        session.qValue = "05"
        session.selectedFormats = [.csv]

        let plan = try ExportPlanBuilder.make(from: session)

        XCTAssertEqual(plan.baseName, "Shot Log Q05")
        XCTAssertEqual(plan.formats, [.csv])
        XCTAssertEqual(plan.filenames, ["Shot Log Q05.csv"])
    }

    func testExportPlanRejectsBlockingIssuesEvenWhenVerificationIsMarkedPassed() {
        var session = ImportSession()
        session.verificationState = .passed
        session.validationIssues = [
            ValidationIssue(severity: .blocking, message: "Duplicate clip differs from another source: A_0031C001")
        ]

        XCTAssertThrowsError(try ExportPlanBuilder.make(from: session)) { error in
            XCTAssertEqual(error as? ExportPlanError, .blockingIssues)
        }
    }

    func testOutputSaverWritesVerifiedCSVWithoutOverwriting() throws {
        let destination = FileManager.default.temporaryDirectory
            .appendingPathComponent("MetaNotesOutput-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: destination) }

        let templateURL = authoritativeTemplateURL()
        let templateStructure = try CSVTemplateReader.readValidated(from: templateURL)

        let values = templateStructure.headerNames.enumerated().map { index, header in
            switch header {
            case "Clip Name or Filename": "A_0031C001"
            case "Q": "05"
            case "VFX": "raw VFX"
            default: "raw-\(index)"
            }
        }
        var session = ImportSession()
        session.verificationState = .passed
        session.qValue = "05"
        session.selectedFormats = [.csv]
        session.destination = .customFolder(destination)
        session.templateURL = templateURL
        session.templateStructure = templateStructure
        session.outputColumns = templateStructure.headerNames.enumerated().map { index, name in
            OutputColumn(id: "column-\(index)", name: name, kind: .template)
        }
        session.generatedOutputRows = [GeneratedOutputRow(sourceRowID: "row-1", values: values)]

        let urls = try OutputSaver.save(session: session)
        let outputURL = try XCTUnwrap(urls.first)

        XCTAssertEqual(outputURL.lastPathComponent, "Shot Log Q05.csv")
        XCTAssertEqual(try RawCSVReader().readRecords(from: outputURL), [templateStructure.titleRow, templateStructure.headerNames, values])
        XCTAssertThrowsError(try OutputSaver.save(session: session)) { error in
            XCTAssertEqual(error as? OutputSaveError, .fileAlreadyExists(outputURL))
        }
    }

    func testOutputSaverUsesSelectedCustomFileName() throws {
        let destination = FileManager.default.temporaryDirectory
            .appendingPathComponent("MetaNotesFileDestination-(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: destination) }

        let templateURL = authoritativeTemplateURL()
        let templateStructure = try CSVTemplateReader.readValidated(from: templateURL)
        let values = templateStructure.headerNames.map { header in
            header == "Clip Name or Filename" ? "A_0031C001" : "raw"
        }
        var session = ImportSession()
        session.verificationState = .passed
        session.selectedFormats = [.csv]
        session.destination = .customFile(destination.appendingPathComponent("Editorial Export.csv"))
        session.templateURL = templateURL
        session.templateStructure = templateStructure
        session.outputColumns = templateStructure.headerNames.enumerated().map { index, name in
            OutputColumn(id: "column-(index)", name: name, kind: .template)
        }
        session.generatedOutputRows = [GeneratedOutputRow(sourceRowID: "row-1", values: values)]

        let urls = try OutputSaver.save(session: session)

        XCTAssertEqual(urls.map(\.lastPathComponent), ["Editorial Export.csv"])
        XCTAssertTrue(FileManager.default.fileExists(atPath: destination.appendingPathComponent("Editorial Export.csv").path))
    }

    func testOutputSaverRequiresTemplateForCSVOutput() {
        var session = ImportSession()
        session.verificationState = .passed
        session.selectedFormats = [.csv]

        XCTAssertThrowsError(try OutputSaver.save(session: session)) { error in
            XCTAssertEqual(error as? OutputSaveError, .templateRequired)
        }
    }

    func testOutputSaverRejectsSourceAndTemplateOverwrite() throws {
        let destination = FileManager.default.temporaryDirectory
            .appendingPathComponent("MetaNotesProtected-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: destination) }

        let sourceURL = destination.appendingPathComponent("Shot Log.csv")
        try Data("source".utf8).write(to: sourceURL)

        var sourceSession = ImportSession()
        sourceSession.verificationState = .passed
        sourceSession.selectedFormats = [.csv]
        sourceSession.sourceFiles = [SourceFile(url: sourceURL)]
        sourceSession.templateURL = authoritativeTemplateURL()
        sourceSession.templateStructure = try CSVTemplateReader.readValidated(from: authoritativeTemplateURL())

        XCTAssertThrowsError(try OutputSaver.save(session: sourceSession)) { error in
            XCTAssertEqual(error as? OutputSaveError, .protectedInput(sourceURL))
        }

        let templateDestination = destination.appendingPathComponent("TemplateCase", isDirectory: true)
        try FileManager.default.createDirectory(at: templateDestination, withIntermediateDirectories: false)
        let templateURL = templateDestination.appendingPathComponent("Shot Log.csv")
        try FileManager.default.copyItem(at: authoritativeTemplateURL(), to: templateURL)

        var templateSession = ImportSession()
        templateSession.verificationState = .passed
        templateSession.selectedFormats = [.csv]
        templateSession.templateURL = templateURL
        templateSession.templateStructure = try CSVTemplateReader.readValidated(from: templateURL)
        templateSession.destination = .customFolder(templateDestination)

        XCTAssertThrowsError(try OutputSaver.save(session: templateSession)) { error in
            XCTAssertEqual(error as? OutputSaveError, .protectedInput(templateURL))
        }
    }

    func testOutputRoundTripValidatorRejectsCSVCellMismatch() throws {
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Shot Notes X Shot Log v4\nClip Name or Filename\nB_0012C001\n"
        )
        defer { removeTemporaryFile(csvURL) }

        let columns = [
            OutputColumn(id: "clip", name: "Clip Name or Filename", kind: .template)
        ]
        let rows = [
            GeneratedOutputRow(sourceRowID: "row-1", values: ["A_0031C001"])
        ]

        XCTAssertThrowsError(
            try OutputRoundTripValidator.validateCSV(
                at: csvURL,
                columns: columns,
                rows: rows
            )
        ) { error in
            XCTAssertEqual(
                error as? OutputRoundTripError,
                .cellMismatch(.csv, row: 1, column: 1, expected: "A_0031C001", actual: "B_0012C001")
            )
        }
    }

    func testOutputSaverRejectsBlockingIssuesBeforeWriting() {
        var session = ImportSession()
        session.verificationState = .passed
        session.selectedFormats = [.csv]
        session.validationIssues = [
            ValidationIssue(severity: .blocking, message: "Missing clip name header: Name")
        ]

        XCTAssertThrowsError(try OutputSaver.save(session: session)) { error in
            XCTAssertEqual(error as? OutputSaveError, .blockingIssues)
        }
    }

    func testOutputColumnOperationsPreserveRequiredColumns() {
        let store = WorkflowStore()
        store.setTemplateColumns([
            TemplateColumn(id: "required", name: "VFX", isRequired: true, kind: .template),
            TemplateColumn(id: "optional", name: "Note 1", isRequired: false, kind: .template)
        ])

        store.addOutputColumn(named: "Custom")
        store.renameOutputColumn(id: "optional", to: "Notes")
        store.removeOutputColumn(id: "required")

        store.moveOutputColumn(from: IndexSet(integer: 1), to: 0)

        XCTAssertEqual(store.session.outputColumns.map(\.name), ["Notes", "VFX", "Custom"])
        XCTAssertTrue(store.session.outputColumns.first { $0.id == "required" }?.isRequired == true)
    }

    func testQRuleIsOptionalAndFormatsSingleDigitOnOutput() {
        XCTAssertTrue(QValueRule.isValid(nil))
        XCTAssertTrue(QValueRule.isValid(""))
        XCTAssertTrue(QValueRule.isValid("Q5"))
        XCTAssertEqual(QValueRule.outputValue(for: "Q5"), "05")
        XCTAssertEqual(QValueRule.outputValue(for: "005"), "005")
        XCTAssertFalse(QValueRule.isValid("1234"))
        XCTAssertNil(QValueRule.outputValue(for: "abc"))
    }

    func testCameraAutoFillUsesOnlyFirstAsciiLetter() {
        XCTAssertEqual(
            CameraAutoFillRule.values(for: "a_0031C001"),
            CameraAutoFillValues(cameraName: "A", cameraAngle: "A")
        )
        XCTAssertEqual(
            CameraAutoFillRule.values(for: "I003_C001"),
            CameraAutoFillValues(cameraName: "I", cameraAngle: "I")
        )
        XCTAssertEqual(
            CameraAutoFillRule.values(for: "1_0031C001"),
            CameraAutoFillValues(cameraName: nil, cameraAngle: nil)
        )
    }

    func testClipNameParserAcceptsAllCameraLettersAndLockedFilenamePatterns() throws {
        for cameraLetter in Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ") {
            let clipName = "\(cameraLetter)_0031C001"
            let key = try XCTUnwrap(ClipNameParser.parse(clipName))

            XCTAssertEqual(key.cameraLetter, String(cameraLetter))
            XCTAssertEqual(key.rollNumber, 31)
            XCTAssertEqual(key.clipNumber, 1)
            XCTAssertEqual(key.originalClipName, clipName)
        }

        let variants = [
            (name: "A_0031C001", camera: "A", roll: 31, clip: 1),
            (name: "I003_C001", camera: "I", roll: 3, clip: 1),
            (name: "Z0031_C007_extra", camera: "Z", roll: 31, clip: 7)
        ]

        for variant in variants {
            let key = try XCTUnwrap(ClipNameParser.parse(variant.name))

            XCTAssertEqual(key.cameraLetter, variant.camera)
            XCTAssertEqual(key.rollNumber, variant.roll)
            XCTAssertEqual(key.clipNumber, variant.clip)
            XCTAssertEqual(key.originalClipName, variant.name)
        }
    }

    func testSourceDataLoaderPreservesRawRowsAndBlanks() throws {
        let csvURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Clip Name,Value,Blank\nA_0031C001,\"2 4/10\",\nB_0001C002,\"1,2\",raw\n"
        )
        defer { removeTemporaryFile(csvURL) }

        let file = SourceFile(url: csvURL)
        let table = try SourceDataLoader.loadCSV(from: file)

        XCTAssertEqual(table.headers.map(\.name), ["Clip Name", "Value", "Blank"])
        XCTAssertEqual(table.rows.count, 2)
        XCTAssertEqual(table.rows[0].rowNumber, 2)
        XCTAssertEqual(table.rows[0].values, ["A_0031C001", "2 4/10", ""])
        XCTAssertEqual(table.rows[1].values, ["B_0001C002", "1,2", "raw"])
    }

    func testDuplicateValidatorDeduplicatesExactRawMatches() throws {
        let rows = [
            SourceRow(sourceFileID: "one", sheetID: "sheet", rowNumber: 2, values: ["A_0031C001", "2 4/10", ""]),
            SourceRow(sourceFileID: "two", sheetID: "sheet", rowNumber: 9, values: ["A_0031C001", "2 4/10", ""])
        ]

        let result = try DuplicateValidator.validate(
            rows: rows,
            clipNameColumnIndex: 0,
            comparedColumnIndices: [1, 2]
        )

        XCTAssertEqual(result.groups.count, 1)
        XCTAssertTrue(result.groups[0].isExactMatch)
        XCTAssertTrue(result.blockingGroups.isEmpty)
        XCTAssertEqual(result.deduplicatedRows, [rows[0]])
    }

    func testDuplicateValidatorBlocksWhenOneComparedRawValueDiffers() throws {
        let rows = [
            SourceRow(sourceFileID: "one", sheetID: "sheet", rowNumber: 2, values: ["A_0031C001", "2 4/10", ""]),
            SourceRow(sourceFileID: "two", sheetID: "sheet", rowNumber: 9, values: ["A_0031C001", "2 4/10", " "])
        ]

        let result = try DuplicateValidator.validate(
            rows: rows,
            clipNameColumnIndex: 0,
            comparedColumnIndices: [1, 2]
        )

        XCTAssertEqual(result.blockingGroups.map(\.clipName), ["A_0031C001"])
        XCTAssertEqual(result.deduplicatedRows, rows)
    }

    func testSourceRowSorterOrdersCameraRollAndClipWithoutChangingRawValues() {
        let rows = [
            SourceRow(sourceFileID: "file", sheetID: "sheet", rowNumber: 2, values: ["I003_C001", "raw I"]),
            SourceRow(sourceFileID: "file", sheetID: "sheet", rowNumber: 3, values: ["A_0032C008_extra", "raw A2"]),
            SourceRow(sourceFileID: "file", sheetID: "sheet", rowNumber: 4, values: ["A_0031C002", "raw A1b"]),
            SourceRow(sourceFileID: "file", sheetID: "sheet", rowNumber: 5, values: ["B_0012C001", "raw B"]),
            SourceRow(sourceFileID: "file", sheetID: "sheet", rowNumber: 6, values: ["A_0031C001", "raw A1a"]),
            SourceRow(sourceFileID: "file", sheetID: "sheet", rowNumber: 7, values: ["not-a-clip", "raw invalid"])
        ]

        let result = SourceRowSorter.sort(rows: rows, clipNameColumnIndex: 0)

        XCTAssertEqual(
            result.sortedRows.map { $0.values[0] },
            ["A_0031C001", "A_0031C002", "A_0032C008_extra", "B_0012C001", "I003_C001", "not-a-clip"]
        )
        XCTAssertEqual(result.unparsedRows.map { $0.values[0] }, ["not-a-clip"])
        XCTAssertEqual(result.sortedRows.map { $0.values[1] }, ["raw A1a", "raw A1b", "raw A2", "raw B", "raw I", "raw invalid"])
    }

    func testSourceRowSorterOrdersCameraLettersBeforeRollAndClipNumbers() {
        let names = [
            "Z_0001C002",
            "M0031_C002",
            "A_0031C002",
            "A_0002C010",
            "B_0001C001",
            "Z_0001C001",
            "M0031_C001"
        ]
        let rows = names.enumerated().map { index, name in
            SourceRow(
                sourceFileID: "file",
                sheetID: "sheet",
                rowNumber: index + 2,
                values: [name, "raw-\(name)"]
            )
        }

        let result = SourceRowSorter.sort(rows: rows, clipNameColumnIndex: 0)

        XCTAssertTrue(result.unparsedRows.isEmpty)
        XCTAssertEqual(
            result.sortedRows.map { $0.values[0] },
            [
                "A_0002C010",
                "A_0031C002",
                "B_0001C001",
                "M0031_C001",
                "M0031_C002",
                "Z_0001C001",
                "Z_0001C002"
            ]
        )
        XCTAssertEqual(
            result.sortedRows.map { $0.values[1] },
            [
                "raw-A_0002C010",
                "raw-A_0031C002",
                "raw-B_0001C001",
                "raw-M0031_C001",
                "raw-M0031_C002",
                "raw-Z_0001C001",
                "raw-Z_0001C002"
            ]
        )
    }

    func testSourceValidationResolvesComparedColumnsByExactHeaderAcrossDifferentOrders() {
        let firstSheet = SourceSheet(sourceFileID: "one", name: "one.csv")
        let secondSheet = SourceSheet(sourceFileID: "two", name: "two.csv")

        let firstTable = SourceTable(
            sheet: firstSheet,
            headers: [
                SourceHeader(sourceFileID: "one", sheetID: firstSheet.id, columnIndex: 0, name: "Clip Name"),
                SourceHeader(sourceFileID: "one", sheetID: firstSheet.id, columnIndex: 1, name: "Value"),
                SourceHeader(sourceFileID: "one", sheetID: firstSheet.id, columnIndex: 2, name: "Blank")
            ],
            rows: [
                SourceRow(sourceFileID: "one", sheetID: firstSheet.id, rowNumber: 2, values: ["B_0012C001", "raw B", ""])
            ]
        )
        let secondTable = SourceTable(
            sheet: secondSheet,
            headers: [
                SourceHeader(sourceFileID: "two", sheetID: secondSheet.id, columnIndex: 0, name: "Blank"),
                SourceHeader(sourceFileID: "two", sheetID: secondSheet.id, columnIndex: 1, name: "Clip Name"),
                SourceHeader(sourceFileID: "two", sheetID: secondSheet.id, columnIndex: 2, name: "Value")
            ],
            rows: [
                SourceRow(sourceFileID: "two", sheetID: secondSheet.id, rowNumber: 2, values: ["", "B_0012C001", "raw B"])
            ]
        )

        let result = SourceValidationEngine.validate(
            tables: [firstTable, secondTable],
            configuration: SourceValidationConfiguration(
                clipNameHeaderName: "Clip Name",
                comparedHeaderNames: ["Value", "Blank"]
            )
        )

        XCTAssertTrue(result.issues.isEmpty)
        XCTAssertEqual(result.preparedRows.count, 1)
        XCTAssertEqual(result.preparedRows[0].values, ["B_0012C001", "raw B", ""])
        XCTAssertEqual(result.fileStates["one"], .passed)
        XCTAssertEqual(result.fileStates["two"], .passed)
    }

    func testSourceValidationBlocksConflictingDuplicatesAndUnparsedClipNames() {
        let firstSheet = SourceSheet(sourceFileID: "one", name: "one.csv")
        let secondSheet = SourceSheet(sourceFileID: "two", name: "two.csv")
        let firstHeaders = [
            SourceHeader(sourceFileID: "one", sheetID: firstSheet.id, columnIndex: 0, name: "Clip Name"),
            SourceHeader(sourceFileID: "one", sheetID: firstSheet.id, columnIndex: 1, name: "Value")
        ]
        let secondHeaders = [
            SourceHeader(sourceFileID: "two", sheetID: secondSheet.id, columnIndex: 0, name: "Clip Name"),
            SourceHeader(sourceFileID: "two", sheetID: secondSheet.id, columnIndex: 1, name: "Value")
        ]

        let result = SourceValidationEngine.validate(
            tables: [
                SourceTable(
                    sheet: firstSheet,
                    headers: firstHeaders,
                    rows: [SourceRow(sourceFileID: "one", sheetID: firstSheet.id, rowNumber: 2, values: ["A_0031C001", "first"])]
                ),
                SourceTable(
                    sheet: secondSheet,
                    headers: secondHeaders,
                    rows: [
                        SourceRow(sourceFileID: "two", sheetID: secondSheet.id, rowNumber: 2, values: ["A_0031C001", "second"]),
                        SourceRow(sourceFileID: "two", sheetID: secondSheet.id, rowNumber: 3, values: ["malformed", "raw"])
                    ]
                )
            ],
            configuration: SourceValidationConfiguration(
                clipNameHeaderName: "Clip Name",
                comparedHeaderNames: ["Value"]
            )
        )

        XCTAssertEqual(result.issues.count, 3)
        XCTAssertEqual(result.issues.filter { $0.message.contains("Duplicate clip") }.count, 2)
        XCTAssertEqual(result.issues.filter { $0.message.contains("could not be parsed") }.count, 1)
        XCTAssertEqual(result.fileStates["one"], .blocked)
        XCTAssertEqual(result.fileStates["two"], .blocked)
        XCTAssertEqual(result.preparedRows.map { $0.values[0] }, ["A_0031C001", "A_0031C001", "malformed"])
    }

    func testStoreValidationUpdatesFileStatesAndReviewGate() throws {
        let store = WorkflowStore()
        let firstURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Clip Name,Value\nA_0031C001,first\n"
        )
        let secondURL = try makeTemporaryFile(
            extension: "csv",
            contents: "Clip Name,Value\nA_0031C001,second\n"
        )
        defer {
            removeTemporaryFile(firstURL)
            removeTemporaryFile(secondURL)
        }

        store.handleImportedFiles(.success([firstURL, secondURL]))
        store.advance()
        store.validateSourceRows(
            using: SourceValidationConfiguration(
                clipNameHeaderName: "Clip Name",
                comparedHeaderNames: ["Value"]
            )
        )

        XCTAssertEqual(store.session.sourceFiles.map(\.validationState), [.blocked, .blocked])
        XCTAssertEqual(store.session.validationIssues.count, 2)
        XCTAssertFalse(store.canContinue)
    }

    func testOutputRowGeneratorCopiesRawValuesAndAutoFillsSystemFields() throws {
        let sheet = SourceSheet(sourceFileID: "file", name: "metadata.csv")
        let table = SourceTable(
            sheet: sheet,
            headers: [
                SourceHeader(sourceFileID: "file", sheetID: sheet.id, columnIndex: 0, name: "Name"),
                SourceHeader(sourceFileID: "file", sheetID: sheet.id, columnIndex: 1, name: "Manufacturer")
            ],
            rows: [
                SourceRow(sourceFileID: "file", sheetID: sheet.id, rowNumber: 2, values: ["a_0031C001", "ARRI ALEXA 35"])
            ]
        )
        let outputColumns = [
            OutputColumn(id: "clip", name: "Clip Name or Filename", sourceHeaderID: "Name", kind: .template),
            OutputColumn(id: "camera-name", name: "Camera Name", kind: .systemGenerated, systemField: .cameraName),
            OutputColumn(id: "camera-angle", name: "Camera Angle", kind: .systemGenerated, systemField: .cameraAngle),
            OutputColumn(id: "q", name: "Q", kind: .systemGenerated, systemField: .q),
            OutputColumn(id: "manufacturer", name: "Manufacturer", sourceHeaderID: "Manufacturer", kind: .template)
        ]

        let rows = try OutputRowGenerator.generate(
            tables: [table],
            rows: table.rows,
            outputColumns: outputColumns,
            validationConfiguration: SourceValidationConfiguration(
                clipNameHeaderName: "Name",
                comparedHeaderNames: []
            ),
            qValue: "Q5"
        )

        XCTAssertEqual(rows.count, 1)
        XCTAssertEqual(rows[0].values, ["a_0031C001", "A", "A", "05", "ARRI ALEXA 35"])
    }

    func testOutputRowGeneratorLeavesMissingSourceColumnsBlank() throws {
        let sheet = SourceSheet(sourceFileID: "file", name: "metadata.csv")
        let table = SourceTable(
            sheet: sheet,
            headers: [SourceHeader(sourceFileID: "file", sheetID: sheet.id, columnIndex: 0, name: "Name")],
            rows: [SourceRow(sourceFileID: "file", sheetID: sheet.id, rowNumber: 2, values: ["B_0012C001"])]
        )
        let outputColumn = OutputColumn(
            id: "missing",
            name: "VFX",
            sourceHeaderID: "VFX",
            kind: .template
        )

        let rows = try OutputRowGenerator.generate(
            tables: [table],
            rows: table.rows,
            outputColumns: [outputColumn],
            validationConfiguration: SourceValidationConfiguration(
                clipNameHeaderName: "Name",
                comparedHeaderNames: []
            ),
            qValue: nil
        )

        XCTAssertEqual(rows[0].values, [""])
    }

    private func makeTemporaryFile(extension fileExtension: String, contents: String = "") throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(fileExtension)
        try Data(contents.utf8).write(to: url)
        return url
    }

    private func removeTemporaryFile(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }

    private func makeIsolatedStore() -> WorkflowStore {
        let suiteName = "MetaNotesAppTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        return WorkflowStore(preferences: AppPreferences(defaults: defaults))
    }

    private func sanitizedMetadataURLs() throws -> [URL] {
        let fixtures = [
            (camera: "A", count: 100),
            (camera: "B", count: 77),
            (camera: "I", count: 44)
        ]

        return try fixtures.map { fixture in
            let contents = sanitizedMetadataCSV(
                camera: fixture.camera,
                rowCount: fixture.count
            )
            return try makeTemporaryFile(extension: "csv", contents: contents)
        }
    }

    private func loadSanitizedMetadataTables() throws -> [SourceTable] {
        let urls = try sanitizedMetadataURLs()
        defer { urls.forEach(removeTemporaryFile) }
        return try urls.map { url in
            try SourceDataLoader.loadCSV(from: SourceFile(url: url))
        }
    }

    private func sanitizedMetadataCSV(camera: String, rowCount: Int) -> String {
        let headers = [
            "Shooting Day", "Shooting Date", "Name", "Volumes", "Duration", "File Size",
            "TC Start", "TC End", "In/Out Duration", "Project FPS", "Audio Codec", "Resolution",
            "Codec", "File Type", "Reel/Tape", "Recording Date", "Camera", "Manufacturer",
            "Recorder Model", "Serial Number", "Firmware Version", "Lens Model", "T-Stop",
            "Focal Length", "EI/ISO (clip)", "WB (clip)", "Tint (clip)", "ND Filter", "Shutter",
            "Shutter Angle", "Sensor FPS", "Camera Tilt [°]", "Camera Roll [°]", "Focus Distance",
            "Anamorphic", "Rotation", "Rec. Color Space", "QC Note"
        ]
        let headerLine = headers.map(csvEscaped).joined(separator: ",")
        let rows = (1...rowCount).map { index in
            let clipName = "\(camera)_\(String(format: "%04d", index))C001"
            let values = headers.map { header in
                switch header {
                case "Name": clipName
                case "Camera": camera
                case "QC Note": "synthetic fixture"
                default: "fixture-(index)"
                }
            }
            return values.map(csvEscaped).joined(separator: ",")
        }
        return ([headerLine] + rows).joined(separator: "\n") + "\n"
    }

    private func csvEscaped(_ value: String) -> String {
        guard value.contains(where: { $0 == "," || $0 == "\"" || $0 == "\n" }) else {
            return value
        }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    private func authoritativeTemplateURL() -> URL {
        projectRootURL().appendingPathComponent("Brief/Shot Log Template/Shot Log Template.csv")
    }

    private func projectRootURL() -> URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    private func clipName(
        for row: SourceRow,
        in tables: [SourceTable],
        headerName: String
    ) -> String {
        guard let table = tables.first(where: { $0.sheet.id == row.sheetID }),
              let header = table.headers.first(where: { $0.name == headerName }),
              row.values.indices.contains(header.columnIndex) else {
            return ""
        }

        return row.values[header.columnIndex]
    }

    private func isSortedByClipName(_ names: [String]) -> Bool {
        zip(names, names.dropFirst()).allSatisfy { leftName, rightName in
            guard let left = ClipNameParser.parse(leftName),
                  let right = ClipNameParser.parse(rightName) else {
                return false
            }

            if left.cameraLetter != right.cameraLetter {
                return left.cameraLetter < right.cameraLetter
            }
            if left.rollNumber != right.rollNumber {
                return left.rollNumber < right.rollNumber
            }
            if left.clipNumber != right.clipNumber {
                return left.clipNumber < right.clipNumber
            }
            if left.originalClipName != right.originalClipName {
                return left.originalClipName < right.originalClipName
            }
            return true
        }
    }
}
