=======================
Lathe Tool Orientations
=======================

The orientation (**Q - ORIENTATION** on the **TOOL TABLE** tab) says where the tool sits around its control point, the point your program moves. Click a tool in the picture to jump to its section.

.. raw:: html
   :file: tool_orientations_lathe/overview.html

In these pictures, down is X+, away from the centerline, and right is Z+, away from the chuck. The picture on the **TOOL TABLE** tab and the figure in the `LinuxCNC lathe manual <https://linuxcnc.org/docs/stable/html/lathe/lathe-user.html#sec:lathe-tool-orientation>`_ are drawn the same way up. On a lathe set up for a back tool post (``BACK_TOOL_LATHE = 1``), the backplot has X+ pointing up instead, so it is upside down to these pictures. The orientations and angles are the same.

.. note::

   The tools are drawn here as the backplot of the develop version draws them. The backplot of the stable version draws some of them differently. The orientations and angles are the same for both.


Front and Back Angle
--------------------

**I - FRONT ANGLE** and **J - BACK ANGLE** are the directions of the two edges that meet at the tip. Both are measured clockwise from Z+. Outside tools come out below 180°, inside tools above 180°.

.. raw:: html
   :file: tool_orientations_lathe/angles.html

- The angles on this page belong to the holder shown with them. Enter the angles of your own holder in the tool table.
- On Q7, LinuxCNC wants the front angle as a minus value: -30, not 330.


Grooving and Threading Tools
----------------------------

A grooving tool can be set from either edge or from its middle. The orientation says which of these points the Z offset belongs to.

.. raw:: html
   :file: tool_orientations_lathe/grooving.html

The same goes for a straight threading insert. With Q2 the control point is at the side of the insert that faces the chuck, so you know how close it can go to a shoulder. With Q6 it is at the point of the thread.


.. _lathe-q1:

Q1: Outside, Feeding Away From the Chuck
----------------------------------------

The tool sits down and to the left of the control point. Used for left-hand turning holders, and for turning up to a shoulder that faces the chuck.

.. raw:: html
   :file: tool_orientations_lathe/q1.html


.. _lathe-q2:

Q2: Outside, Feeding Toward the Chuck
-------------------------------------

The tool sits down and to the right of the control point. Used for right-hand turning and facing holders, the everyday outside tool.

.. raw:: html
   :file: tool_orientations_lathe/q2.html


.. _lathe-q3:

Q3: Inside, Feeding Toward the Chuck
------------------------------------

The tool sits up and to the right of the control point. Used for right-hand boring bars, the everyday inside tool.

.. raw:: html
   :file: tool_orientations_lathe/q3.html


.. _lathe-q4:

Q4: Inside, Feeding Away From the Chuck
---------------------------------------

The tool sits up and to the left of the control point. Used for left-hand boring bars, and for back boring behind a shoulder.

.. raw:: html
   :file: tool_orientations_lathe/q4.html


.. _lathe-q5:

Q5: Pointing Away From the Chuck
--------------------------------

The tool sits to the left, centered on the control point. Used for work on a face that looks at the chuck.

.. raw:: html
   :file: tool_orientations_lathe/q5.html


.. _lathe-q6:

Q6: Outside, Pointing at the Centerline
---------------------------------------

The tool sits straight down, centered on the control point. Used for neutral outside tools, such as a V insert for profiling, and for a grooving tool set from its middle.

.. raw:: html
   :file: tool_orientations_lathe/q6.html


.. _lathe-q7:

Q7: Pointing at the Chuck
-------------------------

The tool sits to the right, centered on the control point. Used for face grooving, neutral facing tools, drills and taps.

.. raw:: html
   :file: tool_orientations_lathe/q7.html


.. _lathe-q8:

Q8: Inside, Pointing Away From the Centerline
---------------------------------------------

The tool sits straight up, centered on the control point. Used for neutral inside tools, and for an inside grooving tool set from its middle.

.. raw:: html
   :file: tool_orientations_lathe/q8.html


.. _lathe-q9:

Q9: Drills and Taps
-------------------

The tool sits to the right, centered on the control point. Used for drills and taps on the centerline.

.. raw:: html
   :file: tool_orientations_lathe/q9.html


Tools Without Insert Data
-------------------------

A tool with no insert data in the tool table is drawn from its angles and diameter alone:

- **Q1 to Q8:** a wedge between the front and back angle.
- **Q1 to Q8, both angles the same:** a blade. The angle is 90 on Q1, Q2 and Q6, 270 on Q3, Q4 and Q8, 180 on Q5 and 360 on Q7.
- **Q9:** a plain round body of the tool's diameter.

On Q1 to Q8, a tool with both angles at 0 shows only a dot at the control point. For a blade on Q7, enter 360 for both angles.


Every Insert Side by Side
-------------------------

.. raw:: html
   :file: tool_orientations_lathe/all.html
