import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property alias cfg_visualStyle: styleCombo.currentIndex
    property alias cfg_colorMode: colorCombo.currentIndex
    property alias cfg_primaryColor: primaryField.text
    property alias cfg_secondaryColor: secondaryField.text
    property alias cfg_barCount: barsSpin.value
    property alias cfg_fpsLimit: fpsSpin.value
    property alias cfg_sensitivity: sensSpin.value
    property alias cfg_barSpacing: spacingSpin.value
    property alias cfg_panelWidth: panelWidthSpin.value
    property alias cfg_monstercat: monstercatCheck.checked
    property alias cfg_showPeaks: peaksCheck.checked
    property alias cfg_mirrorHorizontal: mirrorCheck.checked
    property alias cfg_transparentBg: transparentCheck.checked
    property alias cfg_clickToCycle: clickCycleCheck.checked

    QQC2.ComboBox {
        id: styleCombo
        Kirigami.FormData.label: i18n("Visual Style:")
        model: [
            i18n("GLava Bars (with Peak Caps)"),
            i18n("Mirrored Bars (Centered)"),
            i18n("Kurve Wave (Smooth Spline)"),
            i18n("GLava Radial (Circular Ring)"),
            i18n("GLava Graph (Polygonal Spectrum)")
        ]
    }

    QQC2.ComboBox {
        id: colorCombo
        Kirigami.FormData.label: i18n("Color Theme:")
        model: [
            i18n("Monochrome (Clean Silver/White)"),
            i18n("Plasma System Accent"),
            i18n("GLava Neon (Cyan to Violet)"),
            i18n("Custom Gradient")
        ]
    }

    QQC2.TextField {
        id: primaryField
        Kirigami.FormData.label: i18n("Custom Base Color:")
        enabled: colorCombo.currentIndex === 3
        placeholderText: "#00e5ff"
    }

    QQC2.TextField {
        id: secondaryField
        Kirigami.FormData.label: i18n("Custom Peak Color:")
        enabled: colorCombo.currentIndex === 3
        placeholderText: "#b388ff"
    }

    QQC2.SpinBox {
        id: barsSpin
        Kirigami.FormData.label: i18n("Frequency Bars:")
        from: 12
        to: 96
        stepSize: 4
    }

    QQC2.SpinBox {
        id: fpsSpin
        Kirigami.FormData.label: i18n("Framerate Cap (FPS):")
        from: 20
        to: 60
        stepSize: 5
    }

    QQC2.SpinBox {
        id: sensSpin
        Kirigami.FormData.label: i18n("Sensitivity (%):")
        from: 25
        to: 300
        stepSize: 10
    }

    QQC2.SpinBox {
        id: spacingSpin
        Kirigami.FormData.label: i18n("Bar Spacing (px):")
        from: 0
        to: 12
    }

    QQC2.SpinBox {
        id: panelWidthSpin
        Kirigami.FormData.label: i18n("Panel Width (px):")
        from: 100
        to: 600
        stepSize: 20
    }

    QQC2.CheckBox {
        id: monstercatCheck
        Kirigami.FormData.label: i18n("Audio Smoothing:")
        text: i18n("Enable Monstercat filter (smoother wave)")
    }

    QQC2.CheckBox {
        id: peaksCheck
        text: i18n("Show falling peak caps (Bars mode)")
    }

    QQC2.CheckBox {
        id: mirrorCheck
        text: i18n("Mirror spectrum horizontally (bass in center)")
    }

    QQC2.CheckBox {
        id: transparentCheck
        Kirigami.FormData.label: i18n("Desktop Appearance:")
        text: i18n("Transparent floating background")
    }

    QQC2.CheckBox {
        id: clickCycleCheck
        text: i18n("Left-click widget to cycle visual styles")
    }
}
