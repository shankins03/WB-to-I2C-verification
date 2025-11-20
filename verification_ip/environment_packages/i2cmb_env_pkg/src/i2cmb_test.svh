class i2cmb_test extends ncsu_component #(.T(wb_transaction));

    i2cmb_env_configuration env_cfg;
    i2cmb_environment env;
    i2cmb_generator gen;
    string generator_type;

    function new(string name = "", ncsu_component_base parent = null);
        super.new(name, parent);
        env_cfg = new("cfg");
        // env_cfg.sample_cverage();
        env = new("env", this);
        env.set_configuration(env_cfg);
        env.build();

        if (!$value$plusargs("GEN_TRANS_TYPE=%s", generator_type)) begin
            generator_type = "i2cmb_generator";  // Default generator
        end
        $cast(gen, ncsu_object_factory::create(generator_type));
        // gen = new("gen", this);
        gen.set_i2c_agent(env.get_i2c_agent()); 
        gen.set_wb_agent(env.get_wb_agent());
        // gen.build();
    endfunction

    virtual task run();
        env.run();
        gen.run();
    endtask

endclass