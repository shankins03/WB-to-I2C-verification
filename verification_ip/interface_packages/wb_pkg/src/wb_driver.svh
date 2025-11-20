class wb_driver extends ncsu_component#(.T(wb_transaction));
    

    wb_configuration wb_config;
    wb_transaction wb_trans;
    bit transfer_complete;
    bit [WB_DATA_WIDTH-1:0] read_CMDR;
    bit [WB_DATA_WIDTH-1:0] read_DPR;
    virtual wb_if#(.ADDR_WIDTH(WB_ADDR_WIDTH), .DATA_WIDTH(WB_DATA_WIDTH)) bus;

    // int i;

    function new(string name = "", ncsu_component_base parent = null);
        super.new(name, parent);
    endfunction

    function void set_configuration(wb_configuration cfg);
        wb_config = cfg; 
    endfunction

    function void set_bus(virtual wb_if#(.ADDR_WIDTH(WB_ADDR_WIDTH), .DATA_WIDTH(WB_DATA_WIDTH)) imported_bus);
        this.bus = imported_bus;
    endfunction
    
    
    virtual task bl_put(T trans);
        // $display("ADDRESS IN WB %d", trans.i2c_address[6:0]);
        if(trans.i2c_op_bit == PARAM_READ) begin
            start_bus();
            irq_don_flag();

            
            bus.master_write(DPR_reg, {trans.i2c_address[6:0], 1'b1});
            write_to_bus();
            irq_don_flag();

            if(trans.i2c_data.size() > 1) begin
                for(int i = 0; i < trans.i2c_data.size() - 1; i++) begin
                    collect_byte(1);
                end
                collect_byte(0);
            end
            else begin
                collect_byte(0);
            end

            stop_bus();
            irq_don_flag();

        end
        else begin
            start_bus();    
            irq_don_flag();

            // $display("ADDRESS IN WB %d", trans.i2c_address[6:0]);
            bus.master_write(DPR_reg, {trans.i2c_address[6:0], 1'b0});
            write_to_bus();
            irq_don_flag();

            for (int i = 0; i < trans.i2c_data.size(); i++) begin
                send_slave_byte(trans.i2c_data[i]);
            end
   
            // bus.master_write(DPR_reg, trans.i2c_data);
            // write_to_bus();
            // irq_don_flag();

            stop_bus();
            irq_don_flag();
        end
    endtask


    task send_slave_byte(input bit[7:0] data);
        bus.master_write(DPR_reg, data);
        write_to_bus();
        irq_don_flag();
    endtask

    task collect_byte(input bit byte_ack_bit);
        if(byte_ack_bit) begin
            bus.master_write(CMDR_reg, read_ack_command);
        end
        else begin
            bus.master_write(CMDR_reg, read_nak_command);
        end
        irq_don_flag();
        bus.master_read(DPR_reg, read_DPR);
    endtask

    task start_wishbone();
        enable_core_I2C_bus();
        command_set_bus();
        irq_don_flag();
    endtask

    task irq_don_flag();
        bus.wait_for_interrupt();
        bus.master_read(CMDR_reg, read_CMDR);
    endtask

    task enable_core_I2C_bus();
        bus.master_write(CSR_reg, 8'b11xxxxxx);		// Write byte "1xxxxxxx" to the CSR register. This sets bit E to '1', enabling the core.
        bus.master_write(DPR_reg, 8'h05); 			// Write byte 0x05 to the DPR, ID of I2C Bus
    endtask

    task command_set_bus();
        bus.master_write(CMDR_reg, set_bus_command); // set bus command
        // irq_don_flag();									// Wait for interrupt or until DON bit of the CMDR reads '1'
    endtask

    task start_bus();
        bus.master_write(CMDR_reg, start_command);	// Write byte "xxxxx100" to the CMDR, this is start command
        // irq_don_flag();									// Wait for interrupt or until DON bit of CMDR reads '1'
    endtask

    task write_to_bus();
        bus.master_write(CMDR_reg, write_command);	// Write byte "xxxxx001" to the CMDR, this is write command
        // irq_don_flag();									// Wait for interrupt or until DON bit of CMDR reads '1'
    endtask

    task stop_bus();
        bus.master_write(CMDR_reg, stop_command);	// Write byte "xxxxx101" to the CMDR, this is Stop command
        // irq_don_flag();									// Wait for interrupt or until DON bit of CMDR reads '1'
    endtask

endclass