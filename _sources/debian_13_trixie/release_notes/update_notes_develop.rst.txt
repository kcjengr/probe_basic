=============================
Trixie Develop Release Notes
=============================

This section tracks Debian 13 Trixie develop release updates for Probe Basic and related packages.

December 2026 - Develop Update Release Notes
--------------------------------------------

The ATC is now set up on the screen instead of in the INI file. A tool that cannot be changed automatically is now changed by hand instead of stopping the program. Every metric sample configuration has a folder of its own.

Update QtPyVCP and Probe Basic together.

Required Changes
~~~~~~~~~~~~~~~~

Find your machine in the table and follow the steps it lists.

.. list-table::
   :header-rows: 1
   :widths: 60 40

   * - Your machine
     - What to do
   * - Mill without an ATC
     - Step 7
   * - Lathe
     - Step 8
   * - Carousel ATC, keeping your present macros
     - Steps 1, 2 and 7
   * - Carousel ATC, changing to the new macros
     - Steps 1, 2, 3, 4 and 7
   * - Rack ATC, keeping your present macros
     - Steps 1 and 7
   * - Rack ATC, changing to the new macros
     - Steps 1, 3, 4, 5 and 7
   * - One of the sample (sim) configurations
     - Step 6

The new macros are needed for manual tool changes at the ATC and for the manual tool change position. With your present macros, tool changes work as they did before.

Step 1: Add the ATC parameters to the var file
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

LinuxCNC only remembers a parameter through a restart if the var file lists it. Var files made before this update can be missing the ones below, and a value entered on the setup page would then be lost when LinuxCNC closes.

1. Close LinuxCNC. It rewrites the var file as it closes, so an edit made while it runs is lost.
2. Open the var file named by ``PARAMETER_FILE`` in your INI.
3. Add any of these lines that are missing. Keep the whole file in numeric order.

.. code-block:: text

   3971	0.000000
   3973	0.000000
   3974	0.000000
   3975	0.000000
   3976	0.000000
   3977	0.000000
   3978	0.000000

An ATC with more than 24 pockets needs further lines, see the :ref:`ATC section of the setup guide <atc-setup>`.

On a rack, start Probe Basic and check POCKET COUNT on the **RACK SETUP** tab. Enter it if it reads 0.

Step 2: Fill in the carousel setup page
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

Turn the machine on, home it, and open the **SETUP** tab of the **ATC** tab. Copy the values over from the ``[ATC]`` section of your INI.

.. image:: ../../images/release_notes/2026_12_atc_setup_carousel.png
   :align: center
   :alt: Carousel setup page with the four fields to fill in

|

.. list-table::
   :header-rows: 1
   :widths: 6 22 30 42

   * -
     - Field
     - Earlier INI setting
     - What to enter
   * - 1
     - POCKET COUNT
     - ``POCKETS``
     - Number of pockets in the carousel, 1 to 60
   * - 2
     - SAFE Z HEIGHT
     - ``Z_TOOL_CLEARANCE_HEIGHT``
     - Z machine position that clears the tools while the carousel turns
   * - 3
     - LOAD HEIGHT
     - ``Z_TOOL_CHANGE_HEIGHT``
     - Z machine position where the spindle clamps and unclamps a tool
   * - 4
     - STEP TIME
     - ``STEP_TIME``
     - Milliseconds the carousel takes to move one pocket. It only sets the speed of the picture

- The carousel picture stays blank until the pocket count is entered.
- If your INI has no ``Z_TOOL_CLEARANCE_HEIGHT``, the earlier macros used the Z axis ``MAX_LIMIT`` less 0.01. Enter that value.
- Keep the ``[ATC]`` section in the INI for as long as you use your present macros, because they still read it. The new macros read only this page.

.. image:: ../../images/release_notes/2026_12_carousel_count_missing.png
   :align: center
   :alt: Carousel page before and after the pocket count is entered

|

The names beside USER PARAM 1 to 4 stay gray until your ``custom_config.yml`` has them. To use them, copy the ``atc-setup.user-param`` entries from ``~/linuxcnc/configs/machine_setup_files/custom_config.yml`` into the ``settings:`` section of yours.

