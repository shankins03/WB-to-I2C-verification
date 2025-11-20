class i2cmb_env_configuration extends ncsu_configuration;   

    `ncsu_register_object(i2cmb_env_configuration);

    i2c_configuration i2c_cfg;
    wb_configuration wb_cfg;

    function new(string name = "");
        super.new(name);
        i2c_cfg = new("i2c_configuration");
        wb_cfg = new("wb_configuration");
    endfunction

endclass
