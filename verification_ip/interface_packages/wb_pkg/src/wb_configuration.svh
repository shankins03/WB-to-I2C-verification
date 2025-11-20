class wb_configuration extends ncsu_configuration;

    // bit collect_coverage;

   
    function new(string name=""); 
        super.new(name);
        // i2c_configuration_cg = new;
    endfunction

    virtual function string convert2string();
        return {super.convert2string};
    endfunction

     function string get_name();
  	    return name;
    endfunction

endclass