Step 3: Check the manual tool change position
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

.. image:: ../../images/release_notes/2026_12_man_tc_pos_switch.png
   :align: center
   :alt: MAN TC POS switched off and on

|

.. warning::

   Leave this switch off until X, Y and Z are all filled in. With it on, the new macros move the head to those machine positions before a tool is changed by hand. A 0 is a real machine position, not an empty field, so the head would travel to machine zero.

- A machine set up from the earlier ``atc_sim`` sample can show it switched on.
- The switch is MAN TC POS on a carousel and MANUAL TOOL CHANGE POSITION on a rack.

Step 4: Install the new macros
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

1. Make a copy of your whole configuration folder.
2. From ``~/linuxcnc/configs/machine_setup_files``, copy the contents of ``subroutines`` and ``python`` into the same folders of your configuration. This replaces your macros, so carry over any changes of your own.
3. Set ``num_dio=8`` on the motion line of your HAL file. The manual tool change uses digital output 5 and digital input 6, so nothing else may be connected to them.
4. In the same HAL file, look for the lines ``net tool-change-request`` and ``net tool-change-confirmed``, which Pncconf adds. Replace the two with the line below. Skip this if ``iocontrol.0.tool-change`` is already looped back this way.

   .. code-block:: text

      net tool-change-loop  iocontrol.0.tool-change  =>  iocontrol.0.tool-changed

5. In ``probe_basic_postgui.hal``, replace the three lines that name ``qtpyvcp_manualtoolchange`` with these:

   .. code-block:: text

      net mtc-request    motion.digital-out-05  =>  qtpyvcp_manualtoolchange.change
      net mtc-confirmed  qtpyvcp_manualtoolchange.changed  =>  motion.digital-in-06
      net tool-number    iocontrol.0.tool-prep-number  =>  qtpyvcp_manualtoolchange.number

   A HAL pin can belong to only one signal, and LinuxCNC does not start if it is given two. ``tool-number`` is the name Pncconf uses. If your HAL files connect ``iocontrol.0.tool-prep-number`` under another name, use that name in the third line.

6. If your INI has ``DRAWBAR_MONITOR_PIN``, move it from ``[ATC]`` to ``[DISPLAY]``.
7. Make the first tool changes with the rapid override turned down.

If you installed the new macros from an earlier December update, copy ``m11.ngc``, ``m12.ngc``, ``m13.ngc`` and ``on_abort.ngc`` again (on a rack only ``on_abort.ngc``):

- **M13 turns to the home sensor.** The earlier macro stopped at the next pocket and took it for pocket 1, wherever the carousel was. M13 needs the home sensor on digital input 3 and the pocket sensor on digital input 4. Check with M13 that pocket 1 is in front before the first tool change.
- **Abort stops the carousel.** With the earlier macros the motor kept turning after Abort. A turn that is stopped halfway is now followed by M13 at the next tool change.

Step 5: Rack macros
^^^^^^^^^^^^^^^^^^^

After step 4, copy ``toolchange.ngc``, ``m13.ngc``, ``m21.ngc``, ``m22.ngc``, ``m24.ngc`` and ``m25.ngc`` from ``~/linuxcnc/configs/rack_atc_sim/macros_sim`` into your ``subroutines`` folder. Use ``rack_atc_sim_mm`` for a metric machine. They replace the carousel versions from step 4.

Step 6: Sample configurations
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

Start the new name from now on. The earlier INI files stay in your folder after the update, but they are no longer maintained.

.. list-table::
   :header-rows: 1
   :widths: 50 50

   * - Earlier
     - Now
   * - ``atc_sim/vmc_index_inch.ini``
     - ``atc_sim/vmc_index.ini``
   * - ``atc_sim/vmc_index_metric.ini``
     - ``atc_sim_mm/vmc_index_mm.ini``
   * - ``atc_sim/vmc_graycode_inch.ini``
     - ``atc_sim/vmc_graycode.ini``
   * - ``atc_sim/vmc_graycode_metric.ini``
     - ``atc_sim_mm/vmc_graycode_mm.ini``
   * - ``rack_atc_sim/vmc_index_inch.ini``
     - ``rack_atc_sim/vmc_index.ini``
   * - ``rack_atc_sim/vmc_index_metric.ini``
     - ``rack_atc_sim_mm/vmc_index_mm.ini``

