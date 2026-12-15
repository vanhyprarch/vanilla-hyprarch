pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.common
import qs.services
import qs.widgets

// Super + Space: starts applications and leads to everything else. It is made
// of pages; choosing an entry opens another page or does something.
Overlay {
    id: root

    required property Overlay backgroundPicker
    required property Overlay loginPicker

    implicitWidth: Math.min(Style.px(720), availableWidth)
    implicitHeight: Math.min(Style.px(620), availableHeight)

    SearchWindow {
        id: center

        // An entry is an object with a label, a detail, an icon, keywords that
        // the search also looks at, and run(), called when it is chosen. For
        // "plainIcon" see AppIcon.action.
        component Page: QtObject {
            property string title
            // Instead of the name of the whole window.
            property string heading
            // Without a placeholder the page has no search field.
            property string placeholder
            property string empty: "No matching apps or actions"
            property var entries: []
            // What a search goes through, if not just the entries.
            property var searched: entries
        }

        // From the main page to the one on screen.
        property var trail: [main]
        readonly property Page page: trail[trail.length - 1]
        readonly property string words: query.toLowerCase().replace(/\s+/g, " ").trim()
        readonly property var entries: words === "" ? page.entries
            : page.searched.map(entry => ({ entry, rank: rank(entry) }))
                .filter(match => match.rank < 4)
                .sort((a, b) => a.rank - b.rank || (a.entry.group ?? 0) - (b.entry.group ?? 0)
                    || a.entry.label.localeCompare(b.entry.label))
                .map(match => match.entry)

        function rank(entry: var): int {
            const label = entry.label.toLowerCase()
            return label === words ? 0 : label.startsWith(words) ? 1
                : label.includes(words) ? 2
                    : (entry.keywords ?? "").toLowerCase().includes(words) ? 3 : 4
        }

        function open(page: Page): void {
            trail = [...trail, page]
            query = ""
            current = 0
        }

        // See scripts/software.
        function software(...task): void {
            Popups.close()
            Session.runText(["bash", Quickshell.shellPath("scripts/software"), ...task])
        }

        title: page.heading || "Super + Space"
        backLabel: trail.length > 1 ? "Back" : "Close"
        searchable: page.placeholder !== ""
        placeholder: page.placeholder
        empty: page.empty
        footer: entries.length === 1 ? "1 result" : entries.length + " results"
        model: entries
        // An entry that cannot be used at the moment has no run().
        onActivated: index => entries[index].run?.()
        onBack: {
            if (trail.length === 1) {
                Popups.close()
                return
            }
            trail = trail.slice(0, -1)
            query = ""
            current = 0
        }

        heading: SectionHeading {
            height: Style.px(16)
            text: center.page === main && center.words !== "" ? "Results" : center.page.title
        }

        delegate: ActionRow {
            id: row

            required property int index
            required property var modelData

            width: center.rowWidth
            text: modelData.label
            detail: modelData.detail
            danger: modelData.danger ?? false
            enabled: modelData.run !== undefined
            selected: modelData.selected ?? false
            // Lighter than the row chosen with the keyboard.
            selectedColor: Theme.hover
            current: index === center.current
            onActivated: center.activated(index)

            leading: AppIcon {
                icon: row.modelData.icon
                action: row.modelData.plainIcon ?? false
                size: Style.iconSize
            }
        }

        Page {
            id: main

            title: "Choose a section"
            placeholder: "Search apps and actions"
            searched: entries.filter(entry => entry.keywords).concat(apps.entries, power.entries)
            entries: [
                { label: "Apps", detail: "Launch an installed application",
                    icon: "applications-all", run: () => center.open(apps) },
                { label: "Install", detail: "Find and install packages",
                    icon: "system-software-install", keywords: "packages software pacman add",
                    run: () => center.software("install") },
                { label: "Remove", detail: "Cleanly uninstall installed packages",
                    icon: "edit-delete", plainIcon: true,
                    keywords: "packages software pacman uninstall delete",
                    run: () => center.software("remove") },
                { label: "Update", detail: "Update the system, Flatpak or Vanilla HyprArch",
                    icon: "system-software-update", keywords: "upgrade system flatpak pacman",
                    run: () => center.open(updates) },
                { label: "Style", detail: "Choose desktop appearance",
                    icon: "preferences-desktop-wallpaper", keywords: "appearance background wallpaper",
                    run: () => center.open(style) },
                { label: "Default Apps", detail: "Choose browser, terminal, and text editor",
                    icon: "preferences-desktop-default-applications",
                    keywords: "browser terminal text editor", run: () => center.open(defaults) },
                { label: "Dictation", detail: "Type with your voice by holding F9",
                    icon: "audio-input-microphone", keywords: "voice speech microphone voxtype f9",
                    run: () => center.open(dictation) },
                { label: "Power", detail: "Lock, suspend, or end the session",
                    icon: "system-shutdown", plainIcon: true, run: () => center.open(power) }
            ]
        }

        Page {
            id: apps

            title: "Apps"
            placeholder: "Search applications"
            entries: DesktopEntries.applications.values.map(entry => ({
                label: entry.name,
                detail: entry.genericName || entry.comment || "Application",
                icon: entry.icon,
                keywords: [entry.genericName, entry.comment, entry.id, ...entry.keywords].join(" "),
                group: 1,
                run: () => {
                    Popups.close()
                    Apps.launch(entry)
                }
            })).sort((a, b) => a.label.localeCompare(b.label))
        }

        Page {
            id: updates

            title: "Update"
            placeholder: "Search update actions"
            entries: [
                { label: "System", detail: "Update Arch packages with pacman",
                    icon: "system-software-update", keywords: "arch packages pacman",
                    run: () => center.software("update-system") },
                { label: "Flatpak", detail: "Update installed Flatpak apps and runtimes",
                    icon: "package-x-generic", keywords: "applications apps runtimes",
                    run: () => center.software("update-flatpak") },
                { label: "Vanilla HyprArch", detail: "Update to the latest published release",
                    icon: "system-software-update", keywords: "release",
                    run: () => center.software("update-desktop") }
            ]
        }

        Page {
            id: style

            title: "Style"
            placeholder: "Search style actions"
            entries: [
                { label: "Choose background", detail: "Browse the current mode's backgrounds",
                    icon: "preferences-desktop-wallpaper", keywords: "wallpaper style appearance",
                    run: () => root.backgroundPicker.toggle() },
                { label: "Login and lock screen", detail: "Background of the login and lock screens",
                    icon: "system-lock-screen", keywords: "wallpaper style appearance greeter",
                    run: () => root.loginPicker.toggle() }
            ]
        }

        Page {
            id: defaults

            readonly property var categories: [
                { id: "browser", label: "Browser", icon: "web-browser" },
                { id: "terminal", label: "Terminal", icon: "utilities-terminal" },
                { id: "editor", label: "Text Editor", icon: "accessories-text-editor" }
            ]

            title: "Default Apps"
            placeholder: "Search default categories"
            entries: categories.map(category => {
                const known = DefaultApps.categories[category.id]
                return {
                    label: category.label,
                    detail: !known ? "Checking defaults…"
                        : DesktopEntries.byId(known.current)?.name ?? "No available default",
                    icon: category.icon,
                    run: () => {
                        choices.category = category
                        center.open(choices)
                    }
                }
            })
            Component.onCompleted: DefaultApps.refresh()
        }

        Page {
            id: choices

            property var category: defaults.categories[0]
            readonly property var known: DefaultApps.categories[category.id]

            title: category.label
            placeholder: "Search applications"
            empty: "No eligible installed applications"
            entries: (known?.choices ?? []).map(id => DesktopEntries.byId(id))
                .filter(entry => entry !== null)
                .map(entry => ({
                    label: entry.name,
                    detail: entry.id === known.current ? "Current default" : "Choose as default",
                    icon: entry.icon,
                    selected: entry.id === known.current,
                    run: () => DefaultApps.choose(category.id, entry.id)
                })).sort((a, b) => a.label.localeCompare(b.label))
        }

        Page {
            id: dictation

            readonly property var options: Settings.dictation
            readonly property var model: Dictation.models.find(model => model.id === options.model)

            heading: "Dictation"
            title: Dictation.installed ? "Hold F9 and speak" : "Not installed"
            entries: [
                { label: "Model", detail: model?.label ?? options.model,
                    icon: "audio-input-microphone", run: () => center.open(models) },
                { label: "Languages", icon: "preferences-desktop-locale",
                    detail: Dictation.languages.filter(language =>
                        options.languages.includes(language.id))
                        .map(language => language.label).join(" + ") || "Automatic detection",
                    run: () => center.open(languages) },
                { label: "Maximum recording", icon: "appointment-soon", plainIcon: true,
                    detail: Dictation.durations.find(duration =>
                        duration.id === options.longest)?.label ?? options.longest + " seconds",
                    run: () => center.open(durations) },
                Dictation.installed
                    ? { label: "Uninstall", detail: "Remove Voxtype and the downloaded models",
                        icon: "edit-delete", plainIcon: true, danger: true,
                        run: () => center.software("remove-dictation") }
                    : { label: "Install", icon: "system-software-install",
                        detail: "Voxtype and the model above, " + (model?.size ?? "")
                            + " to download",
                        run: () => center.software("install-dictation", options.model) }
            ]
            Component.onCompleted: Dictation.refresh()
        }

        Page {
            id: models

            heading: "Dictation"
            title: "Choose a model"
            entries: Dictation.models.map(model => {
                const here = Dictation.downloaded.includes(model.id)
                const current = Settings.dictation.model === model.id
                return {
                    label: model.label,
                    detail: (current ? "Current model · " : "")
                        + (here ? "Downloaded" : model.size + " to download"),
                    icon: "audio-input-microphone",
                    selected: current,
                    run: () => {
                        // Before the installation it is only a choice.
                        if (here || !Dictation.installed)
                            Dictation.useModel(model.id)
                        else
                            center.software("download-model", model.id)
                    }
                }
            })
        }

        Page {
            id: languages

            readonly property var chosen: Settings.dictation.languages

            heading: "Dictation"
            title: Dictation.englishOnly ? "The current model only knows English"
                : "Choose up to 3 languages"
            entries: [
                { label: "Automatic detection", detail: "Any language the model knows",
                    icon: "system-search", plainIcon: true, selected: chosen.length === 0,
                    run: Dictation.englishOnly ? undefined
                        : () => Settings.dictation.languages = [] }
            ].concat(Dictation.languages.map(language => {
                const selected = chosen.includes(language.id)
                return {
                    label: language.label,
                    detail: selected ? "Selected" : "Not selected",
                    icon: selected ? "checkmark" : "draw-rectangle",
                    plainIcon: true,
                    selected,
                    run: Dictation.englishOnly || !selected && chosen.length === 3
                        ? undefined : () => Dictation.toggleLanguage(language.id)
                }
            }))
        }

        Page {
            id: durations

            heading: "Dictation"
            title: "Maximum recording"
            entries: Dictation.durations.map(duration => ({
                label: duration.label,
                detail: duration.id === Settings.dictation.longest ? "Current choice"
                    : "Recording stops by itself after this time",
                icon: "appointment-soon",
                plainIcon: true,
                selected: duration.id === Settings.dictation.longest,
                run: () => Settings.dictation.longest = duration.id
            }))
        }

        Page {
            id: power

            title: "Power"
            placeholder: "Search power actions"
            entries: Power.actions.map(action => ({
                label: action.label,
                detail: action.confirm ? "Confirmation required" : "Runs immediately",
                icon: action.icon,
                plainIcon: true,
                keywords: action.keywords,
                group: 2,
                run: () => {
                    if (!action.confirm) {
                        Power.run(action)
                        return
                    }
                    confirmation.action = action
                    center.open(confirmation)
                }
            }))
        }

        Page {
            id: confirmation

            property var action: Power.actions[0]

            heading: "Confirm power action"
            title: "Choose an action"
            entries: [
                { label: "Cancel", detail: "Return without " + action.label.toLowerCase(),
                    icon: "dialog-cancel", plainIcon: true, run: () => center.back() },
                { label: "Confirm " + action.label.toLowerCase(),
                    detail: "This action will run immediately", icon: action.icon,
                    plainIcon: true, danger: true,
                    run: () => Power.run(action) }
            ]
        }
    }
}
