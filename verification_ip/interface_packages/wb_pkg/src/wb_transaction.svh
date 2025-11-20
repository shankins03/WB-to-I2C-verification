class wb_transaction extends ncsu_transaction;
    `ncsu_register_object(wb_transaction)  // Register with factory so we can construct different extensions
    
    bit [WB_ADDR_WIDTH-1:0] wb_address;
    bit [WB_DATA_WIDTH-1:0] wb_data;
    bit wb_op_bit;

    bit [7-1:0] i2c_address;    
    bit [8-1:0] i2c_data[];
    bit i2c_op_bit;
    bit ack_bit;

    function new(string name="");
        super.new(name);
        i2c_data = new[0]; // Initialize to empty array
    endfunction

    // Clear the data array to prevent data from previous transactions
    function void clear_data();
        i2c_data = new[0]; // Reset to empty array
    endfunction

    virtual function string convert2string();
        return {super.convert2string(),$sformatf("address:%d data:%d operation:%d", wb_address, wb_data, wb_op_bit)};
    endfunction

    virtual function bit [WB_ADDR_WIDTH-1:0] get_address();
        return wb_address;
    endfunction

    virtual function bit [WB_DATA_WIDTH-1:0] get_data();
        return wb_data;
    endfunction

    function bit compare(wb_transaction rhs); // 1 if the same, 0 o.w.
        return ((this.wb_address == rhs.wb_address) && (this.wb_data == rhs.wb_data) && (this.wb_op_bit == rhs.wb_op_bit));
    endfunction


endclass