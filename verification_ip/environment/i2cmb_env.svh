class i2cmb_env extends ncsu_component;

    // Interface agents
    i2c_agent i2c_agt;
    wb_agent wb_agt;
    
    // Configuration objects
    i2c_configuration i2c_cfg;
    wb_configuration wb_cfg;
    
    // Environment generator
    i2cmb_generator i2cmb_gen;
    
    // Virtual interfaces
    virtual i2c_if i2c_bus;
    virtual wb_if #(.ADDR_WIDTH(WB_ADDR_WIDTH), .DATA_WIDTH(WB_DATA_WIDTH)) wb_bus;
    
    // Constructor
    function new(string name = "", ncsu_component_base parent = null);
        super.new(name, parent);
    endfunction
    
    // Set interfaces
    function void set_i2c_if(virtual i2c_if i2c_bus);
        this.i2c_bus = i2c_bus;
    endfunction
    
    function void set_wb_if(virtual wb_if #(.ADDR_WIDTH(WB_ADDR_WIDTH), .DATA_WIDTH(WB_DATA_WIDTH)) wb_bus);
        this.wb_bus = wb_bus;
    endfunction
    
    // Build the environment components
    virtual function void build();
        // Create configurations
        i2c_cfg = new("i2c_cfg");
        wb_cfg = new("wb_cfg");
        
        // Create and configure I2C agent
        i2c_agt = new("i2c_agent", this);
        i2c_agt.set_configuration(i2c_cfg);
        i2c_agt.bus = i2c_bus;
        i2c_agt.build();
        
        // Create and configure WB agent
        wb_agt = new("wb_agent", this);
        wb_agt.set_configuration(wb_cfg);
        wb_agt.bus = wb_bus;
        wb_agt.build();
        
        // Create and configure generator
        i2cmb_gen = new("i2cmb_generator", this);
        i2cmb_gen.set_i2c_agent(i2c_agt);
        i2cmb_gen.set_i2c_configuration(i2c_cfg);
        i2cmb_gen.set_wb_agent(wb_agt);
        i2cmb_gen.set_wb_configuration(wb_cfg);
        i2cmb_gen.build();
    endfunction
    
    // Run the environment
    virtual task run();
        fork
            i2c_agt.run();
            wb_agt.run();
        join_none
        
        // Allow some time for the agents to be ready
        #100;
        
        // Run the generator
        i2cmb_gen.run();
    endtask

endclass 