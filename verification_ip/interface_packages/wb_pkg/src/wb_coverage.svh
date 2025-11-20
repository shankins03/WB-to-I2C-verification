class wb_coverage_cg extends ncsu_component #(.T(wb_transaction));
bit [1:0] coverage_data;
// bit coverage_op;
bit [1:0] coverage_addr; 
bit coverage_we;

// Link to test plan
covergroup wb_trans_cg;
    addr    : coverpoint coverage_addr{
        bins addr_CSR = {2'b00};
        bins addr_DPR = {2'b01};
        bins addr_CMDR = {2'b10};
        // bins addr_FSMR = {2'b11};
    }
    data    : coverpoint coverage_data;
    we      : coverpoint coverage_we;

    addr_x_we : cross addr, we {
    ignore_bins csr_read = binsof(addr) intersect {2'b00} &&
                            binsof(we) intersect {1'b0};
    }

endgroup

function new(string name = "", ncsu_component_base parent = null);
    super.new(name, parent);
    wb_trans_cg = new();
endfunction

virtual function void nb_put(T trans);
    coverage_addr = trans.wb_address;
    coverage_data = trans.wb_data;
    coverage_we = trans.wb_op_bit;
    wb_trans_cg.sample();
endfunction

endclass