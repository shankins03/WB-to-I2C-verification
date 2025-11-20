class i2cmb_scoreboard extends ncsu_component#(.T(i2c_transaction));

function new(string name = "", ncsu_component_base parent = null);
    super.new(name, parent);
endfunction

T trans_in;
T trans_out;

virtual function void nb_transport(input T input_trans, output T output_trans);
    // $display({get_full_name()," nb_transport: expected transaction ",input_trans.convert2string()});
    this.trans_in = input_trans;
    this.trans_out = output_trans;
endfunction

virtual function void nb_put(T trans);
    ncsu_info("scoreboard::nb_put", $sformatf("%s %s", get_full_name(), trans.convert2string()), NCSU_MEDIUM); // NCSU_MEDIUM is inside typedefs
    // $display({get_full_name(), "nb_put", trans.convert2string()});
    // if(this.trans_in.compare(trans)) $display({get_full_name(), " transaction MATCH"});
    // else $display({get_full_name(), " transaction MISMATCH"});
endfunction


endclass
