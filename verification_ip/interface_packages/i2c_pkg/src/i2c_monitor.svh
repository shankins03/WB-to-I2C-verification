class i2c_monitor extends ncsu_component#(.T(i2c_transaction));

i2c_configuration i2c_config;
virtual i2c_if#(.I2C_ADDR_WIDTH(7), .I2C_DATA_WIDTH(8)) bus;

T monitored_trans;
ncsu_component #(T) parent;

function new(string name = "", ncsu_component#(T) parent = null);
    super.new(name, parent);
    this.parent = parent;
endfunction

function void set_configuration(i2c_configuration cfg);
    i2c_config = cfg; 
endfunction

function void set_agent(ncsu_component#(T) agent);
    parent = agent;
endfunction

function void set_bus(virtual i2c_if#(.I2C_ADDR_WIDTH(I2C_ADDR_WIDTH), .I2C_DATA_WIDTH(I2C_DATA_WIDTH)) imported_bus);
    this.bus = imported_bus;
endfunction

// function void set_bus(i2c_if bus) 
// endfunction

virtual task run();
    // bus.wait_for_reset();
    forever begin
        monitored_trans = new("i2c_monitored_trans");
        
        // Ensure data array is empty (not just null)
        monitored_trans.i2c_data = new[0];
        
        bus.monitor(monitored_trans.i2c_address, monitored_trans.i2c_op_bit, monitored_trans.i2c_data);
            
        // $display("")
        // $display("%s i2c_monitor::run() %s",
        //         get_full_name(),
        //         monitored_trans.convert2string()
        //         );
        parent.nb_put(monitored_trans);
        

    end
endtask


endclass