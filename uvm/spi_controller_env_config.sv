`ifndef SPI_CONTROLLER_ENV_CONFIG_SV
	`define SPI_CONTROLLER_ENV_CONFIG_SV
	
	class spi_controller_env_config extends uvm_component;
		spi_slv_vif slv_vif;
		spi_cntrl_vif cntrl_vif;
		int unsigned threshold;
		
		`uvm_component_utils(spi_controller_env_config)
		
		function new (string name="", uvm_component parent);
			super.new(name, parent);
			 
			threshold = (`D_WIDTH + 2) * `CLK_DIV;
		endfunction
		
		
		virtual function void set_slv_vif(spi_slv_vif value);
			slv_vif = value;		
		endfunction
		
		virtual function spi_slv_vif get_slv_vif ();
			return slv_vif;
		endfunction
		
		
		virtual function void set_cntrl_vif(spi_cntrl_vif value);
			cntrl_vif = value;		
		endfunction
		
		virtual function spi_cntrl_vif get_cntrl_vif ();
			return cntrl_vif;
		endfunction
		
		virtual function void set_threshold(int unsigned value);
			threshold = value;		
		endfunction
		
		virtual function int unsigned get_threshold();
			return threshold;
		endfunction
		
	endclass
	
	
`endif