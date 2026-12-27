import QtQuick
import Quickshell.Io

Process {
    id: root
    required property string inputJson
    signal received(string output)

    stdinEnabled: inputJson !== ""
    onStarted: {
        if (stdinEnabled) {
            write(inputJson);
            stdinEnabled = false; // Favorites reads through EOF before returning results.
        }
    }
    stdout: StdioCollector {
        onStreamFinished: root.received(text)
    }
}
