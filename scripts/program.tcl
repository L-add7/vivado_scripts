# 加载设置
source ../target.tcl
# 初始化 Vivado 硬件管理器环境
open_hw

# 获取FPGA_PART的前四位作为设备匹配模式
set DEVICE_PATTERN [string range $FPGA_PART 0 3]*
puts "Using device pattern: $DEVICE_PATTERN"

# 连接到本地硬件服务器（端口 3121）
connect_hw_server -url localhost:3121
# 选择匹配模式 */xilinx_tcf/Digilent/* 的硬件目标
current_hw_target [get_hw_targets */xilinx_tcf/Digilent/*]
#    设置 JTAG 编程时钟频率为 15MHz
set_property PARAM.FREQUENCY 15000000 [get_hw_targets */xilinx_tcf/Digilent/*]
# 打开选定的硬件目标（建立物理连接）
open_hw_target

#选择匹配 xc7z* 的 FPGA 设备
current_hw_device [get_hw_devices $DEVICE_PATTERN]
set_property PROBES.FILE {} [get_hw_devices $DEVICE_PATTERN]
set_property FULL_PROBES.FILE {} [get_hw_devices $DEVICE_PATTERN]

# 设置要烧录的比特流文件路径
# Hack to expand ${ABS_TOP} and ${TOP} properly, running set_property directly doesn't expand these variables
set set_cmd "set_property PROGRAM.FILE \{${ABS_TOP}/build/impl/${TOP}.bit\} \[get_hw_devices $DEVICE_PATTERN\]"
eval ${set_cmd}
# 烧录
program_hw_devices [get_hw_devices $DEVICE_PATTERN]
refresh_hw_device [get_hw_devices $DEVICE_PATTERN]
# 关闭硬件目标
close_hw
