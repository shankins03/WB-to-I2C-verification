class i2cmb_coverage extends ncsu_component#(.T(wb_transaction));

function new(string name = "", ncsu_component_base parent = null);
    super.new(name, parent);
endfunction

virtual function void nb_put(T trans);

endfunction

endclass