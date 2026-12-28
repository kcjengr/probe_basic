=======================================
Machine Configuration (INI, HAL, Files)
=======================================

Creating a working Machine Configuration for Probe Basic
--------------------------------------------------------

   Probe Basic uses some different methods to offer its feature-rich user experience, which requires customized files and settings inside the HAL and INI files to function properly. Below is a guide to help create a working machine configuration for Probe Basic. This guide assumes a basic installation with manual tool changes. A future document will be available for more complex configurations with ATC and Coolant Cannon functionality.

Step 1: Create a basic configuration
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

   1. Create a configuration for your machine using Pncconf or mesact/mesact2 from the LinuxCNC menu in the applications drop-down in the upper menu bar. In this example, we are using Pncconf.
   2. It is Recommended to use the Axis GUI display for this initial build.
   3. Have your machine's wiring schematic premade to make filling in the required information fast, easy, and accurate in Pncconf.
   4. After completing the Pncconf configuration builder and creating a new machine configuration saved in the LinuxCNC config directory, start LinuxCNC using your new config to verify there are no errors.
   5. Test the machine to verify the base functionality is correct (e.g., jogging, spindle function, axis motion).
   6. Once completed and found to function correctly, proceed to step 2.

Step 2: Copy required files
^^^^^^^^^^^^^^^^^^^^^^^^^^^

   1. In the LinuxCNC config folder, locate your new config folder and the "probe_basic_machine_config_setup_files" folder.
   2. Open two folder windows on the desktop: the new Pncconf folder created for your machine and the probe_basic_machine_config_setup_files folder.
   3. Clean up the Pncconf folder by removing unneeded files (see images below for reference).
   4. Copy the required files from the probe_basic_machine_config_setup_files folder to the Pncconf config folder.

   ***the latest DEVELOP version requires ALL folders and files to be copied over (newly added files may not be shown in the images below)!***


   **As built pncconfig folder**

   .. image:: ../../images/pb_instruction_1.png
      :align: center

   |


   **Unneeded pncconfig files highlighted**

   .. image:: ../../images/pb_instruction_2.png
      :align: center

   |


   **Cleaned up pncconfig folder**
   
   .. image:: ../../images/pb_instruction_3.png
      :align: center

   |


   **Files to be Copied from probe_basic_machine_config_setup_files folder**

   .. image:: ../../images/pb_instruction_4_2.png
      :align: center

   |


   **Files Copied to pncconfig folder**

   .. image:: ../../images/pb_instruction_5_2.png
      :align: center
      :alt: Files Copied to pncconfig folder

   |


