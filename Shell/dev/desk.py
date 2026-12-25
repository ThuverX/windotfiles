"""Runs the shell on a pretend desktop, without waku and on any system.

    pip install pyside6
    python dev/desk.py            the look you get on a first start
    python dev/desk.py deck       another one

Everything waku and Windows would do comes from dev/stand-ins, so nothing on your PC changes. Good for
trying a design; check.py is for finding out whether something broke.
"""
import os
import sys
from pathlib import Path

# Qt for Python can lock up when Qt draws on a thread of its own. This has to be set before Qt starts.
os.environ.setdefault("QSG_RENDER_LOOP", "basic")

from PySide6.QtCore import QUrl  # noqa: E402
from PySide6.QtGui import QGuiApplication  # noqa: E402
from PySide6.QtQuick import QQuickView  # noqa: E402

import engine  # noqa: E402

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent


def open_desk() -> QQuickView:
    """The desk in a view of 1920 by 1080, with the shell loaded. Raises when the shell cannot load."""
    view = QQuickView()
    view.engine().setNetworkAccessManagerFactory(engine.factory)
    view.engine().addImportPath(str(HERE / "stand-ins"))
    view.engine().addImportPath(str(PROJECT / "modules"))
    view.setSource(QUrl.fromLocalFile(str(HERE / "Desktop.qml")))
    if view.rootObject() is None:
        raise RuntimeError("\n".join(error.toString() for error in view.errors()))
    view.rootObject().setProperty("shell", QUrl.fromLocalFile(str(PROJECT / "shell.qml")).toString())
    return view


def main() -> int:
    app = QGuiApplication(sys.argv)
    view = open_desk()
    problem = view.rootObject().load()
    if problem:
        print(problem)
        return 1
    if len(sys.argv) > 1:
        view.rootObject().setLook(sys.argv[1])
    view.setTitle("win11 on the desk")
    view.setResizeMode(QQuickView.ResizeMode.SizeViewToRootObject)
    view.show()
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
