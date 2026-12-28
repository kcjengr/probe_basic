# Closes LinuxCNC's splash screen, run by splash_closer.py. This is LinuxCNC's
# own way, see ErrorCheck() in the linuxcnc start script. AXIS sends the same
# message when it is ready.
#
# It has to be a file: wish then runs all of it before it can show its own
# window. Commands sent to wish one by one may come too late for that.
wm withdraw .
catch {send -async popimage destroy .}
destroy .