Step 3: Edit INI files
^^^^^^^^^^^^^^^^^^^^^^

   1. Open the Pncconf "my_LinuxCNC_machine.ini" file side by side with the supplied "probe_basic_required_ini_items.ini" file in a text editor.
   2. Integrate the lines from "probe_basic_required_ini_items.ini" into your existing file:
      - If a line is present in your machine file, use the Probe Basic settings for that line.
      - If a line is not in your machine file, copy it to the appropriate section in "my_LinuxCNC_machine.ini".
   3. Note that only ONE postgui HAL file can be called. Add any additional items to the existing probe_basic_postgui.hal file.
   4. Save the file and delete the "probe_basic_required_ini_items.ini" file from the folder.


   **Required ini file items for Probe Basic**

      .. code-block:: bash

         [DISPLAY]
         DISPLAY = probe_basic
         #  This sets the display to use the probe basic interface

         OPEN_FILE = ~/linuxcnc/nc_files/pb_examples/blank.ngc
         #  This sets the default file to open when starting probe basic

         CONFIG_FILE = custom_config.yml
         #  This sets the custom config file to use for probe basic
         #  and is used to set the custom config settings for probe basic
         #  or to add persisten widget settings that users add to the
         #  interface in any of the user tabs or user button customizable
         #  ui files.

         #  If Lathe configuration is used, LATHE = 1 is always required.
         #  BACK_TOOL_LATHE is an addition to it, not a replacement for it,
         #  so a back tool lathe sets both lines.
         LATHE = 1
         #  Required on every lathe, front or back tool post. This sets the
         #  lathe mode to on, for correct backplotter view, x axis jog key
         #  functionality, and diameter mode (G7) handling in the DROs.
         #  With this line missing the interface runs as a mill, and the X
         #  DRO will show half of any value entered while G7 is active.

         BACK_TOOL_LATHE = 1
         #  Add this line in addition to LATHE = 1 above, if your machine
         #  has a back tool post. It inverts the backplotter view and the
         #  x axis jog key direction for back tool post lathe machines.
         #  Leave it out, or comment it out, for a front tool post machine.

         MASTER_TOOL_OFFSET_MODE = true
         #  Lathe Only: Enables Master Tool Offset Mode for tool management.
         #  In this mode, one tool is designated as the "master" tool with X0/Z0
         #  offsets, and all other tools are measured and stored relative to the
         #  master tool rather than the machine coordinate system. This provides
         #  several benefits:
         #    * Simplified tool measurement workflow (measure relative to known tool)
         #    * Ability to change master tool assignment without remeasuring all tools
         #    * Master Tool Promotion: instantly promote any tool to master while
         #      preserving all tool-to-tool spatial relationships
         #  When enabled, use the touch_off_x_mt.ngc and touch_off_z_mt.ngc
         #  subroutines for tool measurement, and access the Master Tool Promotion
         #  feature from the "Master Tool Number" field in the Tool Offsets tab.
         #  Set to true to enable, false or omit to use standard LinuxCNC tool offsets.

         MAX_FEED_OVERRIDE = 2.000000
         #  This sets the maximum feed override for the feed override slider
         
         MAX_SPINDLE_OVERRIDE = 2.000000
         #  This sets the maximum spindle override for the spindle override slider

         MIN_SPINDLE_OVERRIDE = 0.500000
         #  This sets the minimum spindle override for the spindle override slider
         #  this is safest not set to zero to prevent spindle damage

         INTRO_GRAPHIC = pbsplash.png
         INTRO_TIME = 5
         #  These settings set the splash screen graphic and
         #  the time in seconds to display it during startup.

         INCREMENTS = JOG .01in .001in .0001in
         #  The recommended increments setting is 
         #  JOG + 3 Increment Settings for best display
         #  appearance in the interface without button
         #  spacing becoming a problem.

         USER_TABS_PATH = user_tabs/
         #  This sets the path for the user tabs
         #  a main user tab and a sidebar user tab
         #  can be created in the user_tabs folder
         #  these tabs can be customized for adding
         #  any features or widgets from qtpyvcp
         #  in QT Designer and will not be overwritten
         #  during updates to probe basic.

         USER_BUTTONS_PATH = user_buttons/
         #  This sets the path for the user buttons to be
         #  loaded from the USER_BUTTONS folder, this ui file
         #  can be edited for customized button display in the
         #  lower left section of the main screen and the ui file
         #  will not be overwritten on update.

         USER_DROS_PATH = user_dro_display/
         #  This sets the poath for the dro sub ui files
         #  to be loaded from the DRO_DISPLAY setting below

         DRO_DISPLAY = XYZ
         #  This setting sets the Axes to display in the DRO
         #  Options for mill are:
         #      XYZ
         #      XYZA
         #      XYZAB
         #      XYZAC
         #      XYZBC
         #      USER (which contains XYZABC, and can be edited or customized)
         #  Options for lathe are:
         #      XZ
         #      XZC
         #      XYZC
         #      USER (which contains XYZABC, and can be edited or customized)

         GEOMETRY = XYZ
         #  This setting is used by the backplotter to set axes translation
         #  and should match your machine configuration axes.

         OFFSET_COLUMNS = XYZ
         #  This setting sets the columns to display in the Offsets Table
         #  Typical settings for mill are: XYZR
         #  Typical settings for lathe are: XZ
         #  Options are:
         #      X = X Offset
         #      Y = Y Offset
         #      Z = Z Offset
         #      A = A Offset
         #      B = B Offset
         #      C = C Offset
         #      U = U Offset
         #      V = V Offset
         #      W = W Offset
         #      R = Rotation Offset

         TOOL_TABLE_COLUMNS = TZDR
         #  This setting sets the columns to display in the tool table
         #  Typical settings for mill are: TZDR
         #  Typical settings for lathe are: TXZIJDQR
         #  Options are:
         #      T = Tool Number
         #      P = Pocket Number
         #      X = Tool X Offset
         #      Y = Tool Y Offset
         #      Z = Tool Z Offset
         #      A = Tool A Offset
         #      B = Tool B Offset
         #      C = Tool C Offset
         #      U = Tool U Offset
         #      V = Tool V Offset
         #      W = Tool W Offset
         #      D = Tool Diameter Offset
         #      I = Front Angle (Lathe Only)
         #      J = Back Angle (Lathe Only)
         #      Q = Tool Orientation (Lathe Only)
         #      R = Remark or Tool Description

         KEYBOARD_JOG = true
         #  true =  keyboard jogging turned on
         #          defaults to keyboard jog safty active requiring ctrl+jog key
         #          ctrl+jog key speed adheres to config jog speed and jog speed slider
         #          ctrl+shift+jog key jogs at max linear velocity rapid speed
         #  false = keyboard jogging turned off

         KEYBOARD_JOG_SAFETY_OFF = true
         #  true =  keyboard jog safty off, only jog key is needed for motion
         #          jog key speed adheres to config jog speed setting and jog speed slider
         #          shift+jog key jogs at max linear velocity rapid speed
         #  false = keyboard jog safty activeon

         ATC_TAB_DISPLAY = 0
         #  ATC tab display options
         #      0 = Hide atc tab
         #      1 = Carousel atc display
         #      2 = Rack atc display

         USER_ATC_BUTTONS_PATH = user_atc_buttons/
         #  This can be commented out if not using ATC
         #  This sets the path for the user atc buttons to be
         #  loaded from the USER_ATC_BUTTONS folder, this ui file
         #  can be edited for customized button display in the
         #  MANUAL ATC tab in the ATC tab, the ui file will reside
         #  in the usrs config folder

         #  Non ATC machines use the following RS274NGC section.
         [RS274NGC]
         RS274NGC_STARTUP_CODE = F10 S300 G20 G17 G40 G49 G54 G64 P.001 G80 G90 G91.1 G92.1 G94 G97 G98
         PARAMETER_FILE = probe_basic.var
         OWORD_NARGS = 1
         NO_DOWNCASE_OWORD = 1
         SUBROUTINE_PATH = subroutines
         ON_ABORT_COMMAND = O<on_abort> CALL

         #  ATC machines use the following PYTHON and RS274NGC section.

         [PYTHON]
         TOPLEVEL = ./python/toplevel.py
         PATH_APPEND = ./python/

         [RS274NGC]
         RS274NGC_STARTUP_CODE = F10 S300 G20 G17 G40 G49 G54 G64 P0.001 G80 G90 G91.1 G92.1 G94 G97 G98
         PARAMETER_FILE = probe_basic.var
         OWORD_NARGS = 1
         NO_DOWNCASE_OWORD = 1
         SUBROUTINE_PATH = subroutines
         REMAP=M6  modalgroup=6 prolog=change_prolog ngc=toolchange epilog=change_epilog
         REMAP=M10 modalgroup=6 argspec=P ngc=m10
         REMAP=M11 modalgroup=6 argspec=p ngc=m11
         REMAP=M12 modalgroup=6 argspec=p ngc=m12
         REMAP=M13 modalgroup=6 ngc=m13
         REMAP=M21 modalgroup=6 ngc=m21
         REMAP=M22 modalgroup=6 ngc=m22
         REMAP=M23 modalgroup=6 ngc=m23
         REMAP=M24 modalgroup=6 ngc=m24
         REMAP=M25 modalgroup=6 ngc=m25
         
         [HAL]
         HALUI = halui
         POSTGUI_HALFILE = probe_basic_postgui.hal
         TWOPASS = on

         [TRAJ]
         AXES = 3
         COORDINATES = X Y Z

         #  OPTIONAL: Database tool table machines use the following EMCIO
         #  items in place of TOOL_TABLE. See the Database Tool Table doc
         #  page for the full setup guide.
         [EMCIO]
         DB_PROGRAM = ./tool_db.sh
         #  LinuxCNC reads and writes all tool data through this bundled
         #  backend (LinuxCNC tool database interface) instead of a .tbl
         #  file. TOOL_TABLE is not used when DB_PROGRAM is set, comment
         #  it out.

         TOOL_DB_FILE = tool_table.db
         #  Which database file in the config folder is live. Omit to
         #  default to tool_table.db. Requires DB_PROGRAM above, and
         #  CONFIG_FILE = custom_config.yml (wired for the DB tool table plugin) in the [DISPLAY] section.

      |

   For the database tool table setup guide see :doc:`db_tool_table`.


   
