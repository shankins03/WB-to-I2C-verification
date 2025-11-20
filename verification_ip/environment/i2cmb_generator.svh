class i2cmb_generator extends ncsu_component;

    // References to interface generators
    i2c_generator i2c_gen;
    wb_generator wb_gen;
    
    // Transaction objects
    i2c_transaction i2c_trans;
    wb_transaction wb_trans;
    
    // References to agents
    i2c_agent i2c_agt;
    wb_agent wb_agt;
    
    // Configuration objects
    i2c_configuration i2c_cfg;
    wb_configuration wb_cfg;
    
    // Register map constants
    localparam CSR_REG = 2'b00;
    localparam DPR_REG = 2'b01;
    localparam CMDR_REG = 2'b10;
    localparam FSMR_REG = 2'b11;
    
    // Command constants
    localparam SET_BUS_CMD = 8'b00000110;
    localparam START_CMD = 8'b00000100;
    localparam WRITE_CMD = 8'b00000001;
    localparam READ_ACK_CMD = 8'b00000010;
    localparam READ_NAK_CMD = 8'b00000011;
    localparam STOP_CMD = 8'b00000101;
    
    // Constructor
    function new(string name = "", ncsu_component_base parent = null);
        super.new(name, parent);
        i2c_trans = new("i2c_trans");
        wb_trans = new("wb_trans");
    endfunction
    
    // Set I2C agent and configuration
    function void set_i2c_agent(i2c_agent agent);
        this.i2c_agt = agent;
    endfunction
    
    function void set_i2c_configuration(i2c_configuration cfg);
        this.i2c_cfg = cfg;
    endfunction
    
    // Set WB agent and configuration
    function void set_wb_agent(wb_agent agent);
        this.wb_agt = agent;
    endfunction
    
    function void set_wb_configuration(wb_configuration cfg);
        this.wb_cfg = cfg;
    endfunction
    
    // Initialize and build the generators
    virtual function void build();
        // Create I2C generator
        i2c_gen = new("i2c_generator", this);
        i2c_gen.set_configuration(i2c_cfg);
        i2c_gen.set_agent(i2c_agt);
        
        // Create WB generator
        wb_gen = new("wb_generator", this);
        wb_gen.set_configuration(wb_cfg);
        wb_gen.set_agent(wb_agt);
    endfunction
    
    // Utility task to wait for interrupt
    task wait_for_interrupt();
        wb_trans = new("wb_irq_read");
        wb_trans.wb_address = CMDR_REG;
        wb_trans.wb_op_bit = wb_pkg::PARAM_READ;
        wb_agt.bus.wait_for_interrupt();
        wb_agt.bl_put(wb_trans);
    endtask
    
    // Test: Write 32 bytes to I2C bus using WB interface
    task test_write_i2c_bytes();
        bit [7:0] data_byte;
        
        $display("\n\n*** I2CMB GENERATOR: Testing Write of 32 bytes to I2C bus ***");
        
        // 1. Enable core
        wb_trans = new("wb_enable_core");
        wb_trans.wb_address = CSR_REG;
        wb_trans.wb_data = 8'b11000000; // Enable core
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        #20;
        
        // 2. Set I2C bus ID
        wb_trans = new("wb_set_bus_id");
        wb_trans.wb_address = DPR_REG;
        wb_trans.wb_data = 8'h05; // I2C bus ID
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        #20;
        
        // 3. Issue SET_BUS command
        wb_trans = new("wb_set_bus_cmd");
        wb_trans.wb_address = CMDR_REG;
        wb_trans.wb_data = SET_BUS_CMD;
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        wait_for_interrupt();
        
        // 4. Issue START command
        wb_trans = new("wb_start_cmd");
        wb_trans.wb_address = CMDR_REG;
        wb_trans.wb_data = START_CMD;
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        wait_for_interrupt();
        
        // 5. Write address byte
        wb_trans = new("wb_write_addr");
        wb_trans.wb_address = DPR_REG;
        wb_trans.wb_data = 8'h44; // I2C slave address (write)
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        
        // 6. Issue WRITE command
        wb_trans = new("wb_write_cmd");
        wb_trans.wb_address = CMDR_REG;
        wb_trans.wb_data = WRITE_CMD;
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        wait_for_interrupt();
        
        // 7. Write 32 data bytes
        for(int i = 0; i < 32; i++) begin
            data_byte = i; // Incrementing values
            
            // Write data byte to DPR
            wb_trans = new($sformatf("wb_write_data_%0d", i));
            wb_trans.wb_address = DPR_REG;
            wb_trans.wb_data = data_byte;
            wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
            wb_agt.bl_put(wb_trans);
            
            // Issue WRITE command
            wb_trans = new($sformatf("wb_write_cmd_%0d", i));
            wb_trans.wb_address = CMDR_REG;
            wb_trans.wb_data = WRITE_CMD;
            wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
            wb_agt.bl_put(wb_trans);
            wait_for_interrupt();
        end
        
        // 8. Issue STOP command
        wb_trans = new("wb_stop_cmd");
        wb_trans.wb_address = CMDR_REG;
        wb_trans.wb_data = STOP_CMD;
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        wait_for_interrupt();
        
        $display("*** I2CMB GENERATOR: Write test completed ***");
    endtask
    
    // Test: Read 32 bytes from I2C bus using WB interface
    task test_read_i2c_bytes();
        bit [7:0] read_data;
        
        $display("\n\n*** I2CMB GENERATOR: Testing Read of 32 bytes from I2C bus ***");
        
        // 1. Issue START command
        wb_trans = new("wb_start_cmd");
        wb_trans.wb_address = CMDR_REG;
        wb_trans.wb_data = START_CMD;
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        wait_for_interrupt();
        
        // 2. Write address byte with read bit set
        wb_trans = new("wb_write_addr_read");
        wb_trans.wb_address = DPR_REG;
        wb_trans.wb_data = 8'h89; // I2C slave address (read) - 0x44 + read bit
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        
        // 3. Issue WRITE command (for address)
        wb_trans = new("wb_write_cmd_addr");
        wb_trans.wb_address = CMDR_REG;
        wb_trans.wb_data = WRITE_CMD;
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        wait_for_interrupt();
        
        // 4. Read 31 data bytes with ACK
        for(int i = 0; i < 31; i++) begin
            // Issue READ_ACK command
            wb_trans = new($sformatf("wb_read_ack_%0d", i));
            wb_trans.wb_address = CMDR_REG;
            wb_trans.wb_data = READ_ACK_CMD;
            wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
            wb_agt.bl_put(wb_trans);
            wait_for_interrupt();
            
            // Read data byte from DPR
            wb_trans = new($sformatf("wb_read_data_%0d", i));
            wb_trans.wb_address = DPR_REG;
            wb_trans.wb_op_bit = wb_pkg::PARAM_READ;
            wb_agt.bl_put(wb_trans);
            read_data = wb_trans.wb_data;
            
            $display("  Read data[%0d] = 0x%h", i, read_data);
        end
        
        // 5. Read last byte with NAK
        wb_trans = new("wb_read_nak");
        wb_trans.wb_address = CMDR_REG;
        wb_trans.wb_data = READ_NAK_CMD;
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        wait_for_interrupt();
        
        // Read last data byte
        wb_trans = new("wb_read_last_data");
        wb_trans.wb_address = DPR_REG;
        wb_trans.wb_op_bit = wb_pkg::PARAM_READ;
        wb_agt.bl_put(wb_trans);
        read_data = wb_trans.wb_data;
        $display("  Read data[31] = 0x%h", read_data);
        
        // 6. Issue STOP command
        wb_trans = new("wb_stop_cmd");
        wb_trans.wb_address = CMDR_REG;
        wb_trans.wb_data = STOP_CMD;
        wb_trans.wb_op_bit = wb_pkg::PARAM_WRITE;
        wb_agt.bl_put(wb_trans);
        wait_for_interrupt();
        
        $display("*** I2CMB GENERATOR: Read test completed ***");
    endtask
    
    // Test using direct I2C transactions
    task test_direct_i2c_transactions();
        // Write test using direct I2C transactions
        $display("\n\n*** I2CMB GENERATOR: Testing direct I2C write transaction ***");
        i2c_trans = new("i2c_direct_write");
        i2c_trans.i2c_op_bit = i2c_pkg::WRITE;
        i2c_trans.i2c_address = 7'h44;
        
        // Fill data with incrementing values
        for(int i = 0; i < 32; i++) begin
            i2c_trans.i2c_data[i] = i;
        end
        
        i2c_agt.bl_put(i2c_trans);
        $display("*** I2CMB GENERATOR: Direct I2C write test completed ***");
        
        #1000; // Delay between tests
        
        // Read test using direct I2C transactions
        $display("\n\n*** I2CMB GENERATOR: Testing direct I2C read transaction ***");
        i2c_trans = new("i2c_direct_read");
        i2c_trans.i2c_op_bit = i2c_pkg::READ;
        i2c_trans.i2c_address = 7'h44;
        
        // Prepare read data
        for(int i = 0; i < 32; i++) begin
            i2c_trans.i2c_data[i] = 100 + i;
        end
        
        i2c_agt.bl_put(i2c_trans);
        $display("*** I2CMB GENERATOR: Direct I2C read test completed ***");
    endtask
    
    // Main run task
    virtual task run();
        $display("\n\n=== STARTING I2CMB GENERATOR TEST SEQUENCE ===\n");
        
        // Test direct I2C transactions first
        test_direct_i2c_transactions();
        
        #1000; // Delay between test scenarios
        
        // Run tests using WB interface to control I2C
        test_write_i2c_bytes();
        
        #1000; // Delay between tests
        
        test_read_i2c_bytes();
        
        $display("\n\n=== I2CMB GENERATOR TEST SEQUENCE COMPLETED ===\n");
    endtask
    
endclass 