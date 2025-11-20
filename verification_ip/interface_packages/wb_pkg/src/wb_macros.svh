// typedef enum bit {WRITE = 0, READ = 1} i2c_op_t;
parameter int WB_ADDR_WIDTH = 2;
parameter int WB_DATA_WIDTH = 8;
parameter bit PARAM_READ = 1;
parameter bit PARAM_WRITE = 0;;

parameter CSR_reg = 2'b00; 	// CSR - 0
parameter DPR_reg = 2'b01;  // DPR - 1
parameter CMDR_reg = 2'b10;	// CMDR - 2
parameter FSMR_reg = 2'b11; // FSMR - 3

parameter read_nak_command = 8'bxxxxx011;
parameter read_ack_command = 8'bxxxxx010;
parameter set_bus_command = 8'bxxxxx110;
parameter start_command = 8'bxxxxx100;
parameter write_command = 8'bxxxxx001;
parameter stop_command = 8'bxxxxx101;

// parameter int I2C_ADDR_WIDTH = 7;
// parameter int I2C_DATA_WIDTH = 8;

