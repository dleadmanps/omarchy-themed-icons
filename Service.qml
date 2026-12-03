import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// Themed App Icons: keeps every app's icon drawn in the theme's colors. The
// drawing is done by bin/themed-icons; this only says when.
//
//   when the list of apps changes   sync, which makes a template for a new
//                                   app or one whose icon changed
//   when Omarchy redraws its icons  theme, which recolors them, as on a
//                                   theme switch
//   when the plugin is disabled     unloaded, which puts every app's own
//                                   icon back
Item {
  id: root

  property var shell: null
  property var manifest: null

  readonly property string pluginDir: decodeURIComponent(String(Qt.resolvedUrl(".")).replace(/^file:\/\//, "")).replace(/\/$/, "")
  readonly property string script: pluginDir + "/bin/themed-icons"
  readonly property string revisionFile: Quickshell.env("HOME") + "/.local/state/omarchy/current/icons.revision"

  // One run at a time; a request during a run queues one more, since the run
  // may have read what changed before it changed.
  Process {
    id: runner
    property string queued: ""
    onExited: {
      if (queued !== "") {
        const next = queued
        queued = ""
        root.run(next)
      }
    }
  }

  function run(command) {
    if (runner.running) {
      // A sync draws as well, so it covers a queued theme redraw.
      if (runner.queued !== "sync") runner.queued = command
      return
    }
    runner.command = [root.script, command]
    runner.running = true
  }

  // Installing an app can change the list several times in a row.
  Timer {
    id: appsChanged
    interval: 2000
    onTriggered: root.run("sync")
  }

  Connections {
    target: DesktopEntries.applications
    function onValuesChanged() { appsChanged.restart() }
  }

  FileView {
    path: root.revisionFile
    watchChanges: true
    printErrors: false
    onFileChanged: root.run("theme")
  }

  Component.onCompleted: run("sync")
  Component.onDestruction: Util.execDetached(Util.shellQuote(root.script) + " unloaded")
}
