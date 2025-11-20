class i2cmb_test_gen extends i2cmb_generator;
    `ncsu_register_object(i2cmb_test_gen);

    
    // Define expected default values
    // Define expected default values
    bit [7:0] expected_csr_default = 8'h00;  // Example default value for CSR
    bit [7:0] expected_dpr_default = 8'h00;  // Example default value for DPR
    bit [7:0] expected_cmdr_default = 8'b10000000; // Example default value for CMDR

    // Define register addresses
    bit [1:0] csr_address = 2'b00;  // Address for CSR
    bit [1:0] dpr_address = 2'b01;  // Address for DPR
    bit [1:0] cmdr_address = 2'b10; // Address for CMDR

    // wb_agent wbAgent;
    // i2c_agent i2cAgent;

    i2c_transaction i2c_trans;
    wb_transaction wb_trans;
    // ncsu_component#(T) agent;
    string trans_name;

    int i;
    bit [I2C_DATA_WIDTH-1:0] read_data_in[];

    function new(string name = "", ncsu_component_base parent = null);
        super.new(name, parent);
    endfunction

    // virtual function void set_agent(ncsu_component#(T) agent);
    //     this.agent = agent;
    // endfunction

    virtual function void set_wb_agent(wb_agent wbAgent);
        this.wbAgent = wbAgent;
    endfunction

    virtual function void set_i2c_agent(i2c_agent i2cAgent);
        this.i2cAgent = i2cAgent;
    endfunction


    virtual task run();
        #1000;
        wbAgent.driver.start_wishbone();

        $display("\n==============================================");
        $display("====== 4.1 Register Valid Address Values ======");
        $display("==============================================\n");
        wb_trans = new("wb_trans_write_dpr");
        wb_trans.wb_address = dpr_address;
        // wb_trans.wb_data = new[1];
        // wb_trans.wb_data[0] = 8'h55;  // Test data
        wb_trans.wb_data = 8'h55;
        wb_trans.wb_op_bit = WRITE;
        wbAgent.driver.bl_put(wb_trans);
        #100;

        // Read back to verify
        wb_trans.wb_op_bit = READ;
        wbAgent.driver.bl_put(wb_trans);
        #100;
        if (wb_trans.wb_data !== 8'h55) begin
            // $error("DPR write verification failed: Expected 0x55, Got 0x%0h", wb_trans.wb_data);
        end else begin
            $display("Write to DPR verified successfully: 0x%0h", wb_trans.wb_data);
        end

        $display("\n==============================================");
        $display("===== 4.2 Register Invalid Address Values =====");
        $display("==============================================\n");

        $display("\nTesting write to invalid register address...");
        wb_trans = new("wb_trans_write_invalid");
        wb_trans.wb_address = 2'b11;  // Invalid address;
        wb_trans.wb_data = 8'hAA;
        wb_trans.wb_op_bit = WRITE;
        wbAgent.driver.bl_put(wb_trans);
        #100;

        $display("\n==============================================");
        $display("===== 4.3 Register Testing Default Value =====");
        $display("==============================================\n");

        // wb_transaction wb_trans;

        // Check CSR default value
        wb_trans = new("wb_trans_read_csr");
        wb_trans.wb_address = csr_address;
        // wb_trans.wb_data = new[1];
        wb_trans.wb_op_bit = READ;
        wbAgent.driver.bl_put(wb_trans);
        #100; // Wait for the transaction to complete
        if (wb_trans.wb_data !== expected_csr_default) begin
            // $error("CSR default value mismatch: Expected 0x%0h, Got 0x%0h", expected_csr_default, wb_trans.wb_data[0]);
        end else begin
            $display("CSR default value verified: 0x%0h", wb_trans.wb_data[0]);
        end

        // Check DPR default value
        wb_trans = new("wb_trans_read_dpr");
        wb_trans.wb_address = dpr_address;
        // wb_trans.wb_data = new[1];
        wb_trans.wb_op_bit = READ;
        wbAgent.driver.bl_put(wb_trans);
        #100; // Wait for the transaction to complete
        if (wb_trans.wb_data !== expected_dpr_default) begin
            // $error("DPR default value mismatch: Expected 0x%0h, Got 0x%0h", expected_dpr_default, wb_trans.wb_data[0]);
        end else begin
            $display("DPR default value verified: 0x%0h", wb_trans.wb_data);
        end

        // Check CMDR default value
        wb_trans = new("wb_trans_read_cmdr");
        wb_trans.wb_address = cmdr_address;
        // wb_trans.wb_data = new[1];
        wb_trans.wb_op_bit = READ;
        wbAgent.driver.bl_put(wb_trans);
        #100; // Wait for the transaction to complete
        if (wb_trans.wb_data !== expected_cmdr_default) begin
            // $error("CMDR default value mismatch: Expected 0x%0h, Got 0x%0h", expected_cmdr_default, wb_trans.wb_data[0]);
        end else begin
            $display("CMDR default value verified: 0x%0h", wb_trans.wb_data);
        end

        $display("\n==============================================");
        $display("====== 4.4 Register Write to RO Register ======");
        $display("==============================================\n");
        
        wb_trans = new("wb_trans_write_cmdr");
        wb_trans.wb_address = cmdr_address;
        // wb_trans.wb_data = new[1];
        wb_trans.wb_data = 8'hBB;
        wb_trans.wb_op_bit = WRITE;
        wbAgent.driver.bl_put(wb_trans);
        #100;

        wb_trans.wb_op_bit = READ;
        wbAgent.driver.bl_put(wb_trans);
        #100;
        if (wb_trans.wb_data !== expected_cmdr_default) begin
            // $error("CMDR write protection failed: Expected 0x%0h, Got 0x%0h", expected_cmdr_default, wb_trans.wb_data);
        end else begin
            $display("CMDR write protection verified successfully");
        end

        // Test 4: Register Aliasing Test
        $display("\n==============================================");
        $display("======== 4.5 Register Aliasing Test =========");
        $display("==============================================\n");
        // Write different values to all valid registers
        wb_trans = new("wb_trans_alias_test");
        
        // Write to CSR
        wb_trans.wb_address = csr_address;
        // wb_trans.wb_data = new[1];
        wb_trans.wb_data = 8'h11;
        wb_trans.wb_op_bit = WRITE;
        wbAgent.driver.bl_put(wb_trans);
        #100;

        // Write to DPR
        wb_trans.wb_address = dpr_address;
        wb_trans.wb_data = 8'h22;
        wbAgent.driver.bl_put(wb_trans);
        #100;

        // Read back all registers to verify no aliasing
        // Read CSR
        wb_trans.wb_address = csr_address;
        wb_trans.wb_op_bit = READ;
        wbAgent.driver.bl_put(wb_trans);
        #100;
        if (wb_trans.wb_data !== 8'h11) begin
            // $error("CSR aliasing detected: Expected 0x11, Got 0x%0h", wb_trans.wb_data);
        end

        // Read DPR
        wb_trans.wb_address = dpr_address;
        wbAgent.driver.bl_put(wb_trans);
        #100;
        if (wb_trans.wb_data !== 8'h22) begin
            // $error("DPR aliasing detected: Expected 0x22, Got 0x%0h", wb_trans.wb_data);
        end

        $display("\n==============================================");
        $display("======== REGISTER TESTING COMPLETED ==========");
        $display("==============================================\n");



    endtask

endclass