Step 4: Modify Post Gui Hal File
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

   Modify the following lines by commenting them out, they are used for testing in probe basic sim only and will error in the real machine configs.  the spindle feedback line can be used if it is setup in the main hal and the hardware is on the machine to provide a spindle speed input to linuxcnc.

      .. code-block:: bash

         loadrt time
         loadrt not
         
         addf time.0 servo-thread
         addf not.0 servo-thread
         net prog-running not.0.in <= halui.program.is-idle
         net prog-paused halui.program.is-paused => time.0.pause
         net cycle-timer time.0.start <= not.0.out
         net cycle-seconds qtpyvcp.timerseconds.in <= time.0.seconds
         net cycle-minutes qtpyvcp.timerminutes.in <= time.0.minutes
         net cycle-hours qtpyvcp.timerhours.in <= time.0.hours
         # *** Time items required for Probe Basic to run ***
         
         #  ---manual tool change signals---
         net tool-change-request     =>  qtpyvcp_manualtoolchange.change
         net tool-change-confirmed   <=  qtpyvcp_manualtoolchange.changed
         net tool-number             =>  qtpyvcp_manualtoolchange.number
         
         # *** Probe graphic simulation trigger push probe tip ***
         # net probe-in  =>  qtpyvcp.probe-in.out     <----comment this line out>
         net probe-in  <=  qtpyvcp.probe-led.on
         
         # *** Set line below for actual spindle readout from your hal file ***
         # net spindle-rpm-filtered scale_to_rpm.out  =>  qtpyvcp.spindle-encoder-rpm.in   <----comment this line out or connect to your rpm net pin>




