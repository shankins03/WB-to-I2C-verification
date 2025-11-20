// package i2c_pkg;
//     typedef enum bit {WRITE = 0, READ = 1} i2c_op_t;
// endpackage

interface i2c_if       #(
      int I2C_ADDR_WIDTH = 7,                                
      int I2C_DATA_WIDTH = 8                               
      )
(
   // System sigals
    input wire scl,
    inout triand sda
  );

import i2c_pkg::*;
bit start_cond, stop_cond;
bit repeated_start = 0;

bit ack_bit = 1;    // Line is idle high

  // Read in bits, 8 at a time
  // Check if a stop condition
  // Check for a start condition

    always @(negedge sda) begin
        // wait(scl)
        if(scl) start_cond = 1'b1;
        else start_cond = 1'b0;
    end

    always @(posedge sda) begin
        if(scl) begin
            stop_cond = 1'b1;
            // $display("STOP CONDITION REACHED at %0t", $time);
        end
        else stop_cond = 1'b0;
    end

// ****************************************************************************            
    initial reset_bus();  
    task reset_bus();
        #5;
        start_cond = 0;
        stop_cond = 0;
    endtask
// **************************************************************************** 
     assign sda = (ack_bit) ? 1'bz : 1'b0;       // Set sda for ack/nack bit

// ****************************************************************************              
    task wait_for_i2c_transfer(
                output bit op,
                output bit [I2C_DATA_WIDTH-1:0] write_data [256]
                );  

                bit [I2C_DATA_WIDTH-1:0] data_byte;
                reg [I2C_ADDR_WIDTH-1:0] reg_addr;

                // $display("We in i2c %d", sda);
                // If repeated start, skip this

                if(repeated_start == 0) wait(start_cond);
                repeated_start = 0;
                // wait(start_cond);
                // #10;
                // ack_bit = 1;
                for(int i = I2C_ADDR_WIDTH-1; i >= 0; i--) begin
                    @(posedge scl);
                    reg_addr[i] = sda; 
                    // $display("\t\tINSIDE I2C Loop:%0d", reg_addr[i]);
                end

                @(posedge scl); 
                // #1ns;
                op = (sda) ? i2c_pkg::READ : i2c_pkg::WRITE;
                // op = sda;
                // $display("\n\tInside i2c: op = %0d at time %t", op, $time);
                @(negedge scl); 
                // force sda = 0;
                ack_bit = 0;
                // $display("\t\t\tSDA on address %0d", sda);
                @(negedge scl); 
                // release sda;
                ack_bit = 1;
                #1ns;
                
                // @(negedge scl) ack_bit = 0; // Pull ACK bit to acknowledge
                
                if(op == i2c_pkg::WRITE) 
                begin
                    // $display("Before loop");
                    for(int i = 0; i < 256; i++) 
                    begin 
                        // $display("Inside loop %d", i);
                        fork
                        begin
                            for(int j = I2C_DATA_WIDTH-1; j >= 0; j--) begin
                                @(posedge scl);
                                data_byte[j] = sda;
                            end
                            
                            @(negedge scl);
                            // force sda = 0;
                            ack_bit = 0;
                
                            @(negedge scl); 
                            // release sda;
                            ack_bit = 1;
                            write_data[i] = data_byte;
                            // $display("\n\tData = %0d", data_byte);
                        end

                        begin
                            wait(start_cond);
                            ack_bit = 1;
                            repeated_start = 1;
                        end

                        begin
                            // $display("Stop Condition Hit");
                            wait(stop_cond);
                            ack_bit = 1;
                            repeated_start = 0;
                        end
                        
                        join_any
                        disable fork;
                        if(stop_cond) break;   
                        if(start_cond) break;      
                    end
                    
                end
                
    endtask        


int byte_num = 0;
// ****************************************************************************              
    task provide_read_data(
                    input bit [I2C_DATA_WIDTH-1:0] read_data [],
                    output bit transfer_complete
                    );        

                    reg [I2C_ADDR_WIDTH-1:0] reg_addr;
                    bit op;
                    bit [I2C_DATA_WIDTH-1:0] data_byte;
                    reg read_ack_bit;
                    bit hold_sda;
                    bit continue_running;

                    // Reset byte counter at the start of each transaction
                    byte_num = 0;
                    // $display("PROVIDE_READ_DATA: Starting to provide %0d bytes", read_data.size());
                    
                    do begin
                        
                        // $display()
                        for(int j = I2C_DATA_WIDTH-1; j >= 0; j--) begin
                            hold_sda = read_data[byte_num][j];
                            force sda = hold_sda;
                            data_byte[j] = hold_sda;
                            #1ns;
                            @(negedge scl);
                        end
                        byte_num++;

                        release sda;

                        @(posedge scl);
                        read_ack_bit = sda;
                        @(negedge scl);

                        if(read_ack_bit) continue_running = 0;
                        else continue_running = 1;
                    end while(continue_running);

                    fork
                    begin
                        wait(stop_cond);
                        repeated_start = 0;
                    end
                    begin
                        wait(start_cond);
                        repeated_start = 1;
                    end
                    join_any
                    disable fork;
                    transfer_complete = 1;
                    // byte_num = 0;
                        

            
    endtask        

// ****************************************************************************              
    task monitor(
                output bit [I2C_ADDR_WIDTH-1:0] addr,
                output bit op,
                output bit [I2C_DATA_WIDTH-1:0] data []                   
                );

                bit [I2C_DATA_WIDTH-1:0] data_queue[$];
                bit [I2C_DATA_WIDTH-1:0] data_byte;
                
                // Ensure queue is empty at start
                data_queue.delete();
                
                wait(start_cond);

                for(int i = I2C_ADDR_WIDTH; i >= 0; i--) begin
                    @(posedge scl);
                    data_byte[i] = sda;
                end
                addr = data_byte >> 1;
                op = (data_byte[0]) ? i2c_pkg::READ : i2c_pkg::WRITE;
                @(negedge scl); 
                @(negedge scl); 
                
                if(op == i2c_pkg::WRITE) begin
                    for(int i = 0; i < 256; i++) begin 
                        fork
                        begin
                            for(int j = I2C_DATA_WIDTH-1; j >= 0; j--) begin
                                @(posedge scl);
                                data_byte[j] = sda;
                            end

                            @(negedge scl);
                            @(negedge scl); 
                            data_queue.push_back(data_byte);
                        end

                        begin
                            wait(stop_cond);
                        end

                        begin
                            wait(start_cond);
                        end
                        join_any
                        disable fork;
                        if(stop_cond||start_cond) break;         
                    end
                end

                if(op == i2c_pkg::READ) begin
                    for(int i = 0; i < 256; i++) 
                    begin 
                    
                        fork begin 
                            for(int j = I2C_DATA_WIDTH-1; j >= 0; j--) begin
                                @(posedge scl);
                                data_byte[j] = sda;
                            end
                            
                            // Store the data byte
                            data_queue.push_back(data_byte);

                            // Wait for ACK/NACK
                            @(posedge scl);
                            @(negedge scl);
                        end

                        begin
                            wait(stop_cond);
                        end

                        begin
                            wait(start_cond);
                        end

                        join_any
                        disable fork;

                        if(stop_cond) break;
                    end   
                end
                
                // Convert queue to dynamic array for output
                data = new[data_queue.size()];
                for(int i = 0; i < data_queue.size(); i++) begin
                    data[i] = data_queue[i];
                end
                                                 
    endtask 

endinterface
