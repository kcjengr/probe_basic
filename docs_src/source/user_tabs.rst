=========
User Tabs
=========

A user tab is your own screen inside Probe Basic. It can be a full tab next to MAIN, FILE, TOOL and the rest, or a small page in the sidebar, and it lives in your machine config folder, not in the Probe Basic package. That last part is the whole point: when you update Probe Basic with ``apt`` or ``git pull``, your tab is still there, untouched.

You can build one in Qt Designer with QtPyVCP widgets and nothing else, or add some Python behind it to do whatever you need: macros, helpers for your machine, conversational screens, a page of extra DROs...


Turning it on
-------------

Add this line to the ``[DISPLAY]`` section of your machine ``.ini``:

.. code-block:: ini

   [DISPLAY]
   USER_TABS_PATH = user_tabs/

The path is relative to your config folder (``~`` works too), so the line above means ``~/linuxcnc/configs/my_machine/user_tabs/``. You can have more than one ``USER_TABS_PATH`` line if you want to keep tabs in different folders.

Two details on that line caught me when I wrote my first tab, so check them before anything else:

1. **Keep the trailing slash.** Write ``user_tabs/``, not ``user_tabs``. This one is easy to miss because Probe Basic does find your folders without it, and then fails anyway. It lists the folders with ``os.listdir(USER_TABS_PATH)``, which works either way, but it builds the path of each ``.py`` with ``os.path.dirname(USER_TABS_PATH)``. ``os.path.dirname("user_tabs/")`` is ``user_tabs``, while ``os.path.dirname("user_tabs")`` is an empty string, so without the slash it looks for ``my_tab/my_tab.py`` in the config root instead of ``user_tabs/my_tab/my_tab.py``. What you see is Probe Basic not starting, with a ``FileNotFoundError`` for a path that is missing the ``user_tabs`` part. If you get that error, look at the slash first.
2. **No comment at the end of the line.** The sim configs ship with ``#USER_TABS_PATH = user_tabs/`` commented out, and it's easy to remove the first ``#`` and leave a note behind it. The LinuxCNC INI reader doesn't strip comments at the end of a line, so the note becomes part of the path. Put your comments on their own line:

   .. code-block:: ini

      # my own tabs, they survive Probe Basic updates
      USER_TABS_PATH = user_tabs/


Folder layout
-------------

Every subfolder inside ``user_tabs/`` is one tab, and the Python file inside it must have **the same name as the folder**:

.. code-block:: text

   my_machine/
   ├── my_machine.ini
   └── user_tabs/
       └── my_tab/
           ├── my_tab.py      <- Probe Basic imports this one
           └── my_tab.ui      <- optional, loaded by my_tab.py

When Probe Basic starts it goes through the folders in ``user_tabs/``, imports ``<folder>/<folder>.py`` and creates an instance of the ``UserTab`` class it finds there. Loose files in ``user_tabs/`` are ignored, only folders count.


The ``UserTab`` class
---------------------

This is all a tab needs. It's the same code the templates use:

.. code-block:: python

   import os

   from qtpy import uic
   from qtpy.QtWidgets import QWidget


   class UserTab(QWidget):
       def __init__(self, parent=None):
           super(UserTab, self).__init__(parent)
           ui_file = os.path.splitext(os.path.basename(__file__))[0] + ".ui"
           uic.loadUi(os.path.join(os.path.dirname(__file__), ui_file), self)

A few things Probe Basic reads from that widget:

- **The tab title is the** ``objectName`` **of the widget**, with underscores turned into spaces. A top level widget called ``MY_TAB`` in Qt Designer shows up as **MY TAB**.
- **Main tab or sidebar** depends on a dynamic property called ``sidebar``. If it's ``true`` the widget goes into the sidebar, otherwise it is added as a new main tab. In Designer it's already set in both templates; from Python you can do ``self.setProperty("sidebar", True)``.
- **Only one sidebar tab is loaded.** If more than one folder asks for the sidebar, the first one wins and the rest are skipped. Main tabs have no limit.
- **The order of the main tabs is not guaranteed.** The folders are read with ``os.listdir()``, which doesn't sort them. If you have several tabs, don't count on them appearing in alphabetical order.

Import Qt through ``qtpy`` like the example does, not ``PyQt5`` directly. Probe Basic on Debian 12 runs on PyQt5 and on Debian 13 it runs on PySide6, and with ``qtpy`` the same tab works on both.

From inside the tab you have the same QtPyVCP plugins as the rest of the interface:

.. code-block:: python

   import os
   import linuxcnc
   from qtpyvcp.plugins import getPlugin

   STATUS = getPlugin('status')
   TOOL_TABLE = getPlugin('tooltable')
   INI_FILE = linuxcnc.ini(os.getenv('INI_FILE_NAME'))


Starting from the templates
---------------------------

The sim configs come with two ready-made tabs in ``configs/probe_basic/user_tabs/``:

- ``template_main``: an empty main tab, ``sidebar`` set to ``false``.
- ``template_sidebar``: an empty sidebar page, ``sidebar`` set to ``true``.

The quickest way to start:

1. Copy ``template_main`` (or ``template_sidebar``) into the ``user_tabs/`` folder of your machine config.
2. Rename the folder and both files to your tab name, for example ``my_tab/my_tab.py`` and ``my_tab/my_tab.ui``. The folder and the ``.py`` must match.
3. Open the ``.ui`` with ``editvcp`` (or Qt Designer), change the ``objectName`` of the top widget to the title you want and add your widgets.
4. Restart Probe Basic.

If you copy the whole ``user_tabs/`` folder from the sims, remember that the templates are tabs too: any template folder you leave there shows up as an empty tab. Delete or move the ones you don't use.


Tips from real use
------------------

**Your tab is not a package.** Probe Basic imports ``my_tab.py`` straight from its file path, so if you split your code into several files, ``import my_helpers`` won't find the file sitting next to it. Add the tab folder to the path at the top of ``my_tab.py``:

.. code-block:: python

   import os
   import sys

   sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

   from my_helpers import something  # noqa: E402

**An error in your tab stops Probe Basic from starting.** The tabs are loaded while the main window is being built, so an exception in your code takes the whole interface down with it. Start LinuxCNC from a terminal (``linuxcnc ~/linuxcnc/configs/my_machine/my_machine.ini``) and you'll see the traceback there.

**Keep your settings next to your tab.** If your screen needs to remember values between sessions, a small file inside the tab folder works fine and travels with the config when you copy it to another machine.

**Test without the machine.** A tab works the same in any sim config, so you can try it on a desktop PC first. Just make sure your code copes with plugins that have nothing to report, for example an empty tool table.


Example: PB_Conversational
--------------------------

`PB_Conversational <https://github.com/DominicZe-DZ/PB_Conversational>`_ is a user tab I wrote for my own mills. It adds thread milling (internal and external), rectangular and circular pockets, contours around a rectangular or circular island, and a backlash compensation page in SETTINGS.

It's a good example of how far a user tab can go without touching a single Probe Basic file: on startup it places each screen in the empty slots that already exist in the stock interface (the THREAD MILL tab in HOLE OPS, the blank tabs in POCKETS and PERIMETER, the free frame in SETTINGS). If a layout doesn't have one of those slots, the screen simply stays inside its own user tab. The repository includes an installer that sets up ``USER_TABS_PATH`` and takes care of the two ``.ini`` details explained above.