Step 5: Modify HAL file
^^^^^^^^^^^^^^^^^^^^^^^

   1. Add digital and analog IO to the HAL file by modifying the following line:

      ::

         loadrt [EMCMOT]EMCMOT servo_period_nsec=[EMCMOT]SERVO_PERIOD num_joints=[KINS]JOINTS

      Add this to the end of the line:

      ::

         num_dio=6 num_aio=3

      The finished edit should look like this:

      ::

         loadrt [EMCMOT]EMCMOT servo_period_nsec=[EMCMOT]SERVO_PERIOD num_joints=[KINS]JOINTS num_dio=6 num_aio=3

   .. image:: ../../images/pb_instruction_8.png
      :align: center
      :alt: HAL file modification

   |

   2. Remove the red highlighted manual tool change dialog section from the bottom of the hal file as shown in the image below.  Probe basic uses its own built in dialog for manual tool changes which give the user better tool information and matches the ui visual theme more appropriately.

   .. image:: ../../images/pb_instruction_9.png
      :align: center
      :alt: Tool change section to remove

   |

.. _atc-setup:

Step 6: Set up the ATC (ATC machines only)
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

   Skip this step if your machine has no automatic tool changer.

   The INI settings an ATC needs are all in Step 3: ``ATC_TAB_DISPLAY``
   (``1`` for a carousel, ``2`` for a rack) and ``USER_ATC_BUTTONS_PATH`` in
   the ``[DISPLAY]`` section, and the ``[PYTHON]`` and ``[RS274NGC]``
   sections for ATC machines, which remap ``M6`` to the tool change macros.
   The ATC itself is set up on the ATC tab. Each setup field writes straight
   to a parameter in the var file, where the tool change macros read it. The
   fields can only be edited with the machine on, homed and idle.

