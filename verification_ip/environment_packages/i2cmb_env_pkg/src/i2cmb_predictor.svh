class i2cmb_predictor extends ncsu_component#(.T(wb_transaction));

    i2cmb_scoreboard scoreboard;
    wb_transaction wb_trans;
    i2cmb_env_configuration env_cfg;

    function new(string name = "", ncsu_component_base parent = null);
        super.new(name, parent);
    endfunction

    virtual function void set_configuration(i2cmb_env_configuration cfg);
        env_cfg = cfg;
    endfunction

    virtual function void set_scoreboard(i2cmb_scoreboard scbd);
        this.scoreboard = scbd;
    endfunction

    virtual function void nb_put(T trans);
        // wb_trans = trans;
        // scoreboard.nb_put(trans);
    endfunction

    virtual function void build();
        // scoreboard = new("scoreboard", this);
        // scoreboard.set_configuration(env_cfg);
        // scoreboard.build();
    endfunction
endclass