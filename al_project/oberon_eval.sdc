create_clock -name {sys_clk} -period 40.000 -waveform {0.000 20.000} [get_ports {CLK50M}]

set_cross_domain_timing domain
derive_clocks
rename_clock -name {pix_clk} [get_clocks {vid/pixel_pll_inst/pll_inst.clkc[0]}]

