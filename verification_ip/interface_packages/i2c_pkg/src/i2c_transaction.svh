class i2c_transaction extends ncsu_transaction;
    `ncsu_register_object(i2c_transaction)  // Register with factory so we can construct different extensions
    
    bit [I2C_ADDR_WIDTH-1:0] i2c_address;
    bit [I2C_DATA_WIDTH-1:0] i2c_data [];
    bit i2c_op_bit;
    bit ack_bit;

    function new(string name="");
        super.new(name);
        i2c_data = new[0]; // Initialize to empty array
    endfunction

    // Clear the data array to prevent data from previous transactions
    function void clear_data();
        i2c_data.delete(); // Completely deallocate the array
    endfunction

    // // Helper function to populate data with incrementing values
    // function void populate_incrementing_data(int num_bytes);
    //     for(int i = 0; i < num_bytes; i++) begin
    //         i2c_data[i] = i;
    //     end
    // endfunction

    virtual function string convert2string();
        return {super.convert2string(),$sformatf("address:%d data:%p operation:%d", i2c_address, i2c_data, i2c_op_bit)};
    endfunction

    virtual function bit[I2C_ADDR_WIDTH-1:0] get_address();
        return i2c_address;
    endfunction

    // virtual function bit[I2C_DATA_WIDTH-1:0] get_data();
    //     return i2c_data;
    // endfunction

    virtual function bit get_op_bit();
        return i2c_op_bit;
    endfunction

    function bit compare(i2c_transaction rhs); // 1 if the same, 0 o.w.
        return ((this.i2c_address == rhs.i2c_address) && (this.i2c_data == rhs.i2c_data) && (this.i2c_op_bit == rhs.i2c_op_bit));
    endfunction

endclass