Pocket contents
~~~~~~~~~~~~~~~

   The tool in each pocket is recorded in parameters #4001 to #4060, one per
   pocket: #4001 for pocket 1 through #4060 for pocket 60. LinuxCNC only
   remembers a parameter through a restart if it is listed in the var file,
   and the shipped var files list #4001 to #4024, enough for 24 pockets. For
   an ATC with more than 24 pockets, add a line to your var file for each
   extra pocket, up to #4060, keeping the file in numeric order:

   .. code-block:: text

      4025	0.000000
      4026	0.000000

Manual change position
~~~~~~~~~~~~~~~~~~~~~~

   A manual tool change only lifts Z to the clearance height, leaving the head
   wherever the change happened to interrupt it. On a large machine that can be
   well out of reach, and on a gantry with the rack down an inaccessible side it
   can be somewhere the operator cannot get to at all. A switch and three fields
   on the ATC setup page bring the head to the operator first:

   .. list-table::
      :header-rows: 1
      :widths: 34 14 52

      * - Field
        - Parameter
        - What it sets
      * - MAN TC POS
        - #3992
        - Turns the move on. On a rack the button reads MANUAL TOOL CHANGE
          POSITION. Most machines are already left somewhere sensible
          by the time the ATC has parked, so this ships off and nothing moves.
      * - MANUAL TC POS X
        - #3993
        - X machine coordinate the head moves to.
      * - MANUAL TC POS Y
        - #3994
        - Y machine coordinate the head moves to.
      * - MANUAL TC POS Z
        - #3995
        - Z machine coordinate the head drops to once it has arrived, for a
          comfortable working height.

   All three are ordinary machine coordinates, and 0 means the zero position
   rather than "not set" - plenty of machines use Z0 as their clearance height -
   so fill in all three, not only the ones you want changed. With the switch off
   nothing moves at all and the machine behaves exactly as it does today.

   The order is fixed and safe: Z retracts to the clearance height, the head
   traverses in X and Y at that height, and only then does it drop to the manual
   change Z. It happens after the ATC is parked and before the dialog appears,
   for hand loads and hand removals alike, so the tool is always swapped at the
   same reachable spot. It applies to the carousel and the rack.

   On a machine with no ATC at all, where M6 is not remapped, LinuxCNC does this
   itself: see ``[EMCIO] TOOL_CHANGE_POSITION`` and ``TOOL_CHANGE_QUILL_UP`` in
   the LinuxCNC INI documentation.

Carousel ATC
~~~~~~~~~~~~

   The carousel hardware (motor, position sensing, tool clamp, drawbar) is
   wired in your HAL files. Choose the kind of carousel your machine has. The
   HAL files and the macro folders are in ``configs/atc_sim``, and each kind
   has a sim there to try it with.

   .. list-table::
      :header-rows: 1
      :widths: 34 22 22 22

      * - Carousel
        - HAL file
        - Macros
        - Sim
      * - Pockets counted with a sensor, for example a Geneva mechanism
        - ``toolchange_index.hal``
        - ``subroutines``, copied in Step 2
        - ``vmc_index.ini``
      * - Turned and positioned by a stepper or servo motor, for example
          through a toothed belt
        - ``toolchange_stepper.hal``
        - ``macros_stepper``
        - ``vmc_stepper.ini``
      * - Position encoder: gray code, binary, BCD, or one sensor for every
          pocket
        - ``toolchange_gray.hal``
        - ``macros_encoder``
        - ``vmc_graycode.ini``

   ``macros_stepper`` and ``macros_encoder`` hold only the macros that turn the
   carousel. Copy the folder to your config folder and put it first in the
   ``[RS274NGC]`` section, so that the others still come from ``subroutines``:

   .. code-block:: ini

      SUBROUTINE_PATH = macros_stepper:subroutines

   A stepper or servo carousel also needs a ``[CAROUSEL]`` section in the INI
   file, with the motor steps for one pocket, the speed, the acceleration and
   the home offset. Copy it from ``vmc_stepper.ini``. It needs one home sensor
   and a motor with step and direction inputs. The home position is found with
   the first tool change after every start, and again after the machine was
   switched off or a turn was stopped halfway.

   The ``atc_sim`` README has the steps for each kind in detail. A carousel
   needs ``num_dio=8`` on the motion line from Step 5, in place of
   ``num_dio=6``.

   Set the carousel up on the SETUP tab of the ATC tab:

   .. list-table::
      :header-rows: 1
      :widths: 24 16 60

      * - Field
        - Parameter
        - What it sets
      * - POCKET COUNT
        - #3973
        - Number of pockets in the carousel, 1 to 60. The carousel on the
          ATC tab is drawn for the number entered. Tool changes stop with
          "ATC pocket count is not set" until it is entered.
      * - LOAD HEIGHT
        - #3981
        - The Z height in machine coordinates where the spindle clamps and
          unclamps a tool at the carousel. It must be below the safe Z
          height: a tool change stops before anything moves until it is,
          because the spindle would otherwise release the tool above the
          pocket.
      * - SAFE Z HEIGHT
        - #3982
        - The Z height in machine coordinates the spindle must reach to
          clear the tools while the carousel turns.
      * - STEP TIME
        - #3971
        - How long the carousel takes to move one pocket, in milliseconds.
          This only sets the speed of the carousel graphic on the ATC tab,
          it does not change the machine. 1000 if not set.
      * - User parameters 1 to 4
        - #3974 to #3977
        - Four values free for your own macros. The name beside each one
          can be edited to say what it is.

