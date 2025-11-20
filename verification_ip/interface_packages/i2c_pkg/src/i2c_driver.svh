class i2c_driver extends ncsu_component#(.T(i2c_transaction));
    `ncsu_register_object(i2c_driver);

    virtual i2c_if#(.I2C_ADDR_WIDTH(I2C_ADDR_WIDTH), .I2C_DATA_WIDTH(I2C_DATA_WIDTH)) bus;
    i2c_configuration i2c_config;
    i2c_transaction i2c_trans;
    bit transfer_complete;
    bit [I2C_DATA_WIDTH-1:0] fake_data [256];
    
    function new(string name = "", ncsu_component_base parent = null);
        super.new(name, parent);
    endfunction

    function void build();
        super.build();
    endfunction

    function void set_configuration(i2c_configuration cfg);
        i2c_config = cfg; 
    endfunction

    function void set_bus(virtual i2c_if#(.I2C_ADDR_WIDTH(I2C_ADDR_WIDTH), .I2C_DATA_WIDTH(I2C_DATA_WIDTH)) imported_bus);
        this.bus = imported_bus;
    endfunction

    virtual task bl_put(T trans);
        if(trans.i2c_op_bit == 0) bus.wait_for_i2c_transfer(trans.i2c_op_bit, trans.i2c_data);
        if(trans.i2c_op_bit == 1) begin
            bus.wait_for_i2c_transfer(trans.i2c_op_bit, fake_data);
            bus.provide_read_data(trans.i2c_data, transfer_complete);
        end
    endtask

endclass