.. warning::

   Do not start ``vmc_index_metric.ini`` or ``vmc_graycode_metric.ini`` in ``atc_sim`` again. That folder now holds inch values only, and a metric INI reads them as millimeters: the load height of -3.9 in would become -3.9 mm.

An update overwrites the files in the sample folders. Keep the configuration of a real machine in a folder with a name of its own.

Step 7: Mill probing and tool touch off routines
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

The mill probing routines are version 0.7, dated 12/28/26. The number is at the top of each file, so a routine with a lower number is an earlier one. ``probe_x_plus.ngc``, ``probe_x_minus.ngc``, ``probe_y_plus.ngc``, ``probe_y_minus.ngc``, ``probe_z_minus_sub.ngc`` and ``probe_cal_reset.ngc`` have not changed.

What the earlier routines do:

- With G20 active on a metric machine, for example after an inch program, they read the probe settings as inches. The probe then moves at the full speed of the machine and does not stop in time.
- With a WCO rotation active, they set the zero in the wrong place, by more the further the part is from the earlier zero. Now a corner, boss or pocket can be probed after an edge angle has set the rotation.
- The left, right, front and back edge angle routines leave out the work offset already set along the edge, so the zero of that axis is wrong by that amount.
- The valley and pocket routines that start above the wall leave the machine in G91.
- The ridge routines leave out the XY clearance on the way to the second side, so the probe can come down on the part.
- The edge angle routines clear the WCO rotation even with PROBE POSITION ONLY on, and when they do not finish.
- The calibration routines do not read the CAL ON AVG XY ERROR, CAL ON X ERROR and CAL ON Y ERROR buttons, so the offset they save can be the wrong one of the three.
- SET TOOL TOUCH OFF POS saves the position but shows three error messages.
- The tool touch off routine goes to a wrong position, or refuses to move, when the active units (G20, G21) are not the units of the machine.
- Pocket and valley routines copied before July 9, 2026 move between the touches at 3017 per minute instead of the traverse feed.

.. warning::

   The probe and tool setter settings are read in the units of the machine (``LINEAR_UNITS`` in the INI), whether G20 or G21 is active. If you have entered them in the other units, enter them again before you probe or touch off a tool. Millimeter values on an inch machine would be read as inches: 10 mm becomes 10 inches.

1. Copy these files from ``~/linuxcnc/configs/machine_setup_files/subroutines`` into your ``subroutines`` folder. They are already there if you did step 4.

   - all files whose names start with ``probe_``. They work together, so copy all of them. ``probe_start.ngc``, ``probe_restore.ngc`` and ``probe_set_zero.ngc`` are new.
   - ``on_abort.ngc``. It puts back the units and the WCO rotation when a probing routine stops early.
   - ``tool_touch_off.ngc``, version 0.3. If you have added your own tool diameter code to it, carry that over.
   - ``set_g30_position.ngc``

2. Close LinuxCNC and add any of these lines that are missing from the var file, in numeric order. One of the three has to be 1.

   .. code-block:: text

      3048	1.000000
      3049	0.000000
      3050	0.000000

3. Choose one of the three CAL ON buttons and calibrate the probe again.

Step 8: Lathe tool call and probing routines
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

.. warning::

   Leave USE TOOL CHANGE POSITION FOR M6 off until the new files are in place. With it on, the earlier routines do not change the tool. They also move X to half the stored position in diameter mode (G7), and to a wrong position in X and Z when the program units (G20, G21) are not the units of the machine.

1. Copy these files from ``~/linuxcnc/configs/probe_basic_lathe/subroutines`` into your ``subroutines`` folder.

   - ``m6_tool_call_main_panel.ngc``
   - ``m6_tool_call_touch_panel.ngc``
   - ``reset_all_data.ngc``
   - ``x_data_reset.ngc``
   - ``z_data_reset.ngc``

