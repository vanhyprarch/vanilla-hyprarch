import Quickshell.Services.Pipewire
import qs.widgets

DockButton {
    id: root

    readonly property PwNodeAudio audio: Pipewire.defaultAudioSink?.audio ?? null

    icon: !audio || audio.muted || audio.volume <= 0 ? "volume-off"
        : audio.volume <= 0.33 ? "volume"
            : audio.volume <= 0.66 ? "volume-1" : "volume-2"
    onClicked: panel.toggle()

    // Volume and mute are only updated for tracked nodes.
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    AudioPanel {
        id: panel

        dock: root.dock
        anchorItem: root
    }
}
