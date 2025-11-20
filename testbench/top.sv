`timescale 1ns / 10ps
`include "../verification_ip/interface_packages/wb_pkg/src/wb_if.sv"
`include "../verification_ip/interface_packages/i2c_pkg/src/i2c_if.sv"
module top();

import ncsu_pkg::*;
import i2c_pkg::*;
import wb_pkg::*;
import i2cmb_env_pkg::*;
parameter int NUM_I2C_BUSSES = 1;
// parameter int I2C_ADDR_WIDTH = 7;
// parameter int I2C_DATA_WIDTH = 8;

// Parameters for Lab 1 "test flow"
parameter CSR_reg = 2'b00; 	// CSR - 0
parameter DPR_reg = 2'b01;  // DPR - 1
parameter CMDR_reg = 2'b10;	// CMDR - 2
parameter FSMR_reg = 2'b11; // FSMR - 3


bit  clk;
bit  rst = 1'b1;
wire cyc;
wire stb;
wire we;
tri1 ack;
wire [WB_ADDR_WIDTH-1:0] adr;
wire [WB_DATA_WIDTH-1:0] dat_wr_o;
wire [WB_DATA_WIDTH-1:0] dat_rd_i;
wire irq;
tri  [NUM_I2C_BUSSES-1:0] scl;
tri  [NUM_I2C_BUSSES-1:0] sda;

reg [WB_DATA_WIDTH-1:0] read_CMDR;
bit second_read_segment;

i2c_agent test_i2c_agent;
i2c_configuration test_i2c_config; 
i2c_transaction test_i2c_trans;

wb_agent test_wb_agent;
wb_configuration test_wb_config;
wb_transaction test_wb_trans;

reg [WB_DATA_WIDTH-1:0] read_val;
reg [WB_DATA_WIDTH-1:0] read_val_2;

i2cmb_test test;

// ****************************************************************************
// Instantiate the I2C Bus Functional Model
i2c_if       #(
      .I2C_ADDR_WIDTH(I2C_ADDR_WIDTH),
      .I2C_DATA_WIDTH(I2C_DATA_WIDTH)
      )
i2c_bus (
  // System sigals
  .scl(scl),
  .sda(sda)
  );

// ****************************************************************************
// Instantiate the Wishbone master Bus Functional Model
wb_if       #(
      .ADDR_WIDTH(WB_ADDR_WIDTH),
      .DATA_WIDTH(WB_DATA_WIDTH)
      )
wb_bus (
  // System sigals
  .clk_i(clk),
  .rst_i(rst),
  .irq_i(irq),
  // Master signals
  .cyc_o(cyc),
  .stb_o(stb),
  .ack_i(ack),
  .adr_o(adr),
  .we_o(we),
  // Slave signals
  .cyc_i(),
  .stb_i(),
  .ack_o(),
  .adr_i(),
  .we_i(),
  // Shred signals
  .dat_o(dat_wr_o),
  .dat_i(dat_rd_i)
  );

// ****************************************************************************
// Clock generator
initial begin: clk_gen
	clk = 1'b0;
	forever begin
		#5 clk = ~clk;
	end
end

// ****************************************************************************
// Reset generator
initial begin: rst_gen
		#113 rst = 1'b0;
end 

// ****************************************************************************


// initial begin
// 	test_i2c_agent = new("i2c_TESTagent");
// 	test_i2c_agent.set_configuration(test_i2c_config);
// 	test_i2c_agent.bus = i2c_bus;
// 	test_i2c_agent.build();
// 	test_i2c_agent.run();
// end 

// initial begin
// 	test_wb_agent = new("wb_TESTagent");
// 	test_wb_config = new("wb_test_config");
// 	test_wb_agent.set_configuration(test_wb_config);
// 	test_wb_agent.bus = wb_bus;
// 	test_wb_agent.build();
// 	test_wb_agent.run();
// end

// Monitor Wishbone bus and display transfers in the transcript
// initial begin: wb_monitoring
//     // Declare local variables for task outputs
//     bit [WB_ADDR_WIDTH-1:0] addr;
//     bit [WB_DATA_WIDTH-1:0] data;
//     bit we_signal;
	
// 	forever begin

//     // Call the master_monitor task and pass local variables
// 	wb_bus.master_monitor(addr, data, we_signal);

//     // Display the monitored values
//     // $display("\n\tAddress = %0d", addr);
//     // $display("\tData = %0d", data);
//     // $display("\tWrite Enable = %0d", we_signal);
// 	#10;

// 	end   
// end

// i2c_agent test_agent;




initial begin
	ncsu_config_db#(virtual wb_if #(.ADDR_WIDTH(WB_ADDR_WIDTH), .DATA_WIDTH(WB_DATA_WIDTH)))::set("tst.env.wb_agent.bus", wb_bus);
	ncsu_config_db#(virtual i2c_if #(.I2C_ADDR_WIDTH(I2C_ADDR_WIDTH), .I2C_DATA_WIDTH(I2C_DATA_WIDTH)))::set("tst.env.i2c_agent.bus", i2c_bus);
	
	test = new("tst", null);

	wait(rst==0);
	// test.build();
	test.run();
	#1000;
	$finish;
end

// // ****************************************************************************
// // Waits for IRQ or DON bit of CMDR to be high
// task irq_don_flag();
// 	wait(irq);
// 	#1ns;
// 	wb_bus.master_read(CMDR_reg, read_CMDR);
// 	#1ns;
// endtask

// task enable_core_I2C_bus();
// 	wb_bus.master_write(CSR_reg, 8'b11xxxxxx);		// Write byte "1xxxxxxx" to the CSR register. This sets bit E to '1', enabling the core.
// 	wb_bus.master_write(DPR_reg, 8'h05); 			// Write byte 0x05 to the DPR, ID of I2C Bus
// endtask

// task set_bus();
// 	wb_bus.master_write(CMDR_reg, set_bus_command); // set bus command
// 	// irq_don_flag();									// Wait for interrupt or until DON bit of the CMDR reads '1'
// endtask

// task start_bus();
// 	wb_bus.master_write(CMDR_reg, start_command);	// Write byte "xxxxx100" to the CMDR, this is start command
// 	// irq_don_flag();									// Wait for interrupt or until DON bit of CMDR reads '1'
// endtask

// task write_to_bus();
// 	wb_bus.master_write(CMDR_reg, write_command);	// Write byte "xxxxx001" to the CMDR, this is write command
// 	// irq_don_flag();									// Wait for interrupt or until DON bit of CMDR reads '1'
// endtask

// task stop_bus();
// 	wb_bus.master_write(CMDR_reg, stop_command);	// Write byte "xxxxx101" to the CMDR, this is Stop command
// 	// irq_don_flag();									// Wait for interrupt or until DON bit of CMDR reads '1'
// endtask




// Define the flow of the simulation - 6.1 and 6.3
// initial begin: test_flow 
// 	while(rst) @(posedge clk) begin
// 		ncsu_config_db#(virtual wb_if #(.ADDR_WIDTH(WB_ADDR_WIDTH), .DATA_WIDTH(WB_DATA_WIDTH)))::set("wb_interface", wb_bus);
// 		ncsu_config_db#(virtual i2c_if #(.I2C_ADDR_WIDTH(I2C_ADDR_WIDTH), .I2C_DATA_WIDTH(I2C_DATA_WIDTH)))::set("i2c_interface", i2c_bus);
// 		#1000;
// 		second_read_segment = 0;
// 		enable_core_I2C_bus();
// 		set_bus();
// 		irq_don_flag();

// 		// **********************************
// // ****************************************************************************  
// 		// Test 1
// // ****************************************************************************     
// 		$display("\n\nWrite 32 incrementing values to the i2c_bus");
// 		start_bus();
// 		irq_don_flag();
// 		wb_bus.master_write(DPR_reg, 8'h44);

// 		write_to_bus();	
// 		irq_don_flag();
		
// 		for(int i = 0; i < 32; i++) begin
// 			wb_bus.master_write(DPR_reg, i);
// 			write_to_bus();
// 			irq_don_flag();
			
// 		end
// 		stop_bus();
// 		irq_don_flag();

// // ****************************************************************************         
// 		// Test 2 
// // ****************************************************************************     
// 		$display("\n\nRead 32 values from the i2c_bus");     
// 		// $display("Before starting second bus");
// 		start_bus();
// 		irq_don_flag();
// 		// $display("Before write of address bus");
// 		wb_bus.master_write(DPR_reg, 8'h89);			// Slave address 0x44 + 1 read bit = 0x89
		
// 		write_to_bus();
// 		irq_don_flag();
// 		// $display("Wrote address to second bus");
// 		for(int i = 0; i <31; i++) begin
// 			wb_bus.master_write(CMDR_reg, read_ack_command);	//011
// 			irq_don_flag();

// 			wb_bus.master_read(DPR_reg, read_val);
// 		end

// 		// Generator level handles
// 		wb_bus.master_write(CMDR_reg, read_nak_command);	//011
// 		irq_don_flag();

// 		wb_bus.master_read(DPR_reg, read_val);

// 		stop_bus();
// 		irq_don_flag();
		

		
// ****************************************************************************   
		// Test 3
// ****************************************************************************              
		// second_read_segment = 1;
		// $display("\n\nAlterenating writes and reads for 64 transfers");
		// for(int x = 0; x<64; x++) begin
		// 	start_bus();
		// 	irq_don_flag();
		// 	// $display("Starting bus");

		// 	wb_bus.master_write(DPR_reg, 8'h88);
		// 	write_to_bus();
		// 	irq_don_flag();

		// 	wb_bus.master_write(DPR_reg, x+64);
		// 	write_to_bus();
		// 	irq_don_flag();
		// 	// $display("Write");
			
		// 	stop_bus();
		// 	irq_don_flag();
		// 	// $display("Stopping bus");

		// 	start_bus();
		// 	irq_don_flag();
		// 	// $display("Starting bus 2");

		// 	wb_bus.master_write(DPR_reg, 8'h89);
		// 	write_to_bus();
		// 	irq_don_flag();

			
		// 	wb_bus.master_write(CMDR_reg, read_nak_command);
		// 	irq_don_flag();
		// 	wb_bus.master_read(DPR_reg, read_val_2);
		// 	// $display("Read val 2: %0d at time %t", read_val_2, $time);
			
		// 	// stop_bus();
		// 	// irq_don_flag();
		// 	// $display("Stopping bus 2");
		// 	second_read_segment = 0;
		// end
		// stop_bus();
		// irq_don_flag();
		
// 	end
// 	$finish;
// end 




// ****************************************************************************
// Instantiate the DUT - I2C Multi-Bus Controller
\work.iicmb_m_wb(str) #(.g_bus_num(NUM_I2C_BUSSES)) DUT
  (
    // ------------------------------------
    // -- Wishbone signals:
    .clk_i(clk),         // in    std_logic;                            -- Clock
    .rst_i(rst),         // in    std_logic;                            -- Synchronous reset (active high)
    // -------------
    .cyc_i(cyc),         // in    std_logic;                            -- Valid bus cycle indication
    .stb_i(stb),         // in    std_logic;                            -- Slave selection
    .ack_o(ack),         //   out std_logic;                            -- Acknowledge output
    .adr_i(adr),         // in    std_logic_vector(1 downto 0);         -- Low bits of Wishbone address
    .we_i(we),           // in    std_logic;                            -- Write enable
    .dat_i(dat_wr_o),    // in    std_logic_vector(7 downto 0);         -- Data input
    .dat_o(dat_rd_i),    //   out std_logic_vector(7 downto 0);         -- Data output
    // ------------------------------------
    // ------------------------------------
    // -- Interrupt request:
    .irq(irq),           //   out std_logic;                            -- Interrupt request
    // ------------------------------------
    // ------------------------------------
    // -- I2C interfaces:
    .scl_i(scl),         // in    std_logic_vector(0 to g_bus_num - 1); -- I2C Clock inputs
    .sda_i(sda),         // in    std_logic_vector(0 to g_bus_num - 1); -- I2C Data inputs
    .scl_o(scl),         //   out std_logic_vector(0 to g_bus_num - 1); -- I2C Clock outputs
    .sda_o(sda)          //   out std_logic_vector(0 to g_bus_num - 1)  -- I2C Data outputs
    // ------------------------------------
  );

// // Initialize I2C agent and generator
// initial begin
// 	test_i2c_config = new("i2c_config");
// 	test_i2c_agent = new("i2c_TESTagent");
// 	test_i2c_agent.set_configuration(test_i2c_config);
// 	test_i2c_agent.bus = i2c_bus;
// 	test_i2c_agent.build();
	
// 	// Start agent
// 	test_i2c_agent.run();
// end

// // Initialize WB agent and generator
// initial begin
// 	test_wb_config = new("wb_test_config");
// 	test_wb_agent = new("wb_TESTagent");
// 	test_wb_agent.set_configuration(test_wb_config);
// 	test_wb_agent.bus = wb_bus;
// 	test_wb_agent.build();
	
	
// 	// Start agent
// 	test_wb_agent.run();
// end


endmodule
