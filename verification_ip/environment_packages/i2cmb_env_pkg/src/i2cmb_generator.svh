class i2cmb_generator extends ncsu_component#(.T(wb_transaction));
    `ncsu_register_object(i2cmb_generator);

    wb_agent wbAgent;
    i2c_agent i2cAgent;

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
        begin
            #1000;
            wbAgent.driver.start_wishbone();
        end

        $display("\n==============================================");
        $display("==================  Test 1  ==================");
        $display("==============================================\n");

        i2c_trans = new("i2c_trans");
        i2c_trans.i2c_address = 7'h44;
        // $display("i2c agent address in i2c generator: %d", i2c_trans.i2c_address);
        i2c_trans.i2c_data = new[256];
        
        i2c_trans.i2c_op_bit = WRITE;

        wb_trans = new("wb_trans");
        wb_trans.i2c_address = 7'h44;
        // $display("i2c agent address in wb generator: %d", wb_trans.i2c_address);
        wb_trans.i2c_data = new[256];
        wb_trans.i2c_op_bit = WRITE;

        for(i = 0; i < 256; i++) 
        begin
		    i2c_trans.i2c_data[i] = i;
		    wb_trans.i2c_data[i] = i;
		// $display("Read Data in: %0d", read_data_in[i]);
	    end

        fork 
        begin
            i2cAgent.driver.bl_put(i2c_trans);
        end
        begin
            // $display("i2c agent address in generator: %d", wb_trans.i2c_address);
            wbAgent.driver.bl_put(wb_trans);
        end
        join


        $display("\n==============================================");
        $display("==================  Test 2  ==================");
        $display("==============================================\n");


        i2c_trans = new("i2c_trans1");
        i2c_trans.i2c_address = 7'h44;
        i2c_trans.i2c_data.delete();
        // i2c_trans.i2c_data = {};
        // $display("i2c agent address in i2c generator: %d", i2c_trans.i2c_address);
        i2c_trans.i2c_data = new[32];
        
        i2c_trans.i2c_op_bit = READ;

        wb_trans = new("wb_trans1");
        wb_trans.i2c_data.delete();
        // wb_trans.i2c_data = {};
        wb_trans.i2c_address = 7'h44;
        // $display("i2c agent address in wb generator: %d", wb_trans.i2c_address);
        wb_trans.i2c_data = new[32];
        wb_trans.i2c_op_bit = READ;

        for(i = 0; i < 32; i++) 
        begin
		    i2c_trans.i2c_data[i] = i+100;
		    wb_trans.i2c_data[i] = i+100;
		// $display("Read Data in: %0d", read_data_in[i]);
	    end

        fork 
        begin
            i2cAgent.driver.bl_put(i2c_trans);
        end
        begin
            // $display("i2c agent address in generator: %d", wb_trans.i2c_address);
            wbAgent.driver.bl_put(wb_trans);
        end
        join

        $display("\n==============================================");
        $display("==================  Test 3  ==================");
        $display("==============================================\n");


        for(i = 0; i < 64; i++) begin

            i2c_trans = new("i2c_trans");
            i2c_trans.i2c_address = 7'h44;
            i2c_trans.i2c_op_bit = WRITE;
            i2c_trans.i2c_data.delete();
            i2c_trans.i2c_data = new[1];
            i2c_trans.i2c_data[0] = 64+i;

            wb_trans = new("wb_trans");
            wb_trans.i2c_address = 7'h44;
            wb_trans.i2c_op_bit = WRITE;
            wb_trans.i2c_data.delete();
            wb_trans.i2c_data = new[1];
            wb_trans.i2c_data[0] = 64+i;
            
            begin
            fork 
            begin
                i2cAgent.driver.bl_put(i2c_trans);
            end
            begin
                wbAgent.driver.bl_put(wb_trans);
            end
            join
            end


            i2c_trans = new("i2c_trans");
            i2c_trans.i2c_address = 7'h44;
            i2c_trans.i2c_op_bit = READ;
            i2c_trans.i2c_data.delete();
            i2c_trans.i2c_data = new[1];
            i2c_trans.i2c_data[0] = 63-i;
            
            
            

            wb_trans = new("wb_trans");
            wb_trans.i2c_address = 7'h44;
            wb_trans.i2c_op_bit = READ;
            wb_trans.i2c_data.delete();
            wb_trans.i2c_data = new[1];
            wb_trans.i2c_data[0] = 63-i;

            begin
            fork 
            begin
                i2cAgent.driver.bl_put(i2c_trans);
            end
            begin
                wbAgent.driver.bl_put(wb_trans);
            end
            join
            end
        end


        

        
        // wbAgent.driver.stop_bus();
        // wbAgent.driver.irq_don_flag();
    endtask

    
endclass