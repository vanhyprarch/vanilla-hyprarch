pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.common

// Typing with the voice while F9 is held. Voxtype does it: a package of its
// own, see voxtype/, which the command center installs and removes.
Singleton {
    id: root

    readonly property var models: [
        { id: "tiny", label: "Tiny — Multilingual", size: "74 MB" },
        { id: "tiny.en", label: "Tiny — English", size: "74 MB" },
        { id: "base", label: "Base — Multilingual", size: "141 MB" },
        { id: "base.en", label: "Base — English", size: "141 MB" },
        { id: "small", label: "Small — Multilingual", size: "465 MB" },
        { id: "small.en", label: "Small — English", size: "465 MB" },
        { id: "medium", label: "Medium — Multilingual", size: "1.4 GB" },
        { id: "medium.en", label: "Medium — English", size: "1.4 GB" },
        { id: "large-v3", label: "Large v3 — Multilingual", size: "2.9 GB" },
        { id: "large-v3-turbo", label: "Large v3 Turbo — Multilingual", size: "1.5 GB" }
    ]
    readonly property var languages: [
        { id: "en", label: "English" }, { id: "fr", label: "French" },
        { id: "de", label: "German" }, { id: "it", label: "Italian" },
        { id: "es", label: "Spanish" }, { id: "pt", label: "Portuguese" },
        { id: "nl", label: "Dutch" }, { id: "pl", label: "Polish" },
        { id: "zh", label: "Chinese" }, { id: "ja", label: "Japanese" },
        { id: "ko", label: "Korean" }, { id: "ru", label: "Russian" },
        { id: "ar", label: "Arabic" }
    ]
    // Seconds.
    readonly property var durations: [
        { id: 30, label: "30 seconds" }, { id: 60, label: "1 minute" },
        { id: 120, label: "2 minutes" }, { id: 300, label: "5 minutes" }
    ]

    readonly property bool englishOnly: Settings.dictation.model.endsWith(".en")

    // As of the last refresh().
    property bool installed: false
    property list<string> downloaded: []

    function refresh(): void {
        status.running = true
    }

    function useModel(id: string): void {
        Settings.dictation.model = id
        if (englishOnly)
            Settings.dictation.languages = ["en"]
        refresh()
    }

    // With more than one language the model works out which one it hears. With
    // none it considers all it knows, and gets short sentences wrong more often.
    function toggleLanguage(id: string): void {
        const chosen = Settings.dictation.languages
        Settings.dictation.languages = chosen.includes(id)
            ? chosen.filter(language => language !== id) : [...chosen, id]
    }

    GeneratedFile {
        name: "voxtype.env"
        reload: "systemctl --user try-restart vanhyprarch-voxtype.service"
        contents: "VOXTYPE_MODEL=" + Settings.dictation.model
            + "\nVOXTYPE_LANGUAGE=" + (Settings.dictation.languages.join(",") || "auto")
            + "\nVOXTYPE_MAX_DURATION_SECS=" + Settings.dictation.longest + "\n"
    }

    Process {
        id: status

        command: ["sh", "-c", "command -v voxtype; "
            + "ls \"${XDG_DATA_HOME:-$HOME/.local/share}/voxtype/models\" 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.split("\n")
                root.installed = lines[0].endsWith("/voxtype")
                root.downloaded = lines.map(line => /^ggml-(.+)\.bin$/.exec(line)?.[1])
                    .filter(model => model !== undefined)
            }
        }
    }
}
