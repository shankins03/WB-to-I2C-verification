class i2c_agent extends ncsu_component#(.T(i2c_transaction));

i2c_configuration i2c_config;
i2c_driver          driver;
i2c_monitor         monitor;
i2c_coverage_cg     coverage;
ncsu_component #(T) subscribers[$];
virtual i2c_if#(.I2C_ADDR_WIDTH(7),.I2C_DATA_WIDTH(8)) bus;
// virtual i2c_if#(.I2C_ADDR_WIDTH(I2C_ADDR_WIDTH), .I2C_DATA_WIDTH(I2C_DATA_WIDTH)) imported_bus;

function new(string name = "", ncsu_component_base parent = null);
    super.new(name, parent);
    // if( !(ncsu_config_db#(virtual i2c_if)::get(get_full_name(), this.bus)) ) begin
    //     $display("i2c_agent::ncsu_config_db::get() call for BFM handle failed for name: %s ",get_full_name());
    //     $finish;
    // end
endfunction

function void set_configuration(i2c_configuration cfg);
    i2c_config = cfg;
endfunction

virtual function void build();
    ncsu_config_db#(virtual i2c_if#(.I2C_ADDR_WIDTH(7),.I2C_DATA_WIDTH(8)))::get("tst.env.i2c_agent.bus", bus);
    // this.bus = bus;
    driver = new("i2c_driver",this);
    driver.bus = this.bus;
    driver.set_configuration(i2c_config);
    // driver.set_bus(this.bus);
    driver.build();
    // driver.bus = this.bus;

    // if ( configuration.collect_coverage) begin
    //   coverage = new("coverage",this);
    //   coverage.set_configuration(configuration);
    //   coverage.build();
    //   connect_subscriber(coverage);
    // end

    monitor = new("i2c_monitor",this);
    monitor.set_configuration(i2c_config);
    monitor.set_agent(this);
    monitor.build();
    monitor.bus = this.bus;

    coverage = new("i2c_coverage",this);
    // coverage.set_configuration(i2c_config); 
    coverage.build();
    connect_subscriber(coverage);
endfunction

virtual function void nb_put(T trans);
    foreach (subscribers[i]) subscribers[i].nb_put(trans);
endfunction

virtual task bl_put(T trans);
    driver.bl_put(trans);
endtask

virtual task bl_get(output T trans);
    driver.bl_get(trans);
endtask 

virtual function void connect_subscriber(ncsu_component#(T) subscriber);
    subscribers.push_back(subscriber);
endfunction

virtual task run();
    fork
        monitor.run();
    join_none
endtask

endclass