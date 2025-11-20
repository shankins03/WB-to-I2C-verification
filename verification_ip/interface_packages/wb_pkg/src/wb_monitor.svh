class wb_monitor extends ncsu_component#(.T(wb_transaction));

wb_configuration wb_config;
virtual wb_if #(.ADDR_WIDTH(WB_ADDR_WIDTH), .DATA_WIDTH(WB_DATA_WIDTH)) bus;

T monitored_trans;
ncsu_component #(T) agent;

function new(string name = "", ncsu_component_base parent = null);
    super.new(name, parent);
endfunction

function void set_configuration(wb_configuration cfg);
    wb_config = cfg; 
endfunction

function void set_bus(virtual wb_if #(.ADDR_WIDTH(WB_ADDR_WIDTH), .DATA_WIDTH(WB_DATA_WIDTH)) imported_bus);
    this.bus = imported_bus;
endfunction 

function void set_agent(ncsu_component#(T) agent);
    this.agent = agent;
endfunction


virtual task run();
    bus.wait_for_reset();
    forever begin
        monitored_trans = new("wb_transaction");
        // if (enable_transaction_viewing) begin
        //     $mointored_trans.start_time = $time;
        // end
        bus.master_monitor(monitored_trans.wb_address, 
                    monitored_trans.wb_data, 
                    monitored_trans.wb_op_bit
                    );
        // $display("%s wb_monitor::run() address %0d op bit %0d data %0d",
        //         get_full_name(),
        //         monitored_trans.wb_address, 
        //         monitored_trans.wb_op_bit, 
        //         monitored_trans.wb_data
        //         );
        this.agent.nb_put(monitored_trans);
    end
endtask


endclass