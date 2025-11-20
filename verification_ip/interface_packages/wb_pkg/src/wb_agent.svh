class wb_agent extends ncsu_component#(.T(wb_transaction));

wb_configuration wb_config;
wb_driver          driver;
wb_monitor         monitor;
wb_coverage_cg        coverage;
ncsu_component #(T) subscribers[$];
virtual wb_if#(.ADDR_WIDTH(WB_ADDR_WIDTH), .DATA_WIDTH(WB_DATA_WIDTH)) bus;

function new(string name = "", ncsu_component_base parent = null);
    super.new(name, parent);
    // if( !(ncsu_config_db#(virtual i2c_if)::get(get_full_name(), this.bus)) ) begin
    //     $display("abc_agent::ncsu_config_db::get() call for BFM handle failed for name: %s ",get_full_name());
    //     $finish;
    // end
endfunction

function void set_configuration(wb_configuration cfg);
    wb_config = cfg;
endfunction

virtual function void build();
    ncsu_config_db#(virtual wb_if#(.ADDR_WIDTH(WB_ADDR_WIDTH),.DATA_WIDTH(WB_DATA_WIDTH)))::get("tst.env.wb_agent.bus", this.bus);
    driver = new("wb_driver",this);
    driver.set_configuration(wb_config);
    driver.build();
    driver.set_bus(bus);

    // if ( configuration.collect_coverage) begin
    //   coverage = new("coverage",this);
    //   coverage.set_configuration(configuration);
    //   coverage.build();
    //   connect_subscriber(coverage);
    // end

    monitor = new("wb_monitor",this);
    monitor.set_configuration(wb_config);
    monitor.set_agent(this);
    monitor.build();
    monitor.bus = this.bus;

    coverage = new("wb_coverage",this);
    coverage.build();
    connect_subscriber(coverage);
endfunction

virtual function void nb_put(T trans);
    foreach (subscribers[i]) subscribers[i].nb_put(trans);
endfunction

virtual task bl_put(T trans);
    driver.bl_put(trans);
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