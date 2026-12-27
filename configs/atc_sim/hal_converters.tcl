# Loads the parts that turn decimal HAL values into whole numbers and back.
# LinuxCNC 2.10 renamed them (conv_float_s32 became conv_real_sint, and so on),
# so this file loads the set the installed LinuxCNC has and gives the parts the
# same names either way: to-uint.0, to-sint.0 to to-sint.3, to-real.0 to to-real.3
# It has to be loaded before the HAL files that use them.

if {[llength [glob -nocomplain $::env(HAL_RTMOD_DIR)/conv_real_sint.*]]} {
    loadrt conv_real_uint names=to-uint.0
    loadrt conv_real_sint names=to-sint.0,to-sint.1,to-sint.2,to-sint.3
    loadrt conv_sint_real names=to-real.0,to-real.1,to-real.2,to-real.3
} else {
    loadrt conv_float_u32 names=to-uint.0
    loadrt conv_float_s32 names=to-sint.0,to-sint.1,to-sint.2,to-sint.3
    loadrt conv_s32_float names=to-real.0,to-real.1,to-real.2,to-real.3
}