Manual tool change fallback
"""""""""""""""""""""""""""

   The carousel M6 remap (``toolchange.ngc``) does not abort when a tool
   change cannot be completed automatically. It parks the carousel, shows the
   Probe Basic manual tool change dialog, and waits for the operator to swap
   the tool by hand and press resume. This happens when:

   - the requested tool is not stored in any carousel pocket (manual load)
   - the tool in the spindle has nowhere to go - carousel full (manual removal)
   - the tool involved is a manual only tool (manual load and removal)

   Tools stored in the carousel are always put away and fetched
   automatically; the dialog only appears when a hand swap is unavoidable.

   A tool is **manual only** when its ATC column is unchecked in the tool
   table editor - intended for oversize tools that physically do not fit
   between carousel pockets. This requires the database tool table (the ATC
   column lives in the tool database, see :doc:`db_tool_table`); with the
   classic ``.tbl`` tool table every tool is treated as storable.

   The dialog words the prompt for what the operator actually has to do. A
   manual **load** shows the familiar "Insert tool" prompt. A manual
   **removal** replaces the prompt with a bright red warning naming the
   cause - the tool is flagged non storable, or there is no open carousel
   pocket - because pressing resume without physically removing the tool
   would let a later store attempt crash an oversize tool into the carousel.
   The dialog also supports an optional warning icon (a QLabel named
   ``lblWarnIcon`` in ``toolchange_dialog_pb.ui``), shown only during
   removals.

   The dialog handshake uses ``motion.digital-out-05`` (request) and
   ``motion.digital-in-06`` (confirmed), wired to the
   ``qtpyvcp_manualtoolchange`` component in ``probe_basic_postgui.hal``.
   The file copied in Step 2 is wired for a machine without an ATC. Replace
   its three ``qtpyvcp_manualtoolchange`` lines with these:

   .. code-block:: bash

      net mtc-request    motion.digital-out-05  =>  qtpyvcp_manualtoolchange.change
      net mtc-confirmed  qtpyvcp_manualtoolchange.changed  =>  motion.digital-in-06
      net tool-number    iocontrol.0.tool-prep-number  =>  qtpyvcp_manualtoolchange.number

   A HAL pin can belong to only one signal, and LinuxCNC does not start if it
   is given two. ``tool-number`` is the name Pncconf uses. If your HAL files
   connect ``iocontrol.0.tool-prep-number`` under another name, use that name
   in the third line.

   Then, in the HAL file of the machine, replace the ``tool-change-request``
   and ``tool-change-confirmed`` lines made by Pncconf with this one:

   .. code-block:: bash

      net tool-change-loop  iocontrol.0.tool-change  =>  iocontrol.0.tool-changed

Drawbar interlock (optional)
""""""""""""""""""""""""""""

   One optional INI key hardens a manual removal: the dialog resume button
   stays **disabled** until the drawbar has been pressed *and* released
   while the dialog is up, which is physical evidence the tool actually came
   out of the spindle. Leave it unset for no interlock.

   .. code-block:: bash

      [DISPLAY]
      DRAWBAR_MONITOR_PIN = drawbar-button

   The value is any HAL name ``hal.get_value()`` can read - a pin, a signal
   or a parameter. It must read **TRUE while the drawbar is actuated and
   FALSE at rest**, and it has to make that full true to false transition
   during the change, because the interlock waits for a press and a release.

   .. list-table::
      :header-rows: 1
      :widths: 34 66

      * - Value
        - When to use it
      * - ``motion.digital-in-02``
        - The tool unclamped sensor. ``m24.ngc`` already checks it with
          ``M66 P2``, so on an ATC machine built to these macros it is
          already wired. Best choice: it is evidence the tool released, not
          just that a button was pressed.
      * - ``motion.digital-out-02``
        - The drawbar solenoid drive, set by ``M64 P2`` and ``M65 P2``. Use
          this when there is no unclamped sensor - it is true while the
          operator holds unclamp and false when they let go.
      * - ``hm2_7i96s.0.gpio.005.in``
        - The raw input pin, when the drawbar button is not routed through
          the dio layer. ``parport.0.pin-10-in`` on a parport machine.
      * - ``drawbar-released``
        - Any signal name from your own HAL file - whatever you already
          ``net`` the drawbar to.

   To find the name on your machine:

   .. code-block:: bash

      halcmd show pin | grep -i draw
      halcmd show sig

   Two things to watch for:

   - **A normally closed switch inverts the interlock.** If the name reads
     TRUE at rest, the interlock is satisfied by the press instead of the
     release. Use the inverted pin (``hm2_...gpio.005.in_not``,
     ``parport.0.pin-10-in-not``) or invert it in HAL.
   - **A typo fails open.** If the name cannot be read the interlock
     disables itself, by design, so a mistake in the INI can never strand
     the operator with a dead resume button. It is logged, so confirm the
     name took by looking for ``Manual removal drawbar interlock enabled,
     monitoring <name>`` in the log at startup.

   Further notes:

   - The pin is read directly from HAL (``hal.get_value``), so no HAL wiring
     changes are needed - any readable pin or signal name works.
   - HAL keeps running while the M6 remap is waiting on the dialog, so a
     physical drawbar button wired through HAL works mid-change. UI buttons
     do NOT: MDI and action buttons are blocked while the remap macro is
     executing, and the modal dialog blocks clicks on the rest of the screen.
     This is why the pin should be a physical input or the HAL signal it
     drives.
   - Manual loads are not gated, only removals.
   - The sim configs set ``DRAWBAR_MONITOR_PIN = drawbar-button``. Both ATC
     toolchange HAL files net that signal to ``motion.digital-in-07`` and
     hand it to ``sim_pin`` as a momentary button, so a simulated removal is
     completed the same way a real one is: press and release
     ``drawbar-button`` in the sim_pin window, then press resume on the
     dialog. Comment the INI key out to run the sim without the interlock.
   - **Recovery reference:** a manual change waiting on the dialog can always
     be ended from a second terminal, since HAL stays live no matter what the
     interpreter or the GUI are doing. To abort the change entirely (the
     on_abort handler puts the dialog away):

     .. code-block:: bash

        halcmd setp halui.program.abort 1
        halcmd setp halui.program.abort 0

