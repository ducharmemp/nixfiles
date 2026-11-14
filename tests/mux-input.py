import argparse
import os
from pathlib import Path
import shutil
import tempfile

os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")
os.environ.setdefault("QT_QUICK_BACKEND", "software")

from PySide6.QtCore import QEvent, QPoint, QUrl, Qt
from PySide6.QtGui import QGuiApplication, QKeyEvent
from PySide6.QtQml import QQmlEngine
from PySide6.QtQuick import QQuickView
from PySide6.QtTest import QTest


MODAL_HOST = """
import QtQuick
Item {
    id: root
    property string layerNamespace
    property bool keepPopoutsOpen
    property bool shouldBeVisible
    property bool allowStacking
    property real modalWidth
    property real modalHeight
    property bool enableShadow
    property bool shouldHaveFocus
    property real screenWidth: 800
    property real screenHeight: 600
    property Component content
    property alias contentLoader: loader
    signal backgroundClicked
    signal opened
    width: modalWidth
    height: modalHeight
    function open() { shouldBeVisible = true; opened(); }
    function close() { shouldBeVisible = false; }
    Loader { id: loader; anchors.fill: parent; sourceComponent: root.content }
}
"""

WRAPPER = """
import QtQuick
import qs.Modals.Common
Item {
    width: 800
    height: 600
    property int confirmations: 0
    property int cancellations: 0
    property string received: ""
    property Item modalRef: modal
    function reopen() {
        modal.showWithOptions({title: "Mux", initialText: "session-one",
            onConfirm: text => { confirmations++; received = text; },
            onCancel: () => { cancellations++; }});
    }
    InputModal { id: modal }
    Component.onCompleted: reopen()
}
"""


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)


def fixture(root, target):
    qs = target / "qs"
    shutil.copytree(root / "DCommon", qs / "DCommon", copy_function=shutil.copyfile)
    for path in (qs / "DCommon").rglob("*"):
        path.chmod(0o700 if path.is_dir() else 0o600)
    write(qs / "Modals/Common/InputModal.qml", (root / "Modals/Common/InputModal.qml").read_text())
    write(qs / "Modals/Common/DModal.qml", MODAL_HOST)
    write(target / "Quickshell/Singleton.qml", "import QtQuick\nItem {}\n")
    write(target / "Quickshell/qmldir", "module Quickshell\nSingleton 1.0 Singleton.qml\n")
    common = qs / "DCommon/Common"
    write(common / "I18n.qml", 'pragma Singleton\nimport QtQuick\nQtObject { property bool isRtl: false; function tr(text) { return text; } }\n')
    write(common / "Fonts.qml", 'pragma Singleton\nimport QtQuick\nQtObject { property string sans: "Sans"; property string mono: "Monospace"; property string display: "Sans" }\n')
    write(common / "Appearance.qml", 'pragma Singleton\nimport QtQuick\nQtObject { property var fontSize: ({normal: 14}); property var anim: ({durations: {normal: 0}, curves: {standard: [0, 0, 1, 1, 1, 1]}}) }\n')
    write(qs / "Common/Theme.qml", 'pragma Singleton\nimport QtQuick\nQtObject { property int dialogMaxWidth: 560; property int spacingXL: 24; property int fieldHeightLarge: 56 }\n')
    write(qs / "Common/I18n.qml", (common / "I18n.qml").read_text())
    for directory in qs.rglob("*"):
        if directory.is_dir() and any(directory.glob("*.qml")):
            lines = ["module " + ".".join(directory.relative_to(target).parts)]
            for qml in sorted(directory.glob("*.qml")):
                if directory == common and qml.stem not in {"Style", "I18n", "Fonts", "Appearance", "DAnim", "DColorAnim", "ElevationShadow", "SpringMotion"}:
                    continue
                prefix = "singleton " if "pragma Singleton" in qml.read_text() else ""
                lines.append(f"{prefix}{qml.stem} 1.0 {qml.name}")
            write(directory / "qmldir", "\n".join(lines) + "\n")
    write(target / "main.qml", WRAPPER)


def run(root):
    print("LIMITATION: DModal host/focus infrastructure and theme/font/translation services are replaced; live compositor verification is required.", flush=True)
    app = QGuiApplication.instance() or QGuiApplication([])
    with tempfile.TemporaryDirectory(prefix="mux-input-") as temporary:
        target = Path(temporary)
        fixture(root, target)
        engine = QQmlEngine()
        engine.addImportPath(str(target))
        view = QQuickView(engine, None)
        view.setSource(QUrl.fromLocalFile(str(target / "main.qml")))
        assert view.status() == QQuickView.Ready, "\n".join(error.toString() for error in view.errors())
        view.show()
        view.requestActivate()
        QTest.qWait(100)
        wrapper = view.rootObject()
        modal = wrapper.property("modalRef")

        def reopen():
            wrapper.reopen()
            QTest.qWait(50)
            focus = view.activeFocusItem()
            assert focus is not None and "TextField" in focus.metaObject().className(), "DTextField did not receive focus"

        def check(label, action, confirmations, cancellations, text="session-one"):
            before = wrapper.property("confirmations")
            cancelled = wrapper.property("cancellations")
            reopen()
            action()
            QTest.qWait(50)
            count = wrapper.property("confirmations") - before
            cancel_count = wrapper.property("cancellations") - cancelled
            assert count == confirmations, f"{label}: expected {confirmations} confirmation callback(s), got {count}"
            assert cancel_count == cancellations, f"{label}: expected {cancellations} cancellation callback(s), got {cancel_count}"
            if confirmations:
                assert wrapper.property("received") == text, f"{label}: callback text differs"
            assert not modal.property("shouldBeVisible"), f"{label}: modal did not close"
            print(f"PASS {label}")

        def click(text):
            def descendants(item):
                for child in item.childItems():
                    yield child
                    yield from descendants(child)

            buttons = [item for item in descendants(wrapper) if "DButton" in item.metaObject().className() and item.property("text") == text]
            assert len(buttons) == 1, f"Expected one {text} button, found {len(buttons)}"
            button = buttons[0]
            point = button.mapToScene(button.boundingRect().center())
            QTest.mouseClick(view, Qt.LeftButton, Qt.NoModifier, QPoint(round(point.x()), round(point.y())))

        check("Return", lambda: QTest.keyClick(view, Qt.Key_Return), 1, 0)
        check("keypad Enter", lambda: QTest.keyClick(view, Qt.Key_Enter, Qt.KeypadModifier), 1, 0)
        check("Confirm button", lambda: click("Confirm"), 1, 0)
        check("Cancel button", lambda: click("Cancel"), 0, 1)
        check("Escape", lambda: QTest.keyClick(view, Qt.Key_Escape), 0, 1)
        check("reopen Return", lambda: QTest.keyClick(view, Qt.Key_Return), 1, 0)

        def edit_and_confirm():
            QTest.keyClick(view, Qt.Key_A, Qt.ControlModifier)
            for character in "edited-session":
                for event_type in (QEvent.KeyPress, QEvent.KeyRelease):
                    QGuiApplication.sendEvent(view, QKeyEvent(event_type, ord(character.upper()), Qt.NoModifier, character))
            QTest.keyClick(view, Qt.Key_Return)

        check("edited text", edit_and_confirm, 1, 0, "edited-session")
        view.setSource(QUrl())
        view.close()
        del view
        del engine


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("dms_root", type=Path)
    arguments = parser.parse_args()
    run(arguments.dms_root.resolve())
