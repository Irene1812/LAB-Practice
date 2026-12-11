## EGO-XZ7 PL Clock: 100 MHz
set_property PACKAGE_PIN Y9 [get_ports clk]
set_property IOSTANDARD LVCMOS25 [get_ports clk]
create_clock -period 10 [get_ports clk]

## Reset switch SW7
set_property -dict { PACKAGE_PIN M15 IOSTANDARD LVCMOS33 } [get_ports { rst }]

## Mode Switch SW6
set_property -dict { PACKAGE_PIN H17 IOSTANDARD LVCMOS33 } [get_ports { mode_sel }]

## User LED: LED0
set_property -dict { PACKAGE_PIN T22 IOSTANDARD LVCMOS33 } [get_ports { pwm }]