/* AE Skeleton Panel Controller */
(function () {
  function $(id) {
    return document.getElementById(id);
  }

  function showToast(message, type) {
    var el = $('toast');
    el.textContent = message;
    el.className = 'toast ' + (type || 'info');
    el.classList.remove('hidden');
    clearTimeout(showToast._timer);
    showToast._timer = setTimeout(function () {
      el.classList.add('hidden');
    }, 3200);
  }

  function appendLog(label, payload) {
    var logEl = $('output-log');
    var timestamp = new Date().toLocaleTimeString();
    var text = typeof payload === 'string' ? payload : JSON.stringify(payload, null, 2);
    logEl.textContent = '[' + timestamp + '] ' + label + '\n' + text + '\n\n' + logEl.textContent;
  }

  async function refreshProjectInfo() {
    try {
      var info = await window.CEPBridge.getProjectInfo();
      if (!info || !info.ok) {
        $('project-name').textContent = 'No project available';
        $('project-meta').textContent = (info && info.error) || 'Open a project in After Effects.';
        $('active-comp').classList.add('hidden');
        return;
      }

      $('project-name').textContent = info.projectName;
      $('project-meta').textContent =
        'AE ' + info.appVersion + ' • ' + info.compCount + ' comps • ' + info.footageCount + ' footage items';

      var activeCompEl = $('active-comp');
      if (info.activeComp) {
        activeCompEl.textContent =
          'Active Comp: ' +
          info.activeComp.name +
          ' (' +
          info.activeComp.width +
          'x' +
          info.activeComp.height +
          ', ' +
          info.activeComp.duration +
          's, ' +
          info.activeComp.numLayers +
          ' layers)';
        activeCompEl.classList.remove('hidden');
      } else {
        activeCompEl.classList.add('hidden');
      }

      appendLog('Project Info', info);
    } catch (err) {
      showToast(err.message, 'error');
      appendLog('Error', err.message);
    }
  }

  async function onCreateComp() {
    var name = $('comp-name-input').value.trim() || 'Skeleton Comp';
    try {
      var res = await window.CEPBridge.createSampleComp(name, 1920, 1080, 10);
      if (!res.ok) {
        showToast(res.error || 'Failed to create comp', 'error');
        appendLog('Create Comp Failed', res);
        return;
      }
      showToast('Created comp: ' + res.compName, 'success');
      appendLog('Created Comp', res);
      await refreshProjectInfo();
    } catch (err) {
      showToast(err.message, 'error');
      appendLog('Error', err.message);
    }
  }

  async function onAddTextLayer() {
    try {
      var res = await window.CEPBridge.addSampleTextLayer('Hello from AE Skeleton');
      if (!res.ok) {
        showToast(res.error || 'Failed to add text layer', 'error');
        appendLog('Add Text Layer Failed', res);
        return;
      }
      showToast('Added text layer to ' + res.compName, 'success');
      appendLog('Added Text Layer', res);
      await refreshProjectInfo();
    } catch (err) {
      showToast(err.message, 'error');
      appendLog('Error', err.message);
    }
  }

  function init() {
    var badge = $('env-badge');
    if (window.CEPBridge.isCep()) {
      badge.textContent = 'AE CEP';
      badge.classList.add('cep');
    } else {
      badge.textContent = 'Browser Preview';
    }

    $('refresh-btn').addEventListener('click', refreshProjectInfo);
    $('create-comp-btn').addEventListener('click', onCreateComp);
    $('add-text-btn').addEventListener('click', onAddTextLayer);
    $('clear-log-btn').addEventListener('click', function () {
      $('output-log').textContent = 'Ready.';
    });

    refreshProjectInfo();
  }

  document.addEventListener('DOMContentLoaded', init);
})();