2. Close LinuxCNC and add any of these lines that are missing from the var file, in numeric order. Without them, the PROBE POSITION ONLY and USE TOOL CHANGE POSITION FOR M6 buttons are off again after every restart.

   .. code-block:: text

      3030	0.000000
      3972	0.000000

3. Make the first tool change with USE TOOL CHANGE POSITION FOR M6 on with the rapid override turned down. The machine moves Z to the stored position first, then X.

What Is New
~~~~~~~~~~~

LinuxCNC 2.9 and 2.10
^^^^^^^^^^^^^^^^^^^^^

The same Probe Basic package runs on LinuxCNC 2.9 and on the 2.10 pre-release, so LinuxCNC can be changed in either direction without changing Probe Basic. Your own configuration can need these changes before it starts on 2.10:

- Delete the line ``REMAP=M26 modalgroup=6 ngc=m26`` from the INI if it is there. LinuxCNC 2.10 builds newer than 2.10.0-pre2 have an M26 of their own and do not start when an INI remaps it. The ``m26.ngc`` that comes with Probe Basic is empty, so the line can be deleted on 2.9 too. If you have put code of your own in it, remap that code to a different M number.
- Carousel HAL files copied from an earlier ``atc_sim`` load number converters that 2.10 has renamed: ``conv_float_s32`` is now ``conv_real_sint``, ``conv_float_u32`` is ``conv_real_uint`` and ``conv_s32_float`` is ``conv_sint_real``. The present ``atc_sim`` loads them through ``hal_converters.tcl``, which works on both versions.

New backplot
^^^^^^^^^^^^

The program on the main screen is drawn by a new backplot. It uses Qt Quick 3D in place of VTK.

.. image:: ../../images/release_notes/2026_12_backplot.png
   :align: center
   :alt: A lathe and a mill program part way through, with the tool on the path

|

- The tool is drawn on mills as well as on lathes.
- The path moves with a G92 offset.
- An edited program is drawn again when it is saved or reloaded. A program that cannot be read no longer leaves the previous one on the screen.
- The machine box shows machine positions and the program box shows its size.
- **Show Work Origins** in the VIEW menu marks each work offset the program uses with its name.
- **Show G53 Moves** in the VIEW menu, turned off, hides the rapids to and from machine positions (G53, G28, G30). **Show Rapids**, turned off, hides all rapids. Both are on again after a restart.
- **Antialiasing** in the VIEW menu sets how smooth the lines and edges are: Off, 2x, 4x or 8x. **Contact Shading** darkens the places where the tool, spindle and machine model parts meet. It is off at first, shows mostly on machines with a 3D model, and can double the time to draw a picture. Both settings are kept after a restart.
- The tracer, the line behind the tool, keeps to arcs and corners: the tool position is read for it 100 times a second, apart from the drawing. **Tracer Length** in the VIEW menu sets how much of it stays on the plot: 100k points, 1M points or NL for no limit. It is 100k at first. Arcs use most of the points and straight moves only a few. A longer tracer is more work for the PC. The setting is kept after a restart.
- A linear axis on the table does not move the drawn path or the machine model.

VTK is not needed any more. ``sudo apt autoremove`` removes it.

ATC setup on the screen
^^^^^^^^^^^^^^^^^^^^^^^

Each field on the carousel and rack setup pages is saved as soon as it is entered. The fields can be edited while the machine is on, homed and idle. On a rack, ATC RACK ID is worked out from the pocket positions, so the UPDATE button is gone.

.. image:: ../../images/release_notes/2026_12_atc_setup_rack.png
   :align: center
   :alt: Rack setup page

|

The carousel is drawn for the number of pockets entered, from 1 to 60.

.. image:: ../../images/release_notes/2026_12_carousel_pocket_counts.png
   :align: center
   :alt: Carousel drawn with 8, 12 and 20 pockets

|

Manual tool changes at the ATC
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

With the new macros, the ATC parks and a window asks for the tool when:

- the tool called for is not in the carousel or rack
- the tool in the spindle has no empty pocket to go to
- the tool's **ATC** column in the tool table is FALSE, for tools too large to fit between the pockets

