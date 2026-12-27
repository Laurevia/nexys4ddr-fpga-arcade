# Vivado 2019.2 uses the Windows hostname in both default work paths.
# Scope the workaround to synthesis of this project, including child processes.
if {$::tcl_platform(platform) eq "windows" && ![string is ascii [info hostname]] && [string match "2019.2*" [version -short]]} {
    set_param synth.maxThreads 1
    set_param synth.elaboration.rodinMoreOptions {
        set work_path [file normalize [file join [pwd] .Xil synth_[pid]]]
        set ::env(RT_TMP) [file join $work_path tmp]
        file mkdir $::env(RT_TMP)
        rt::set_parameter enableSplitFlowPath "$work_path/"
    }
}
