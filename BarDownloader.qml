import QtQuick
import qs.sdk

BarFace {
    id: root

    readonly property var mainObj: plugin ? plugin.main : null
    readonly property bool downloading: !root.isPreview && !!(mainObj && mainObj.isDownloading)
    readonly property bool postProc: !root.isPreview && !!(mainObj && mainObj.isPostProcessing)
    readonly property real pct: root.isPreview ? 64 : (mainObj ? Number(mainObj.progress || 0) : 0)
    readonly property bool hasLink: !root.isPreview && !!(mainObj && mainObj.hasDetectedLink)
    readonly property bool justDone: !root.isPreview && !!(mainObj && mainObj.justFinished)
    readonly property bool hasError: !root.isPreview && !!(mainObj && mainObj.errorText !== "")
    readonly property bool hideIdle: !!(mainObj && mainObj.hideWhenIdle)

    readonly property bool shouldHide: !root.isPreview && hideIdle && !downloading && !hasLink && !justDone && !hasError
    visible: !shouldHide
    property bool isFaceVisible: !shouldHide
    padding: shouldHide ? 0 : root.s(10)

    tooltip: {
        if (!plugin) return "";
        if (root.isPreview) return plugin.t("tooltip.idle", "Media downloader — click to open");
        if (downloading) {
            var title = mainObj.activeTitle || plugin.t("status.downloading", "Downloading");
            if (postProc) {
                return title + "\n" + plugin.t("status.converting", "Converting / merging...");
            }
            var parts = [Math.round(pct) + "%"];
            if (mainObj.speed) parts.push(mainObj.speed);
            if (mainObj.eta) parts.push("ETA " + mainObj.eta);
            return title + "\n" + parts.join(" · ");
        }
        if (hasError) {
            return mainObj.errorText;
        }
        if (hasLink) {
            return plugin.t("tooltip.linkReady", "Link in clipboard") + " (" + mainObj.detectedSiteLabel + ")\n" + mainObj.detectedUrl;
        }
        if (justDone && mainObj.lastCompletedTitle) {
            return plugin.t("notify.doneTitle", "Download complete") + "\n" + mainObj.lastCompletedTitle;
        }
        return plugin.t("tooltip.idle", "Media downloader — click to open, right-click for folder");
    }

    onClicked: root.togglePopup("downloader")
    onRightClicked: if (mainObj && !root.isPreview) mainObj.openDownloadDir()

    Grid {
        id: barGrid
        columns: root.isVertical ? 1 : (downloading ? 3 : (hasLink ? 2 : 1))
        spacing: root.s(6)
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter

        PluginIcon {
            text: {
                if (downloading) return "󰇚";
                if (hasError) return "󰀦";
                if (justDone) return "󰄬";
                if (hasLink && mainObj) return mainObj.detectedIcon || "󰇚";
                return "󰇚";
            }
            font.pixelSize: root.s(14)
            color: {
                if (!plugin || !plugin.theme) return "#cdd6f4";
                if (hasError) return plugin.theme.red;
                if (justDone) return plugin.theme.green;
                if (downloading || hasLink) return plugin.theme.blue;
                return plugin.theme.text;
            }
        }

        // Compact progress bar while downloading
        Rectangle {
            visible: downloading
            width: root.isVertical ? root.s(16) : root.s(34)
            height: root.s(5)
            radius: root.s(3)
            color: plugin && plugin.theme ? plugin.theme.surface1 : "#45475a"
            clip: true

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: postProc
                    ? parent.width
                    : Math.max(root.s(3), Math.round(parent.width * Math.max(0, Math.min(100, pct)) / 100))
                radius: parent.radius
                color: plugin && plugin.theme
                    ? (postProc ? plugin.theme.mauve : plugin.theme.blue)
                    : "#89b4fa"

                Behavior on width {
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
            }
        }

        // Percentage while downloading
        PluginText {
            visible: downloading
            text: postProc ? "…" : (Math.round(pct) + "%")
            font.pixelSize: root.s(11)
            font.bold: true
            color: plugin && plugin.theme ? plugin.theme.text : "#cdd6f4"
        }

        // Compact ready dot/glyph when a clipboard link is ready and not downloading
        PluginIcon {
            visible: !downloading && hasLink
            text: "󰇚"
            font.pixelSize: root.s(12)
            color: plugin && plugin.theme ? plugin.theme.subtext0 : "#a6adc8"
        }
    }
}
