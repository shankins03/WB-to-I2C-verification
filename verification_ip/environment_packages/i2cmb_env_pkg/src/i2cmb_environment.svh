class i2cmb_environment extends ncsu_component#(.T(wb_transaction));
    i2cmb_env_configuration env_cfg;
    
    wb_agent wb_agent_inst;
    i2c_agent i2c_agent_inst;
    

    i2cmb_predictor pred;
    i2cmb_scoreboard scbd;
    i2cmb_coverage coverage;

    function new (string name = "", ncsu_component_base parent = null);
        super.new(name, parent);
    endfunction
    
    function void set_configuration(i2cmb_env_configuration cfg);
        env_cfg = cfg;
    endfunction

    virtual function void build();
        wb_agent_inst = new("wb_agent_inst", this);
        wb_agent_inst.set_configuration(env_cfg.wb_cfg);
        wb_agent_inst.build();

        i2c_agent_inst = new("i2c_agent_inst", this);
        i2c_agent_inst.set_configuration(env_cfg.i2c_cfg);
        i2c_agent_inst.build();

        pred = new("pred", this);
        pred.set_configuration(env_cfg);
        pred.build();

        scbd = new("scbd", this);
        scbd.build();

        coverage = new("coverage", this);
        // coverage.set_configuration(env_cfg);
        // coverage.build();

        wb_agent_inst.connect_subscriber(coverage);
        wb_agent_inst.connect_subscriber(pred);
        
        pred.set_scoreboard(scbd);

        i2c_agent_inst.connect_subscriber(scbd);

    endfunction


    function wb_agent get_wb_agent();
        return wb_agent_inst;
    endfunction


    function i2c_agent get_i2c_agent();
        return i2c_agent_inst;
    endfunction


    virtual task run();
        wb_agent_inst.run();
        i2c_agent_inst.run();
    endtask

endclass