.. image:: ../../images/release_notes/2026_12_manual_change_dialogs.png
   :align: center
   :alt: Window asking for a tool to be loaded, and red window asking for a tool to be removed

|

.. warning::

   Red text means a tool has to come out of the spindle. Take it out before pressing resume. The next tool can be fetched straight away, and a tool still in the spindle would be driven into it.

- **Drawbar interlock, optional.** Set ``[DISPLAY] DRAWBAR_MONITOR_PIN`` and resume does nothing until the drawbar has been pressed and released.
- **Manual tool change position, optional.** The head moves to a set X, Y and Z before the window appears, so the spindle comes to the operator.

Both are described in the :ref:`ATC section of the setup guide <atc-setup>`.

Stepper, servo and encoder carousels
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

A carousel no longer needs a Geneva mechanism and a sensor to count the pockets. Two more kinds are ready to use, each with a sim in inch and metric:

- **Stepper or servo motor**, for example through a toothed belt. The motor turns the carousel to the exact position, and one home sensor is enough. Try it with ``atc_sim/vmc_stepper.ini``.
- **Position encoder** with gray code, binary, BCD, or one sensor for every pocket. There is no home position to find. Try it with ``atc_sim/vmc_graycode.ini``.

How to set them up is in the :ref:`ATC section of the setup guide <atc-setup>`.

Tool changes stop until the heights are set
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

With the new macros, a tool change stops before anything moves if the load height is not below the safe Z height. Both read 0 until they are entered, and the spindle would otherwise release the tool at machine Z0, above the pocket.

.. image:: ../../images/release_notes/2026_12_atc_height_message.png
   :align: center
   :alt: Message shown when the ATC heights are not set

|

Number entry
^^^^^^^^^^^^

Number fields take a sum or a fraction, such as ``5+3/8`` or ``50/2``. A bar under the field is blue while the entry can be accepted and red when it cannot.

.. image:: ../../images/release_notes/2026_12_number_entry_bar.png
   :align: center
   :alt: Blue bar under a sum, red bar under an entry with two decimal points

|

A length in the tool table can also be typed with its unit, such as ``12.7mm`` or ``0.5in``. It is converted to the units of the machine.

.. image:: ../../images/release_notes/2026_12_tool_table_units.png
   :align: center
   :alt: 12.7mm typed into an inch tool table becomes 0.5000

|

Metric sample configurations
^^^^^^^^^^^^^^^^^^^^^^^^^^^^

Each sample has its metric version in a folder beside it: ``probe_basic_mm``, ``probe_basic_lathe_mm``, ``atc_sim_mm`` and ``rack_atc_sim_mm``. Settings are saved per folder, so inch and metric in one folder loaded each other's values.

Other changes
^^^^^^^^^^^^^

- Probe Basic starts faster, the lathe most of all.
- The probe lockout follows **Probe Tool #** on the PROBING tab, where it was tied to T99. While that tool is in the spindle, CYCLE START is off, and on the mill FWD and REV too. With 0 entered there is no lockout. A move held with the probe in the spindle can be resumed.
- CYCLE START in MDI mode no longer switches off the feed hold input (``motion.feed-hold``). With a program loaded, the first press starts the program.
- A probe calibration that is refused keeps the offset already saved.
- The probing and tool touch off routines use the units of the machine and then put back the units that were active. The probing routines work with a WCO rotation active. The edge angle routines move along the edge at the traverse feed.
- The PROBING tab shows PROBING WITH … WORK ROTATION ACTIVE, with the angle, beside the probe picture while the active work offset has a WCO rotation.
- **FIND M6** stops only at real tool changes. It skips comments and codes such as M60, and starts from the top when a program is loaded.
- The screen shows the spindle direction (M3, M4, M5) correctly while a program runs.
- QtPyVCP starts on LinuxCNC 2.9 again.
- The lathe samples have more tools in their tool tables, and the metric lathe sample uses round metric values.
- The release notes link on the STATUS tab works again.
- The plot shows the tool again, on mill and lathe.
- Lathe inserts, drills and taps are drawn correctly in every tool orientation. The orientations are shown in :doc:`/debian_13_trixie/interface/tool_orientations_lathe`.
- A program saved again by a CAM program or an editor is read again by the plot and the editor, every time.
- The E-stop button stays on E-stop while a physical E-stop is still pressed.
- The toolpath turns back when the rotation of a work offset is set back to 0.

