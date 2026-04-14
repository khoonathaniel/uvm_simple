`ifndef SPI_CNTRL_ENV_SV
	`define SPI_CNTRL_ENV_SV
	
	class spi_cntrl_env extends uvm_env;
		spi_controller_env_config env_config;
		
		spi_slv_vif slv_vif;
	
		spi_cntrl_agent spi_agent;
		spi_slv_agent spi_slv;
		  
		spi_controller_model model;
		spi_controller_scoreboard scoreboard;
		
		`uvm_component_utils(spi_cntrl_env)
		
		function new(string name="", uvm_component parent);
			super.new(name, parent);
		endfunction
		
		virtual function void build_phase(uvm_phase phase);
			super.build_phase(phase);
			
			env_config = spi_controller_env_config::type_id::create("env_config", this);
			
			spi_agent = spi_cntrl_agent::type_id::create("spi_agent", this);
			spi_slv = spi_slv_agent::type_id::create("spi_slv_agent", this);
			
			model = spi_controller_model::type_id::create("model", this);
			scoreboard = spi_controller_scoreboard::type_id::create("scoreboard", this);
		endfunction
		
		virtual function void connect_phase(uvm_phase phase);
			super.connect_phase(phase);
			
			env_config.set_slv_vif(spi_slv.agent_config.get_vif());
			env_config.set_cntrl_vif(spi_agent.agent_config.get_vif());
			
			scoreboard.env_config = env_config;
			
			// connect from monitor to model
			spi_agent.monitor.output_port.connect(model.port_in_cntrl);
			spi_slv.monitor.output_port_cw.connect(model.port_in_slv_cw);
			
			// connect from monitor to scoreboard (agent)
			spi_slv.monitor.output_port_cw.connect(scoreboard.port_in_agent_slv_cw);
			spi_agent.monitor.output_port.connect(scoreboard.port_in_agent_cntrl);
		
			// connect from model to scoreboard (expected)
			model.port_out_spi_slv_cw.connect(scoreboard.port_in_model_slv_cw);
			model.port_out_spi_cntrl.connect(scoreboard.port_in_model_cntrl);
		
		endfunction
		
		
	endclass
	
	
`endif