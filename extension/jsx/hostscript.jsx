/* After Effects ExtendScript Host Template (ES3 compatible) */

function _aeEscapeStr(str) {
  var s = String(str === null || str === undefined ? "" : str);
  return '"' + s
    .replace(/\\/g, "\\\\")
    .replace(/"/g, '\\"')
    .replace(/\r/g, "\\r")
    .replace(/\n/g, "\\n")
    .replace(/\t/g, "\\t") + '"';
}

function _aeToJson(val) {
  if (val === null || val === undefined) return "null";
  var t = typeof val;
  if (t === "number" || t === "boolean") return String(val);
  if (t === "string") return _aeEscapeStr(val);
  if (val instanceof Array) {
    var arrOut = [];
    for (var i = 0; i < val.length; i++) {
      arrOut.push(_aeToJson(val[i]));
    }
    return "[" + arrOut.join(",") + "]";
  }
  var objOut = [];
  for (var k in val) {
    if (val.hasOwnProperty(k)) {
      objOut.push(_aeEscapeStr(k) + ":" + _aeToJson(val[k]));
    }
  }
  return "{" + objOut.join(",") + "}";
}

/**
 * Returns basic info about the active After Effects project and active composition.
 */
function ae_getProjectInfo() {
  try {
    if (!app || !app.project) {
      return _aeToJson({ ok: false, error: "No active After Effects project." });
    }

    var proj = app.project;
    var projFile = proj.file;
    var activeComp = proj.activeItem instanceof CompItem ? proj.activeItem : null;

    var compCount = 0;
    var footageCount = 0;
    for (var i = 1; i <= proj.numItems; i++) {
      var item = proj.item(i);
      if (item instanceof CompItem) {
        compCount++;
      } else if (item instanceof FootageItem) {
        footageCount++;
      }
    }

    return _aeToJson({
      ok: true,
      appVersion: app.version,
      projectName: projFile ? projFile.name : "Untitled Project.aep",
      projectPath: projFile ? projFile.fsName : "",
      saved: Boolean(projFile),
      numItems: proj.numItems,
      compCount: compCount,
      footageCount: footageCount,
      activeComp: activeComp ? {
        name: activeComp.name,
        width: activeComp.width,
        height: activeComp.height,
        duration: Math.round(activeComp.duration * 100) / 100,
        frameRate: Math.round(activeComp.frameRate * 100) / 100,
        numLayers: activeComp.numLayers
      } : null
    });
  } catch (err) {
    return _aeToJson({ ok: false, error: err.toString() });
  }
}

/**
 * Example undo-safe ExtendScript action: creates a new composition and opens it.
 */
function ae_createSampleComp(name, width, height, duration) {
  app.beginUndoGroup("Create Sample Composition");
  try {
    var compName = name || "Skeleton Comp";
    var w = Number(width) || 1920;
    var h = Number(height) || 1080;
    var d = Number(duration) || 10;

    var comp = app.project.items.addComp(compName, w, h, 1.0, d, 30);
    comp.openInViewer();

    return _aeToJson({
      ok: true,
      compName: comp.name,
      width: comp.width,
      height: comp.height,
      duration: comp.duration
    });
  } catch (err) {
    return _aeToJson({ ok: false, error: err.toString() });
  } finally {
    app.endUndoGroup();
  }
}

/**
 * Example undo-safe ExtendScript action: adds a text layer to the active composition.
 */
function ae_addSampleTextLayer(text) {
  app.beginUndoGroup("Add Sample Text Layer");
  try {
    var comp = app.project.activeItem;
    if (!(comp instanceof CompItem)) {
      return _aeToJson({ ok: false, error: "Please select or open a composition first." });
    }

    var layer = comp.layers.addText(text || "Hello from AE Skeleton");
    return _aeToJson({
      ok: true,
      layerName: layer.name,
      compName: comp.name
    });
  } catch (err) {
    return _aeToJson({ ok: false, error: err.toString() });
  } finally {
    app.endUndoGroup();
  }
}