July 17, 2026 - Develop Update Release Notes
--------------------------------------------

**Database Tool Table for Mill Configurations**

Mill configurations can now store tool data in a SQLite database instead of the classic ``.tbl`` file, using LinuxCNC's native tool database interface. LinuxCNC and the Probe Basic tool table editor read and write the same database file, so the GUI and the machine can never disagree about tool data.

- Unified tool table editor on the tool page: core offset columns plus mill extras stored per tool, including a new **ATC column** marking whether each tool is storable in the ATC carousel.
- Enabled per config with ``[EMCIO] DB_PROGRAM = ./tool_db.sh`` and ``TOOL_DB_FILE``, plus ``CONFIG_FILE = custom_config.yml`` (wired for the DB tool table plugin) in ``[DISPLAY]``. The classic ``.tbl`` workflow remains available for a hand-built machine config that wants it.
- New import tools in the **Tools** menu seed a database from existing tool data: legacy ``.tbl`` files, Fusion 360 tool library exports (``.tools``/``.json``), or both merged by tool number. Importers write to a standalone file (never the live database) and offer to point the INI at the result, with an automatic INI backup.
- New reference sim config: ``configs/atc_sim/vmc_index_inch.ini``.
- New documentation page: :doc:`/debian_13_trixie/configuration/db_tool_table`.

**Database Tool Table Is Now the Standard for All Sim Configs**

Every sim config that ships a ``.desktop`` launcher (``atc_sim`` - all four inch/metric/index/graycode variants, ``rack_atc_sim``, ``probe_basic``, and ``probe_basic_lathe``) now runs the database tool table by default. The ``_db``-suffixed filenames used while this was an opt-in variant (``vmc_index_inch_db.ini``, ``custom_config_db.yml``) are gone - there is no longer a non-database sibling to distinguish them from, so the plain names (``custom_config.yml``, etc.) are the database-backed configs.

- ``probe_basic_lathe_db`` (the separate database-backed lathe folder) has been folded into ``probe_basic_lathe`` - it is no longer a separate directory. The classic ``.tbl``-based lathe config it replaces has been removed.
- ``rack_atc_sim`` and ``probe_basic`` (the base mill, no ATC) gained the database tool table for the first time as part of this change.
- The legacy ``.tbl`` files backing these sim configs were deleted; the database files they seeded remain in each config folder.
- ``probe_basic_asm`` and ``probe_basic_robot`` are unaffected - neither ships a launcher today.

**Manual Tool Change Fallback for Carousel ATC Machines**

The carousel M6 remap no longer aborts when a change cannot be completed automatically - it parks the carousel, shows the manual tool change dialog, and waits for the operator to swap the tool by hand. This covers tools not stored in the carousel, a full carousel, and tools flagged manual only.

- Unchecking a tool's ATC column in the database tool table makes it **manual only**: it is never stored into or fetched from the carousel - for oversize tools that do not fit between carousel pockets.
- The dialog now words the prompt for what the operator actually has to do. Manual removals show a bright red warning naming the cause (tool flagged non storable, or carousel full) instead of a routine-looking "insert tool" prompt, since confirming a removal without actually removing the tool could crash an oversize tool into the carousel on a later store attempt. An optional warning icon on the dialog is supported via the ``toolchange_dialog_pb.ui`` file, and terminal recovery commands for ending a manual change are documented in the Carousel ATC Setup page.
- Optional drawbar interlock: set ``[ATC] DRAWBAR_MONITOR_PIN`` to a HAL pin or signal reflecting drawbar actuation and the dialog resume button stays disabled during a manual removal until the drawbar has been pressed and released - physical evidence the tool came out. Fails open (button enables, error logged) if the pin cannot be read, so a misconfiguration can never strand the operator mid-change.
- Optional ``[ATC] MANUAL_CHANGE_X`` / ``MANUAL_CHANGE_Y`` move the head to a convenient position for hand swaps.
- Documented in :ref:`atc-setup`.
