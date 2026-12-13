## PL clock: 100 MHz
set_property -dict { PACKAGE_PIN Y9 IOSTANDARD LVCMOS25 } [get_ports { clk }]
create_clock -name sys_clk -period 10.000 [get_ports { clk }]

## Reset switch SW7: '0' = reset, '1' = run (active low)
set_property -dict { PACKAGE_PIN M15 IOSTANDARD LVCMOS25 } [get_ports { rst }]

## Mode switch SW6: '0' = slow breathing, '1' = fast breathing
set_property -dict { PACKAGE_PIN H17 IOSTANDARD LVCMOS25 } [get_ports { mode_sel }]

## User LED0
set_property -dict { PACKAGE_PIN T22 IOSTANDARD LVCMOS25 } [get_ports { pwm }]
