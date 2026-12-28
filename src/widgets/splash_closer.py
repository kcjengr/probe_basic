"""Closes LinuxCNC's splash screen as soon as the VCP can be seen."""
import os

from PySide6.QtCore import QEvent, QObject, QProcess, QTimer

from qtpyvcp.utilities import logger

LOG = logger.getLogger(__name__)

CLOSE_SPLASH = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'close_splash.tcl')


class SplashCloser(QObject):
    """Waits until a window is drawn for the first time, then closes the splash.

    LinuxCNC shows [DISPLAY]INTRO_GRAPHIC for INTRO_TIME seconds, however long
    the VCP takes to start. With this, INTRO_TIME is the longest it is shown.
    """

    def __init__(self, window):
        super().__init__(window)
        self._handle = None
        window.installEventFilter(self)

    def eventFilter(self, obj, event):
        if obj is self.parent() and event.type() == QEvent.Type.Show:
            obj.removeEventFilter(self)
            self._handle = obj.windowHandle()
            self._handle.installEventFilter(self)
        elif (obj is self._handle and event.type() == QEvent.Type.Expose
                and self._handle.isExposed()):
            obj.removeEventFilter(self)
            # The window is drawn while this event is handled.
            QTimer.singleShot(0, self._close)
        return False

    def _close(self):
        wish = os.getenv('LINUXCNC_EMCSH')
        if not wish:
            LOG.debug("Splash screen not closed: not started by LinuxCNC")
            return
        # A process of its own, so the screen doesn't wait for it.
        if not QProcess.startDetached(wish, [CLOSE_SPLASH])[0]:
            LOG.debug("Splash screen not closed: could not start %s", wish)
