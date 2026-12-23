import os

# Workarround for nvidia propietary drivers

import ctypes
import ctypes.util

ctypes.CDLL(ctypes.util.find_library("GL"), mode=ctypes.RTLD_GLOBAL)

# end of Workarround

from PySide6.QtGui import QColor

from PySide6.QtCore import Property, Signal, Slot, QUrl, QTimer
from PySide6.QtWidgets import QWidget, QVBoxLayout
from PySide6.QtQuick import QQuickView

from qtpyvcp.actions.machine_actions import issue_mdi
from qtpyvcp.plugins import getPlugin
from qtpyvcp.utilities import logger

LOG = logger.getLogger(__name__)
STATUS = getPlugin('status')
TOOLTABLE = getPlugin('tooltable')
GCODE_PROPERTIES = getPlugin('gcode_properties')
IN_DESIGNER = os.getenv('DESIGNER', False)
WIDGET_PATH = os.path.dirname(os.path.abspath(__file__))

class RackATC(QWidget):
    atcInitSig = Signal(int, arguments=['pockets'])
    
    resizeSig = Signal(int, int, arguments=["width", "height"])
    
    showToolSig = Signal(float, float, arguments=['pocket', 'tool_num'])
    hideToolSig = Signal(float, arguments=['pocket'])
    highlightPocketSig = Signal(float, bool, arguments=['pocket', 'highlight'])

    bgColorSig = Signal(QColor, arguments=["color"])

    homeMsgSig = Signal(str, arguments=["message"])

    def __init__(self, parent=None):
        super(RackATC, self).__init__(parent)

        # properties
        self._background_color = QColor(0, 0, 0)
        
        self.atc_position = 0
        self.pocket = 1
        self.home = 0
        self.homing = 0
        self.pocket_slots = self._read_pocket_count()

        self._view = None
        self._container = None

        self.tool_table = None
        self.status_tool_table = None
        self.pockets = dict()
        self._rendered_tools = {}
        self.tools = None
        self.required_tools = set()

        self._rack_id_pending = False
        self._rack_id_timer = QTimer(self)
        self._rack_id_timer.setSingleShot(True)
        self._rack_id_timer.timeout.connect(self._write_rack_id)

        if not IN_DESIGNER:
            self._setup_view()
            self._connect_required_tool_signals()
            self._watch_parameters()
            self._connect_rack_id_retry_signals()

    def _setup_view(self):
        qml_path = os.path.join(WIDGET_PATH, "rack_atc.qml")
        LOG.info("[RackATC] loading QML via QQuickView: %s", qml_path)

        self._view = QQuickView()
        self._view.engine().rootContext().setContextProperty("rack_atc", self)
        self._view.setResizeMode(QQuickView.SizeRootObjectToView)
        self._view.setSource(QUrl.fromLocalFile(qml_path))

        self._container = QWidget.createWindowContainer(self._view, self)
        self._container.setFocusPolicy(self.focusPolicy())

        layout = QVBoxLayout(self)
        layout.setContentsMargins(0, 0, 0, 0)
        layout.setSpacing(0)
        layout.addWidget(self._container)

        QTimer.singleShot(0, self._init_qml_state)

    def _init_qml_state(self):
        self.atcInitSig.emit(self.pocket_slots)
        for pocket in range(1, self.pocket_slots + 1):
            self.hideToolSig.emit(pocket)
            self.highlightPocketSig.emit(pocket, False)

    # The rack's pocket count lives in LinuxCNC parameter #3973, which the
    # pocket count field on the ATC setup page reads and writes. Taking it
    # from the var file rather than the INI keeps the rack drawing, the
    # setup field and the tool change macros on one value.
    POCKET_COUNT_PARAM = 3973

    def _read_pocket_count(self):
        """Pocket count from #3973, or 0 when it has never been set.

        No count is assumed: a rack drawn with the wrong number of pockets
        looks right and sends tools to the wrong place, so an unset value
        draws nothing and says what to fix instead.
        """
        var_manager = getPlugin('var_file_manager')
        value = var_manager.get_parameter_value(self.POCKET_COUNT_PARAM) \
            if var_manager is not None else None

        if not value:
            LOG.error("RackATC: parameter #%s (rack pocket count) is not set. "
                      "Set the pocket count on the ATC setup page.",
                      self.POCKET_COUNT_PARAM)
            return 0

        return int(value)

    # The rack ID tells the tool change macros how the rack is laid out: which
    # way the pocket numbers run and which side the spindle approaches from.
    # It is worked out from the pocket 1, pocket 2 and clearance positions, so
    # it is recalculated whenever one of those changes and there is nothing to
    # press after editing the rack setup.
    RACK_ID_PARAM = 3979
    RACK_LAYOUT_PARAMS = (3983, 3984, 3985, 3986, 3987, 3988)
    RACK_ID_UPDATE_DELAY = 400

    def _watch_parameters(self):
        """Follow the var file: the pocket count and the rack positions."""
        var_manager = getPlugin('var_file_manager')
        if var_manager is None:
            LOG.warning("RackATC: var_file_manager plugin not available, the "
                        "rack will not follow pocket count changes and the "
                        "rack ID will not be recalculated")
            return

        var_manager.register_widget(self, self.POCKET_COUNT_PARAM)
        for param_number in self.RACK_LAYOUT_PARAMS:
            var_manager.register_widget(self, param_number)

    def _on_parameter_changed(self, param_number, new_value):
        """Called by var_file_manager when a registered parameter changes."""
        if param_number == self.POCKET_COUNT_PARAM:
            self._on_pocket_count_changed(new_value)
        elif param_number in self.RACK_LAYOUT_PARAMS:
            self._schedule_rack_id_update()

    def _on_pocket_count_changed(self, new_value):
        count = int(new_value or 0)
        if count == self.pocket_slots:
            return

        LOG.debug("RackATC: pocket count changed to %s, rebuilding the rack",
                  count)
        self.pocket_slots = count
        self.pockets.clear()
        self._rendered_tools.clear()
        self._init_qml_state()
        self.load_tools()

    def _connect_rack_id_retry_signals(self):
        """Retry a held back rack ID write when the machine state changes.

        A position can change while the machine is off, not homed or running,
        and a parameter can only be written by MDI when it is on, homed and
        idle. The write waits for that rather than being dropped.
        """
        if STATUS is None:
            return

        for channel in ('task_state', 'interp_state', 'all_axes_homed'):
            data_channel = getattr(STATUS, channel, None)
            if data_channel is None:
                LOG.warning("RackATC: status has no %s channel, a rack ID "
                            "write may wait until the next position edit",
                            channel)
                continue
            data_channel.signal.connect(self._on_machine_state_changed)

    @Slot(object)
    def _on_machine_state_changed(self, *_):
        if self._rack_id_pending:
            self._rack_id_timer.start(self.RACK_ID_UPDATE_DELAY)

    def _schedule_rack_id_update(self):
        """Recalculate the rack ID once the positions stop changing.

        Each field writes its own parameter as it is left, so editing several
        of them arrives here as several notifications. Waiting for them to
        stop gives one recalculation for a set of edits instead of one per
        field.
        """
        self._rack_id_pending = True
        self._rack_id_timer.start(self.RACK_ID_UPDATE_DELAY)

    def _write_rack_id(self):
        """Work out the rack ID and store it, if it is not already stored."""
        if not self._rack_id_pending:
            return

        var_manager = getPlugin('var_file_manager')
        if var_manager is None:
            self._rack_id_pending = False
            return

        positions = [var_manager.get_parameter_value(param_number)
                     for param_number in self.RACK_LAYOUT_PARAMS]
        if any(position is None for position in positions):
            LOG.error("RackATC: the rack positions #%s to #%s are not all in "
                      "the var file, the rack ID cannot be calculated",
                      self.RACK_LAYOUT_PARAMS[0], self.RACK_LAYOUT_PARAMS[-1])
            self._rack_id_pending = False
            return

        rack_id = self._calculate_rack_id(*positions)

        stored = var_manager.get_parameter_value(self.RACK_ID_PARAM)
        if stored is not None and int(stored) == rack_id:
            self._rack_id_pending = False
            return

        if not issue_mdi.ok():
            LOG.debug("RackATC: holding the rack ID write until the machine "
                      "is on, homed and idle")
            return

        LOG.info("RackATC: rack ID recalculated as %s, storing it in #%s",
                 rack_id, self.RACK_ID_PARAM)
        issue_mdi("#{} = {:.6f}".format(self.RACK_ID_PARAM, float(rack_id)))
        self._rack_id_pending = False

    @staticmethod
    def _calculate_rack_id(pocket_1_x, pocket_1_y, pocket_2_x, pocket_2_y,
                           clearance_x, clearance_y):
        """Rack ID 1 to 8 from the rack positions, or 0 if there is no answer.

        These are the rules the rack macros are written to, kept here so the
        ID shown on the setup page is the one they will act on: the pockets
        must sit in a row parallel to the X or the Y axis, and the clearance
        position must sit square to that row. Pocket order and clearance side
        together give the ID.
        """
        if pocket_1_x == pocket_2_x and pocket_1_y == pocket_2_y:
            LOG.error("RackATC: pocket 1 and pocket 2 are at the same "
                      "position, the rack ID cannot be calculated")
            return 0

        if pocket_1_x == pocket_2_x:
            # Row parallel to Y, so the clearance move has to be in X.
            pocket_order = 1 if pocket_2_y > pocket_1_y else 2

            if clearance_x > pocket_1_x:
                clearance_direction = 1
            elif clearance_x < pocket_1_x:
                clearance_direction = 2
            else:
                LOG.error("RackATC: the clearance position must be square to "
                          "the pocket row, the rack ID cannot be calculated")
                return 0

            return (pocket_order - 1) * 2 + clearance_direction

        if pocket_1_y == pocket_2_y:
            # Row parallel to X, so the clearance move has to be in Y.
            pocket_order = 1 if pocket_2_x > pocket_1_x else 2

            if clearance_y > pocket_1_y:
                clearance_direction = 1
            elif clearance_y < pocket_1_y:
                clearance_direction = 2
            else:
                LOG.error("RackATC: the clearance position must be square to "
                          "the pocket row, the rack ID cannot be calculated")
                return 0

            return (pocket_order - 1) * 2 + clearance_direction + 4

        LOG.error("RackATC: the pocket row must be parallel to the X or the Y "
                  "axis, the rack ID cannot be calculated")
        return 0

    def _connect_required_tool_signals(self):
        """Wire program tool updates to pocket highlight updates."""
        try:
            if GCODE_PROPERTIES is not None and hasattr(GCODE_PROPERTIES, 'tools'):
                GCODE_PROPERTIES.tools.signal.connect(self._on_required_tools_changed)
        except Exception:
            LOG.exception("Failed to connect gcode_properties.tools signal")

        try:
            if STATUS is not None and hasattr(STATUS, 'tool_table'):
                STATUS.tool_table.signal.connect(self._on_required_tools_changed)
        except Exception:
            LOG.exception("Failed to connect status.tool_table signal")

        self._update_required_pocket_highlights()

    def _resolve_required_tool_numbers(self):
        required_tools = set()

        if GCODE_PROPERTIES is None or not hasattr(GCODE_PROPERTIES, 'tools'):
            return required_tools

        try:
            required_indices = GCODE_PROPERTIES.tools.getValue() or []
        except Exception:
            return required_tools

        try:
            tool_table = STATUS.tool_table.getValue() if STATUS is not None else []
        except Exception:
            tool_table = []

        for idx in required_indices:
            try:
                tool_num = int(tool_table[int(idx)][0])
            except Exception:
                continue

            if tool_num > 0:
                required_tools.add(tool_num)

        return required_tools

    @Slot(object)
    def _on_required_tools_changed(self, *_):
        self._update_required_pocket_highlights()

    def _update_required_pocket_highlights(self):
        self.required_tools = self._resolve_required_tool_numbers()

        for pocket in range(1, self.pocket_slots + 1):
            tool_num = int(self.pockets.get(pocket, 0) or 0)
            highlight = tool_num > 0 and tool_num in self.required_tools
            self.highlightPocketSig.emit(pocket, highlight)
     
    def resizeEvent(self, event):
        size = event.size()
        self.resizeSig.emit(size.width(), size.height())
        super().resizeEvent(event)

    @Property(QColor)
    def backgroundColor(self):
        return self._background_color

    @backgroundColor.setter
    def backgroundColor(self, color):
        self.bgColorSig.emit(color)
        self._background_color = color

    def load_tools(self):
        for pocket in range(1, self.pocket_slots + 1):
            tool_num = int(self.pockets.get(pocket, 0) or 0)
            self._apply_tool_render_state(pocket, tool_num)
        self._update_required_pocket_highlights()

    def store_tool(self, pocket, tool_num):
        tool_num = int(tool_num or 0)
        self.pockets[pocket] = tool_num
        self._apply_tool_render_state(pocket, tool_num)
        self._update_required_pocket_highlights()

    def _apply_tool_render_state(self, pocket, tool_num):
        prev_tool_num = self._rendered_tools.get(pocket)
        if prev_tool_num == tool_num:
            return

        self._rendered_tools[pocket] = tool_num
        if tool_num > 0:
            self.showToolSig.emit(pocket, tool_num)
        else:
            self.hideToolSig.emit(pocket)

