package i2c_pkg;
    import ncsu_pkg::*;
    `include "../../ncsu_pkg/ncsu_macros.svh"

    // Parameters moved to i2c_macros.svh to avoid duplication
    `include "src/i2c_macros.svh" // defs first
    
    `include "src/i2c_configuration.svh"
    `include "src/i2c_transaction.svh"
    `include "src/i2c_coverage.svh"

    `include "src/i2c_driver.svh"
    `include "src/i2c_monitor.svh"
    `include "src/i2c_agent.svh"

endpackage