Rack ATC
~~~~~~~~

   The rack uses its own versions of six macros. Copy ``toolchange.ngc``,
   ``m13.ngc``, ``m21.ngc``, ``m22.ngc``, ``m24.ngc`` and ``m25.ngc`` from
   ``configs/rack_atc_sim/macros_sim`` (``configs/rack_atc_sim_mm/macros_sim``
   for a metric machine) into your ``subroutines`` folder, replacing the carousel
   versions copied in Step 2. The rack uses the same manual tool change
   fallback as the carousel, so it needs ``num_dio=8`` on the motion line from
   Step 5 as well, and the same ``qtpyvcp_manualtoolchange`` wiring in
   ``probe_basic_postgui.hal`` - see
   :ref:`the carousel notes above <atc-setup>` and
   ``configs/rack_atc_sim/probe_basic_postgui.hal`` for the reference wiring.

   The pockets must sit in a straight row parallel to the X or the Y axis.
   Set the rack up on the RACK SETUP tab of the ATC tab:

   .. list-table::
      :header-rows: 1
      :widths: 24 16 60

      * - Field
        - Parameter
        - What it sets
      * - POCKET COUNT
        - #3973
        - Number of pockets in the rack. The rack on the ATC tab is drawn for
          the number entered.
      * - ATC TRAVERSE FR
        - #3980
        - Feed rate for the moves at the rack: down to the load height, and
          sideways into and out of a pocket.
      * - LOAD HEIGHT
        - #3981
        - The Z height in machine coordinates where the spindle clamps and
          unclamps a tool in the rack. It must be below SAFE Z: a tool change
          stops before anything moves until it is.
      * - SAFE Z
        - #3982
        - The Z height in machine coordinates that clears the tools in the
          rack. The spindle moves to and from the rack at this height.
      * - P1 MACHINE POSITION X, Y
        - #3983, #3984
        - Machine position of the spindle centred on pocket 1.
      * - P2 MACHINE POSITION X, Y
        - #3985, #3986
        - Machine position of the spindle centred on pocket 2. With pocket 1
          this sets the spacing of the pockets and the direction the pocket
          numbers run.
      * - P1 CLEARANCE MACHINE POS X, Y
        - #3987, #3988
        - A position beside pocket 1, square to the row, where the spindle
          lowers to the load height before moving sideways into the pocket.
          Every pocket uses the same offset.
      * - User parameters 1 to 5
        - #3974 to #3978
        - Five values free for your own macros. The name beside each one
          can be edited to say what it is.
      * - ATC RACK ID
        - #3979
        - Read only, calculated from the positions above. See below.

   The rack ID is worked out from the positions as each one is entered, and
   shown in the read only ATC RACK ID field. There is nothing to press:

   .. list-table::
      :header-rows: 1
      :widths: 16 28 28 28

      * - Rack ID
        - Pocket row
        - Pocket numbers run
        - Clearance side
      * - 1
        - Parallel to Y
        - -Y to +Y
        - +X
      * - 2
        - Parallel to Y
        - -Y to +Y
        - -X
      * - 3
        - Parallel to Y
        - +Y to -Y
        - +X
      * - 4
        - Parallel to Y
        - +Y to -Y
        - -X
      * - 5
        - Parallel to X
        - -X to +X
        - +Y
      * - 6
        - Parallel to X
        - -X to +X
        - -Y
      * - 7
        - Parallel to X
        - +X to -X
        - +Y
      * - 8
        - Parallel to X
        - +X to -X
        - -Y

   An ATC RACK ID of 0 means the layout could not be worked out: pocket 1
   and pocket 2 are at the same position, the two pockets are not in line
   with X or Y, or the clearance position is not square to the row. The rack
   macros refuse to move while it is 0 and stop with "Rack layout invalid".
   Correct the positions and the ID is worked out again.

   The ID is stored in the var file, so it is only recalculated when one of
   the positions it is worked out from changes. Positions edited with the
   machine off or not homed are taken up as soon as the machine is on, homed
   and idle.

Launching Probe Basic
---------------------

   1. Under the CNC section of the drop-down applications menu, find your machine configuration and select it to launch.
   2. Check the box at the bottom of the launch window to create a desktop icon for easier starts.
   3. To set the Probe Basic icon:
      - Right-click the desktop launcher and select "edit launcher"
      - Click the current icon image, this will open the icon folder
      - Find and select the icon named "probe_basic_mill"

   You should now be ready to use Probe Basic with your machine configuration.

