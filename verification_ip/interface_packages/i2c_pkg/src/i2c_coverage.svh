class i2c_coverage_cg extends ncsu_component #(.T(i2c_transaction));
bit [7:0] coverage_data;
bit coverage_op;
bit [6:0] coverage_addr; 
integer i;

// Link to test plan
covergroup i2c_trans_cg;
    addr    : coverpoint coverage_addr {
        bins addr_h44 = {7'h44};
    }
    data    : coverpoint coverage_data;
    op      : coverpoint coverage_op;

    addr_x_op   : cross addr, op;
    addr_x_data : cross addr, data;
endgroup

function new(string name = "", ncsu_component_base parent = null);
    super.new(name, parent);
    i2c_trans_cg = new();
endfunction

virtual function void nb_put(T trans);
    for(i = 0; i < trans.i2c_data.size(); i++) begin
        coverage_addr = trans.i2c_address;
        coverage_data = trans.i2c_data[i];
        coverage_op = trans.i2c_op_bit;
        i2c_trans_cg.sample();
    end
endfunction

endclass
