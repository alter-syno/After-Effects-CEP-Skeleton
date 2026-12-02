/* General-purpose CEP <-> ExtendScript & Node.js bridge */
(function (global) {
  var isCep = typeof window.__adobe_cep__ !== 'undefined';
  var csInterface = isCep && typeof CSInterface !== 'undefined' ? new CSInterface() : null;

  function quoteArg(val) {
    return JSON.stringify(val === undefined ? null : val);
  }

  /**
   * Calls an ExtendScript function in jsx/hostscript.jsx and resolves with raw string output.
   */
  function evalScript(script) {
    return new Promise(function (resolve, reject) {
      if (!csInterface) {
        reject(new Error('Not running inside Adobe CEP host.'));
        return;
      }
      csInterface.evalScript(script, function (result) {
        if (result === 'EvalScript error.') {
          reject(new Error('ExtendScript evaluation failed.'));
          return;
        }
        resolve(result);
      });
    });
  }

  /**
   * Calls an ExtendScript function by name with JSON-serialized arguments and parses JSON result.
   */
  async function callHost(fnName) {
    var args = Array.prototype.slice.call(arguments, 1).map(quoteArg).join(', ');
    var raw = await evalScript(fnName + '(' + args + ')');
    try {
      return JSON.parse(raw);
    } catch (e) {
      return { ok: false, error: 'Invalid JSON from host: ' + raw };
    }
  }

  function getProjectInfo() {
    if (!isCep) {
      return Promise.resolve({
        ok: true,
        previewMode: true,
        appVersion: 'Browser Preview',
        projectName: 'Demo_Project.aep',
        projectPath: '',
        saved: false,
        numItems: 0,
        compCount: 0,
        footageCount: 0,
        activeComp: null
      });
    }
    return callHost('ae_getProjectInfo');
  }

  function createSampleComp(name, width, height, duration) {
    if (!isCep) {
      return Promise.resolve({
        ok: true,
        previewMode: true,
        compName: name || 'Skeleton Comp',
        width: width || 1920,
        height: height || 1080,
        duration: duration || 10
      });
    }
    return callHost('ae_createSampleComp', name, width, height, duration);
  }

  function addSampleTextLayer(text) {
    if (!isCep) {
      return Promise.resolve({
        ok: true,
        previewMode: true,
        layerName: text || 'Hello from AE Skeleton',
        compName: 'Preview Comp'
      });
    }
    return callHost('ae_addSampleTextLayer', text);
  }

  global.CEPBridge = {
    isCep: function () {
      return isCep;
    },
    getCSInterface: function () {
      return csInterface;
    },
    evalScript: evalScript,
    callHost: callHost,
    getProjectInfo: getProjectInfo,
    createSampleComp: createSampleComp,
    addSampleTextLayer: addSampleTextLayer
  };
})(window);
