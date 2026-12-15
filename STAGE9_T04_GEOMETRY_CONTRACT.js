/*
 * S9-T04 geometry contract
 *
 * This file stores target geometry in the app-window coordinate system.
 * Base lock values are authoritative. Native values are derived from base
 * values and must not be edited independently.
 *
 * Live DOM measurements are diagnostic observations. They do not overwrite
 * this contract.
 */

(function defineMetaNotesGeometry(global) {
  const nativeScale = 1.3;

  const rect = (x, y, width, height) => Object.freeze({ x, y, width, height });
  const size = (width, height) => Object.freeze({ width, height });
  const scaleRect = (value, scale = nativeScale) => rect(
    value.x * scale,
    value.y * scale,
    value.width * scale,
    value.height * scale,
  );
  const scaleSize = (value, scale = nativeScale) => size(
    value.width * scale,
    value.height * scale,
  );

  const base = Object.freeze({
    app: size(506, 420.192),
    windowBar: rect(0, 0, 506, 46.221),
    body: rect(0, 46.221, 506, 373.971),
    addFiles: Object.freeze({
      dropZone: rect(14.17, 64.44, 174.06, 331.46),
      filePanel: rect(223.65, 64.44, 261.10, 228.71),
      nextPanel: rect(223.65, 316.35, 261.10, 79.55),
    }),
    reviewFiles: Object.freeze({
      dropZone: rect(14.17, 64.44, 174.06, 331.46),
      filePanel: rect(223.65, 64.44, 261.10, 228.71),
      nextPanel: rect(223.65, 316.35, 261.10, 79.55),
    }),
    columnsMapping: Object.freeze({
      mappingSurface: rect(35.42, 71.52, 435.16, 323.37),
      mappingContent: rect(57.18, 88.93, 391.64, 288.56),
      columnMiniPanelRow: size(391.64, 21),
      sourceDropField: size(165.21, 13),
    }),
    qAutoFill: Object.freeze({
      qSurface: rect(35.42, 71.52, 435.16, 323.37),
      qContent: rect(57.18, 91.10, 391.64, 284.21),
    }),
    generateVerify: Object.freeze({
      surface: rect(35.42, 71.52, 435.16, 323.37),
    }),
    saveExport: Object.freeze({
      surface: rect(35.42, 71.52, 435.16, 323.37),
    }),
  });

  const deriveScaled = (value) => {
    if (value && typeof value === 'object' && 'x' in value) return scaleRect(value);
    if (value && typeof value === 'object' && 'width' in value) return scaleSize(value);
    return value;
  };

  const native = Object.freeze({
    app: scaleSize(base.app),
    windowBar: scaleRect(base.windowBar),
    body: scaleRect(base.body),
    addFiles: Object.freeze({
      dropZone: deriveScaled(base.addFiles.dropZone),
      filePanel: deriveScaled(base.addFiles.filePanel),
      nextPanel: deriveScaled(base.addFiles.nextPanel),
    }),
    reviewFiles: Object.freeze({
      dropZone: deriveScaled(base.reviewFiles.dropZone),
      filePanel: deriveScaled(base.reviewFiles.filePanel),
      nextPanel: deriveScaled(base.reviewFiles.nextPanel),
    }),
    columnsMapping: Object.freeze({
      mappingSurface: deriveScaled(base.columnsMapping.mappingSurface),
      mappingContent: deriveScaled(base.columnsMapping.mappingContent),
      columnMiniPanelRow: deriveScaled(base.columnsMapping.columnMiniPanelRow),
      sourceDropField: deriveScaled(base.columnsMapping.sourceDropField),
    }),
    qAutoFill: Object.freeze({
      qSurface: deriveScaled(base.qAutoFill.qSurface),
      qContent: deriveScaled(base.qAutoFill.qContent),
    }),
    generateVerify: Object.freeze({
      surface: deriveScaled(base.generateVerify.surface),
    }),
    saveExport: Object.freeze({
      surface: deriveScaled(base.saveExport.surface),
    }),
  });

  const interfaces = Object.freeze({
    addFiles: Object.freeze({
      label: 'Add Files',
      source: 'stage2c-option3-monitor-split-v0-13.html',
      base: base.addFiles,
      native: native.addFiles,
    }),
    reviewFiles: Object.freeze({
      label: 'Review Files',
      source: 'stage2d-add-files-inline-validation-v1-9.html',
      base: base.reviewFiles,
      native: native.reviewFiles,
    }),
    columnsMapping: Object.freeze({
      label: 'Columns & Mapping',
      source: 'stage2e-columns-mapping-v1-5.html',
      base: base.columnsMapping,
      native: native.columnsMapping,
    }),
    qAutoFill: Object.freeze({
      label: 'Q & Auto-fill',
      source: 'stage2f-q-autofill-v0-4.html',
      base: base.qAutoFill,
      native: native.qAutoFill,
    }),
    generateVerify: Object.freeze({
      label: 'Generate & Verify',
      source: 'stage2g-generate-verify-v0-11.html',
      base: base.generateVerify,
      native: native.generateVerify,
    }),
    saveExport: Object.freeze({
      label: 'Save / Export',
      source: 'stage2h-save-export-v0-3.html',
      base: base.saveExport,
      native: native.saveExport,
    }),
  });

  global.MetaNotesGeometry = Object.freeze({
    version: 's9-t04-p1-v0-1',
    nativeScale,
    base,
    native,
    interfaces,
    rect,
    size,
    scaleRect,
    scaleSize,
  });
})(typeof window === 'undefined' ? globalThis : window);
