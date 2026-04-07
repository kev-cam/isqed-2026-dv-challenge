//      // verilator_coverage annotation
        import dv_common_pkg::*;
        
        module aegis_aes (
 046810   input  logic        clk_i,
 000053   input  logic        rst_ni,
 013306   input  logic        tl_a_valid_i,
%000001   output logic        tl_a_ready_o,
~008415   input  logic [2:0]  tl_a_opcode_i,
~009375   input  logic [31:0] tl_a_address_i,
 001881   input  logic [31:0] tl_a_data_i,
 000053   input  logic [3:0]  tl_a_mask_i,
%000007   input  logic [7:0]  tl_a_source_i,
~000053   input  logic [1:0]  tl_a_size_i,
 013306   output logic        tl_d_valid_o,
 006463   input  logic        tl_d_ready_i,
~008415   output logic [2:0]  tl_d_opcode_o,
 001400   output logic [31:0] tl_d_data_o,
%000007   output logic [7:0]  tl_d_source_o,
 000015   output logic        tl_d_error_o,
%000005   output logic        intr_o,
%000000   output logic        alert_o
        );
        
          localparam int unsigned NUM_ROUNDS = 10;
        
 3541480   function automatic logic [7:0] sbox_fwd(input logic [7:0] v);
 3541480     logic [7:0] rom [0:255];
 3541480     rom[8'h00] = 8'h63;
 3541480     rom[8'h01] = 8'h7C;
 3541480     rom[8'h02] = 8'h77;
 3541480     rom[8'h03] = 8'h7B;
 3541480     rom[8'h04] = 8'hF2;
 3541480     rom[8'h05] = 8'h6B;
 3541480     rom[8'h06] = 8'h6F;
 3541480     rom[8'h07] = 8'hC5;
 3541480     rom[8'h08] = 8'h30;
 3541480     rom[8'h09] = 8'h01;
 3541480     rom[8'h0A] = 8'h67;
 3541480     rom[8'h0B] = 8'h2B;
 3541480     rom[8'h0C] = 8'hFE;
 3541480     rom[8'h0D] = 8'hD7;
 3541480     rom[8'h0E] = 8'hAB;
 3541480     rom[8'h0F] = 8'h76;
 3541480     rom[8'h10] = 8'hCA;
 3541480     rom[8'h11] = 8'h82;
 3541480     rom[8'h12] = 8'hC9;
 3541480     rom[8'h13] = 8'h7D;
 3541480     rom[8'h14] = 8'hFA;
 3541480     rom[8'h15] = 8'h59;
 3541480     rom[8'h16] = 8'h47;
 3541480     rom[8'h17] = 8'hF0;
 3541480     rom[8'h18] = 8'hAD;
 3541480     rom[8'h19] = 8'hD4;
 3541480     rom[8'h1A] = 8'hA2;
 3541480     rom[8'h1B] = 8'hAF;
 3541480     rom[8'h1C] = 8'h9C;
 3541480     rom[8'h1D] = 8'hA4;
 3541480     rom[8'h1E] = 8'h72;
 3541480     rom[8'h1F] = 8'hC0;
 3541480     rom[8'h20] = 8'hB7;
 3541480     rom[8'h21] = 8'hFD;
 3541480     rom[8'h22] = 8'h93;
 3541480     rom[8'h23] = 8'h26;
 3541480     rom[8'h24] = 8'h36;
 3541480     rom[8'h25] = 8'h3F;
 3541480     rom[8'h26] = 8'hF7;
 3541480     rom[8'h27] = 8'hCC;
 3541480     rom[8'h28] = 8'h34;
 3541480     rom[8'h29] = 8'hA5;
 3541480     rom[8'h2A] = 8'hE5;
 3541480     rom[8'h2B] = 8'hF1;
 3541480     rom[8'h2C] = 8'h71;
 3541480     rom[8'h2D] = 8'hD8;
 3541480     rom[8'h2E] = 8'h31;
 3541480     rom[8'h2F] = 8'h15;
 3541480     rom[8'h30] = 8'h04;
 3541480     rom[8'h31] = 8'hC7;
 3541480     rom[8'h32] = 8'h23;
 3541480     rom[8'h33] = 8'hC3;
 3541480     rom[8'h34] = 8'h18;
 3541480     rom[8'h35] = 8'h96;
 3541480     rom[8'h36] = 8'h05;
 3541480     rom[8'h37] = 8'h9A;
 3541480     rom[8'h38] = 8'h07;
 3541480     rom[8'h39] = 8'h12;
 3541480     rom[8'h3A] = 8'h80;
 3541480     rom[8'h3B] = 8'hE2;
 3541480     rom[8'h3C] = 8'hEB;
 3541480     rom[8'h3D] = 8'h27;
 3541480     rom[8'h3E] = 8'hB2;
 3541480     rom[8'h3F] = 8'h75;
 3541480     rom[8'h40] = 8'h09;
 3541480     rom[8'h41] = 8'h83;
 3541480     rom[8'h42] = 8'h2C;
 3541480     rom[8'h43] = 8'h1A;
 3541480     rom[8'h44] = 8'h1B;
 3541480     rom[8'h45] = 8'h6E;
 3541480     rom[8'h46] = 8'h5A;
 3541480     rom[8'h47] = 8'hA0;
 3541480     rom[8'h48] = 8'h52;
 3541480     rom[8'h49] = 8'h3B;
 3541480     rom[8'h4A] = 8'hD6;
 3541480     rom[8'h4B] = 8'hB3;
 3541480     rom[8'h4C] = 8'h29;
 3541480     rom[8'h4D] = 8'hE3;
 3541480     rom[8'h4E] = 8'h2F;
 3541480     rom[8'h4F] = 8'h84;
 3541480     rom[8'h50] = 8'h53;
 3541480     rom[8'h51] = 8'hD1;
 3541480     rom[8'h52] = 8'h00;
 3541480     rom[8'h53] = 8'hED;
 3541480     rom[8'h54] = 8'h20;
 3541480     rom[8'h55] = 8'hFC;
 3541480     rom[8'h56] = 8'hB1;
 3541480     rom[8'h57] = 8'h5B;
 3541480     rom[8'h58] = 8'h6A;
 3541480     rom[8'h59] = 8'hCB;
 3541480     rom[8'h5A] = 8'hBE;
 3541480     rom[8'h5B] = 8'h39;
 3541480     rom[8'h5C] = 8'h4A;
 3541480     rom[8'h5D] = 8'h4C;
 3541480     rom[8'h5E] = 8'h58;
 3541480     rom[8'h5F] = 8'hCF;
 3541480     rom[8'h60] = 8'hD0;
 3541480     rom[8'h61] = 8'hEF;
 3541480     rom[8'h62] = 8'hAA;
 3541480     rom[8'h63] = 8'hFB;
 3541480     rom[8'h64] = 8'h43;
 3541480     rom[8'h65] = 8'h4D;
 3541480     rom[8'h66] = 8'h33;
 3541480     rom[8'h67] = 8'h85;
 3541480     rom[8'h68] = 8'h45;
 3541480     rom[8'h69] = 8'hF9;
 3541480     rom[8'h6A] = 8'h02;
 3541480     rom[8'h6B] = 8'h7F;
 3541480     rom[8'h6C] = 8'h50;
 3541480     rom[8'h6D] = 8'h3C;
 3541480     rom[8'h6E] = 8'h9F;
 3541480     rom[8'h6F] = 8'hA8;
 3541480     rom[8'h70] = 8'h51;
 3541480     rom[8'h71] = 8'hA3;
 3541480     rom[8'h72] = 8'h40;
 3541480     rom[8'h73] = 8'h8F;
 3541480     rom[8'h74] = 8'h92;
 3541480     rom[8'h75] = 8'h9D;
 3541480     rom[8'h76] = 8'h38;
 3541480     rom[8'h77] = 8'hF5;
 3541480     rom[8'h78] = 8'hBC;
 3541480     rom[8'h79] = 8'hB6;
 3541480     rom[8'h7A] = 8'hDA;
 3541480     rom[8'h7B] = 8'h21;
 3541480     rom[8'h7C] = 8'h10;
 3541480     rom[8'h7D] = 8'hFF;
 3541480     rom[8'h7E] = 8'hF3;
 3541480     rom[8'h7F] = 8'hD2;
 3541480     rom[8'h80] = 8'hCD;
 3541480     rom[8'h81] = 8'h0C;
 3541480     rom[8'h82] = 8'h13;
 3541480     rom[8'h83] = 8'hEC;
 3541480     rom[8'h84] = 8'h5F;
 3541480     rom[8'h85] = 8'h97;
 3541480     rom[8'h86] = 8'h44;
 3541480     rom[8'h87] = 8'h17;
 3541480     rom[8'h88] = 8'hC4;
 3541480     rom[8'h89] = 8'hA7;
 3541480     rom[8'h8A] = 8'h7E;
 3541480     rom[8'h8B] = 8'h3D;
 3541480     rom[8'h8C] = 8'h64;
 3541480     rom[8'h8D] = 8'h5D;
 3541480     rom[8'h8E] = 8'h19;
 3541480     rom[8'h8F] = 8'h73;
 3541480     rom[8'h90] = 8'h60;
 3541480     rom[8'h91] = 8'h81;
 3541480     rom[8'h92] = 8'h4F;
 3541480     rom[8'h93] = 8'hDC;
 3541480     rom[8'h94] = 8'h22;
 3541480     rom[8'h95] = 8'h2A;
 3541480     rom[8'h96] = 8'h90;
 3541480     rom[8'h97] = 8'h88;
 3541480     rom[8'h98] = 8'h46;
 3541480     rom[8'h99] = 8'hEE;
 3541480     rom[8'h9A] = 8'hB8;
 3541480     rom[8'h9B] = 8'h14;
 3541480     rom[8'h9C] = 8'hDE;
 3541480     rom[8'h9D] = 8'h5E;
 3541480     rom[8'h9E] = 8'h0B;
 3541480     rom[8'h9F] = 8'hDB;
 3541480     rom[8'hA0] = 8'hE0;
 3541480     rom[8'hA1] = 8'h32;
 3541480     rom[8'hA2] = 8'h3A;
 3541480     rom[8'hA3] = 8'h0A;
 3541480     rom[8'hA4] = 8'h49;
 3541480     rom[8'hA5] = 8'h06;
 3541480     rom[8'hA6] = 8'h24;
 3541480     rom[8'hA7] = 8'h5C;
 3541480     rom[8'hA8] = 8'hC2;
 3541480     rom[8'hA9] = 8'hD3;
 3541480     rom[8'hAA] = 8'hAC;
 3541480     rom[8'hAB] = 8'h62;
 3541480     rom[8'hAC] = 8'h91;
 3541480     rom[8'hAD] = 8'h95;
 3541480     rom[8'hAE] = 8'hE4;
 3541480     rom[8'hAF] = 8'h79;
 3541480     rom[8'hB0] = 8'hE7;
 3541480     rom[8'hB1] = 8'hC8;
 3541480     rom[8'hB2] = 8'h37;
 3541480     rom[8'hB3] = 8'h6D;
 3541480     rom[8'hB4] = 8'h8D;
 3541480     rom[8'hB5] = 8'hD5;
 3541480     rom[8'hB6] = 8'h4E;
 3541480     rom[8'hB7] = 8'hA9;
 3541480     rom[8'hB8] = 8'h6C;
 3541480     rom[8'hB9] = 8'h56;
 3541480     rom[8'hBA] = 8'hF4;
 3541480     rom[8'hBB] = 8'hEA;
 3541480     rom[8'hBC] = 8'h65;
 3541480     rom[8'hBD] = 8'h7A;
 3541480     rom[8'hBE] = 8'hAE;
 3541480     rom[8'hBF] = 8'h08;
 3541480     rom[8'hC0] = 8'hBA;
 3541480     rom[8'hC1] = 8'h78;
 3541480     rom[8'hC2] = 8'h25;
 3541480     rom[8'hC3] = 8'h2E;
 3541480     rom[8'hC4] = 8'h1C;
 3541480     rom[8'hC5] = 8'hA6;
 3541480     rom[8'hC6] = 8'hB4;
 3541480     rom[8'hC7] = 8'hC6;
 3541480     rom[8'hC8] = 8'hE8;
 3541480     rom[8'hC9] = 8'hDD;
 3541480     rom[8'hCA] = 8'h74;
 3541480     rom[8'hCB] = 8'h1F;
 3541480     rom[8'hCC] = 8'h4B;
 3541480     rom[8'hCD] = 8'hBD;
 3541480     rom[8'hCE] = 8'h8B;
 3541480     rom[8'hCF] = 8'h8A;
 3541480     rom[8'hD0] = 8'h70;
 3541480     rom[8'hD1] = 8'h3E;
 3541480     rom[8'hD2] = 8'hB5;
 3541480     rom[8'hD3] = 8'h66;
 3541480     rom[8'hD4] = 8'h48;
 3541480     rom[8'hD5] = 8'h03;
 3541480     rom[8'hD6] = 8'hF6;
 3541480     rom[8'hD7] = 8'h0E;
 3541480     rom[8'hD8] = 8'h61;
 3541480     rom[8'hD9] = 8'h35;
 3541480     rom[8'hDA] = 8'h57;
 3541480     rom[8'hDB] = 8'hB9;
 3541480     rom[8'hDC] = 8'h86;
 3541480     rom[8'hDD] = 8'hC1;
 3541480     rom[8'hDE] = 8'h1D;
 3541480     rom[8'hDF] = 8'h9E;
 3541480     rom[8'hE0] = 8'hE1;
 3541480     rom[8'hE1] = 8'hF8;
 3541480     rom[8'hE2] = 8'h98;
 3541480     rom[8'hE3] = 8'h11;
 3541480     rom[8'hE4] = 8'h69;
 3541480     rom[8'hE5] = 8'hD9;
 3541480     rom[8'hE6] = 8'h8E;
 3541480     rom[8'hE7] = 8'h94;
 3541480     rom[8'hE8] = 8'h9B;
 3541480     rom[8'hE9] = 8'h1E;
 3541480     rom[8'hEA] = 8'h87;
 3541480     rom[8'hEB] = 8'hE9;
 3541480     rom[8'hEC] = 8'hCE;
 3541480     rom[8'hED] = 8'h55;
 3541480     rom[8'hEE] = 8'h28;
 3541480     rom[8'hEF] = 8'hDF;
 3541480     rom[8'hF0] = 8'h8C;
 3541480     rom[8'hF1] = 8'hA1;
 3541480     rom[8'hF2] = 8'h89;
 3541480     rom[8'hF3] = 8'h0D;
 3541480     rom[8'hF4] = 8'hBF;
 3541480     rom[8'hF5] = 8'hE6;
 3541480     rom[8'hF6] = 8'h42;
 3541480     rom[8'hF7] = 8'h68;
 3541480     rom[8'hF8] = 8'h41;
 3541480     rom[8'hF9] = 8'h99;
 3541480     rom[8'hFA] = 8'h2D;
 3541480     rom[8'hFB] = 8'h0F;
 3541480     rom[8'hFC] = 8'hB0;
 3541480     rom[8'hFD] = 8'h54;
 3541480     rom[8'hFE] = 8'hBB;
 3541480     rom[8'hFF] = 8'h16;
 3541480     return rom[v];
          endfunction
        
 754256   function automatic logic [7:0] sbox_inv(input logic [7:0] v);
 754256     logic [7:0] rom [0:255];
 754256     rom[8'h00] = 8'h52;
 754256     rom[8'h01] = 8'h09;
 754256     rom[8'h02] = 8'h6A;
 754256     rom[8'h03] = 8'hD5;
 754256     rom[8'h04] = 8'h30;
 754256     rom[8'h05] = 8'h36;
 754256     rom[8'h06] = 8'hA5;
 754256     rom[8'h07] = 8'h38;
 754256     rom[8'h08] = 8'hBF;
 754256     rom[8'h09] = 8'h40;
 754256     rom[8'h0A] = 8'hA3;
 754256     rom[8'h0B] = 8'h9E;
 754256     rom[8'h0C] = 8'h81;
 754256     rom[8'h0D] = 8'hF3;
 754256     rom[8'h0E] = 8'hD7;
 754256     rom[8'h0F] = 8'hFB;
 754256     rom[8'h10] = 8'h7C;
 754256     rom[8'h11] = 8'hE3;
 754256     rom[8'h12] = 8'h39;
 754256     rom[8'h13] = 8'h82;
 754256     rom[8'h14] = 8'h9B;
 754256     rom[8'h15] = 8'h2F;
 754256     rom[8'h16] = 8'hFF;
 754256     rom[8'h17] = 8'h87;
 754256     rom[8'h18] = 8'h34;
 754256     rom[8'h19] = 8'h8E;
 754256     rom[8'h1A] = 8'h43;
 754256     rom[8'h1B] = 8'h44;
 754256     rom[8'h1C] = 8'hC4;
 754256     rom[8'h1D] = 8'hDE;
 754256     rom[8'h1E] = 8'hE9;
 754256     rom[8'h1F] = 8'hCB;
 754256     rom[8'h20] = 8'h54;
 754256     rom[8'h21] = 8'h7B;
 754256     rom[8'h22] = 8'h94;
 754256     rom[8'h23] = 8'h32;
 754256     rom[8'h24] = 8'hA6;
 754256     rom[8'h25] = 8'hC2;
 754256     rom[8'h26] = 8'h23;
 754256     rom[8'h27] = 8'h3D;
 754256     rom[8'h28] = 8'hEE;
 754256     rom[8'h29] = 8'h4C;
 754256     rom[8'h2A] = 8'h95;
 754256     rom[8'h2B] = 8'h0B;
 754256     rom[8'h2C] = 8'h42;
 754256     rom[8'h2D] = 8'hFA;
 754256     rom[8'h2E] = 8'hC3;
 754256     rom[8'h2F] = 8'h4E;
 754256     rom[8'h30] = 8'h08;
 754256     rom[8'h31] = 8'h2E;
 754256     rom[8'h32] = 8'hA1;
 754256     rom[8'h33] = 8'h66;
 754256     rom[8'h34] = 8'h28;
 754256     rom[8'h35] = 8'hD9;
 754256     rom[8'h36] = 8'h24;
 754256     rom[8'h37] = 8'hB2;
 754256     rom[8'h38] = 8'h76;
 754256     rom[8'h39] = 8'h5B;
 754256     rom[8'h3A] = 8'hA2;
 754256     rom[8'h3B] = 8'h49;
 754256     rom[8'h3C] = 8'h6D;
 754256     rom[8'h3D] = 8'h8B;
 754256     rom[8'h3E] = 8'hD1;
 754256     rom[8'h3F] = 8'h25;
 754256     rom[8'h40] = 8'h72;
 754256     rom[8'h41] = 8'hF8;
 754256     rom[8'h42] = 8'hF6;
 754256     rom[8'h43] = 8'h64;
 754256     rom[8'h44] = 8'h86;
 754256     rom[8'h45] = 8'h68;
 754256     rom[8'h46] = 8'h98;
 754256     rom[8'h47] = 8'h16;
 754256     rom[8'h48] = 8'hD4;
 754256     rom[8'h49] = 8'hA4;
 754256     rom[8'h4A] = 8'h5C;
 754256     rom[8'h4B] = 8'hCC;
 754256     rom[8'h4C] = 8'h5D;
 754256     rom[8'h4D] = 8'h65;
 754256     rom[8'h4E] = 8'hB6;
 754256     rom[8'h4F] = 8'h92;
 754256     rom[8'h50] = 8'h6C;
 754256     rom[8'h51] = 8'h70;
 754256     rom[8'h52] = 8'h48;
 754256     rom[8'h53] = 8'h50;
 754256     rom[8'h54] = 8'hFD;
 754256     rom[8'h55] = 8'hED;
 754256     rom[8'h56] = 8'hB9;
 754256     rom[8'h57] = 8'hDA;
 754256     rom[8'h58] = 8'h5E;
 754256     rom[8'h59] = 8'h15;
 754256     rom[8'h5A] = 8'h46;
 754256     rom[8'h5B] = 8'h57;
 754256     rom[8'h5C] = 8'hA7;
 754256     rom[8'h5D] = 8'h8D;
 754256     rom[8'h5E] = 8'h9D;
 754256     rom[8'h5F] = 8'h84;
 754256     rom[8'h60] = 8'h90;
 754256     rom[8'h61] = 8'hD8;
 754256     rom[8'h62] = 8'hAB;
 754256     rom[8'h63] = 8'h00;
 754256     rom[8'h64] = 8'h8C;
 754256     rom[8'h65] = 8'hBC;
 754256     rom[8'h66] = 8'hD3;
 754256     rom[8'h67] = 8'h0A;
 754256     rom[8'h68] = 8'hF7;
 754256     rom[8'h69] = 8'hE4;
 754256     rom[8'h6A] = 8'h58;
 754256     rom[8'h6B] = 8'h05;
 754256     rom[8'h6C] = 8'hB8;
 754256     rom[8'h6D] = 8'hB3;
 754256     rom[8'h6E] = 8'h45;
 754256     rom[8'h6F] = 8'h06;
 754256     rom[8'h70] = 8'hD0;
 754256     rom[8'h71] = 8'h2C;
 754256     rom[8'h72] = 8'h1E;
 754256     rom[8'h73] = 8'h8F;
 754256     rom[8'h74] = 8'hCA;
 754256     rom[8'h75] = 8'h3F;
 754256     rom[8'h76] = 8'h0F;
 754256     rom[8'h77] = 8'h02;
 754256     rom[8'h78] = 8'hC1;
 754256     rom[8'h79] = 8'hAF;
 754256     rom[8'h7A] = 8'hBD;
 754256     rom[8'h7B] = 8'h03;
 754256     rom[8'h7C] = 8'h01;
 754256     rom[8'h7D] = 8'h13;
 754256     rom[8'h7E] = 8'h8A;
 754256     rom[8'h7F] = 8'h6B;
 754256     rom[8'h80] = 8'h3A;
 754256     rom[8'h81] = 8'h91;
 754256     rom[8'h82] = 8'h11;
 754256     rom[8'h83] = 8'h41;
 754256     rom[8'h84] = 8'h4F;
 754256     rom[8'h85] = 8'h67;
 754256     rom[8'h86] = 8'hDC;
 754256     rom[8'h87] = 8'hEA;
 754256     rom[8'h88] = 8'h97;
 754256     rom[8'h89] = 8'hF2;
 754256     rom[8'h8A] = 8'hCF;
 754256     rom[8'h8B] = 8'hCE;
 754256     rom[8'h8C] = 8'hF0;
 754256     rom[8'h8D] = 8'hB4;
 754256     rom[8'h8E] = 8'hE6;
 754256     rom[8'h8F] = 8'h73;
 754256     rom[8'h90] = 8'h96;
 754256     rom[8'h91] = 8'hAC;
 754256     rom[8'h92] = 8'h74;
 754256     rom[8'h93] = 8'h22;
 754256     rom[8'h94] = 8'hE7;
 754256     rom[8'h95] = 8'hAD;
 754256     rom[8'h96] = 8'h35;
 754256     rom[8'h97] = 8'h85;
 754256     rom[8'h98] = 8'hE2;
 754256     rom[8'h99] = 8'hF9;
 754256     rom[8'h9A] = 8'h37;
 754256     rom[8'h9B] = 8'hE8;
 754256     rom[8'h9C] = 8'h1C;
 754256     rom[8'h9D] = 8'h75;
 754256     rom[8'h9E] = 8'hDF;
 754256     rom[8'h9F] = 8'h6E;
 754256     rom[8'hA0] = 8'h47;
 754256     rom[8'hA1] = 8'hF1;
 754256     rom[8'hA2] = 8'h1A;
 754256     rom[8'hA3] = 8'h71;
 754256     rom[8'hA4] = 8'h1D;
 754256     rom[8'hA5] = 8'h29;
 754256     rom[8'hA6] = 8'hC5;
 754256     rom[8'hA7] = 8'h89;
 754256     rom[8'hA8] = 8'h6F;
 754256     rom[8'hA9] = 8'hB7;
 754256     rom[8'hAA] = 8'h62;
 754256     rom[8'hAB] = 8'h0E;
 754256     rom[8'hAC] = 8'hAA;
 754256     rom[8'hAD] = 8'h18;
 754256     rom[8'hAE] = 8'hBE;
 754256     rom[8'hAF] = 8'h1B;
 754256     rom[8'hB0] = 8'hFC;
 754256     rom[8'hB1] = 8'h56;
 754256     rom[8'hB2] = 8'h3E;
 754256     rom[8'hB3] = 8'h4B;
 754256     rom[8'hB4] = 8'hC6;
 754256     rom[8'hB5] = 8'hD2;
 754256     rom[8'hB6] = 8'h79;
 754256     rom[8'hB7] = 8'h20;
 754256     rom[8'hB8] = 8'h9A;
 754256     rom[8'hB9] = 8'hDB;
 754256     rom[8'hBA] = 8'hC0;
 754256     rom[8'hBB] = 8'hFE;
 754256     rom[8'hBC] = 8'h78;
 754256     rom[8'hBD] = 8'hCD;
 754256     rom[8'hBE] = 8'h5A;
 754256     rom[8'hBF] = 8'hF4;
 754256     rom[8'hC0] = 8'h1F;
 754256     rom[8'hC1] = 8'hDD;
 754256     rom[8'hC2] = 8'hA8;
 754256     rom[8'hC3] = 8'h33;
 754256     rom[8'hC4] = 8'h88;
 754256     rom[8'hC5] = 8'h07;
 754256     rom[8'hC6] = 8'hC7;
 754256     rom[8'hC7] = 8'h31;
 754256     rom[8'hC8] = 8'hB1;
 754256     rom[8'hC9] = 8'h12;
 754256     rom[8'hCA] = 8'h10;
 754256     rom[8'hCB] = 8'h59;
 754256     rom[8'hCC] = 8'h27;
 754256     rom[8'hCD] = 8'h80;
 754256     rom[8'hCE] = 8'hEC;
 754256     rom[8'hCF] = 8'h5F;
 754256     rom[8'hD0] = 8'h60;
 754256     rom[8'hD1] = 8'h51;
 754256     rom[8'hD2] = 8'h7F;
 754256     rom[8'hD3] = 8'hA9;
 754256     rom[8'hD4] = 8'h19;
 754256     rom[8'hD5] = 8'hB5;
 754256     rom[8'hD6] = 8'h4A;
 754256     rom[8'hD7] = 8'h0D;
 754256     rom[8'hD8] = 8'h2D;
 754256     rom[8'hD9] = 8'hE5;
 754256     rom[8'hDA] = 8'h7A;
 754256     rom[8'hDB] = 8'h9F;
 754256     rom[8'hDC] = 8'h93;
 754256     rom[8'hDD] = 8'hC9;
 754256     rom[8'hDE] = 8'h9C;
 754256     rom[8'hDF] = 8'hEF;
 754256     rom[8'hE0] = 8'hA0;
 754256     rom[8'hE1] = 8'hE0;
 754256     rom[8'hE2] = 8'h3B;
 754256     rom[8'hE3] = 8'h4D;
 754256     rom[8'hE4] = 8'hAE;
 754256     rom[8'hE5] = 8'h2A;
 754256     rom[8'hE6] = 8'hF5;
 754256     rom[8'hE7] = 8'hB0;
 754256     rom[8'hE8] = 8'hC8;
 754256     rom[8'hE9] = 8'hEB;
 754256     rom[8'hEA] = 8'hBB;
 754256     rom[8'hEB] = 8'h3C;
 754256     rom[8'hEC] = 8'h83;
 754256     rom[8'hED] = 8'h53;
 754256     rom[8'hEE] = 8'h99;
 754256     rom[8'hEF] = 8'h61;
 754256     rom[8'hF0] = 8'h17;
 754256     rom[8'hF1] = 8'h2B;
 754256     rom[8'hF2] = 8'h04;
 754256     rom[8'hF3] = 8'h7E;
 754256     rom[8'hF4] = 8'hBA;
 754256     rom[8'hF5] = 8'h77;
 754256     rom[8'hF6] = 8'hD6;
 754256     rom[8'hF7] = 8'h26;
 754256     rom[8'hF8] = 8'hE1;
 754256     rom[8'hF9] = 8'h69;
 754256     rom[8'hFA] = 8'h14;
 754256     rom[8'hFB] = 8'h63;
 754256     rom[8'hFC] = 8'h55;
 754256     rom[8'hFD] = 8'h21;
 754256     rom[8'hFE] = 8'h0C;
 754256     rom[8'hFF] = 8'h7D;
 754256     return rom[v];
          endfunction
        
 2640784   function automatic logic [7:0] xtime(input logic [7:0] b);
 2640784     return {b[6], b[5], b[4], b[3]^b[7], b[2]^b[7], b[1], b[0]^b[7], b[7]};
          endfunction
        
 127200   function automatic logic [7:0] xtime4(input logic [7:0] b);
 127200     return xtime(xtime(b));
          endfunction
        
 004590   function automatic logic [31:0] sub_word(input logic [31:0] w);
 004590     return {sbox_fwd(w[31:24]), sbox_fwd(w[23:16]), sbox_fwd(w[15:8]), sbox_fwd(w[7:0])};
          endfunction
        
 004590   function automatic logic [31:0] rot_word(input logic [31:0] w);
 004590     return {w[23:16], w[15:8], w[7:0], w[31:24]};
          endfunction
        
 004590   function automatic logic [7:0] get_rcon(input logic [3:0] idx);
 004590     logic [7:0] rom [0:15];
 004590     rom[0] = 8'h01; rom[1] = 8'h02; rom[2] = 8'h04; rom[3] = 8'h08;
 004590     rom[4] = 8'h10; rom[5] = 8'h20; rom[6] = 8'h40; rom[7] = 8'h80;
 004590     rom[8] = 8'h1b; rom[9] = 8'h36; rom[10] = 8'h00; rom[11] = 8'h00;
 004590     rom[12] = 8'h00; rom[13] = 8'h00; rom[14] = 8'h00; rom[15] = 8'h00;
 004590     return rom[idx];
          endfunction
        
        
 220195   function automatic logic [127:0] sub_bytes_fwd(input logic [127:0] s);
 220195     logic [127:0] r;
 220195     r[  7:  0] = sbox_fwd(s[  7:  0]); r[ 15:  8] = sbox_fwd(s[ 15:  8]);
 220195     r[ 23: 16] = sbox_fwd(s[ 23: 16]); r[ 31: 24] = sbox_fwd(s[ 31: 24]);
 220195     r[ 39: 32] = sbox_fwd(s[ 39: 32]); r[ 47: 40] = sbox_fwd(s[ 47: 40]);
 220195     r[ 55: 48] = sbox_fwd(s[ 55: 48]); r[ 63: 56] = sbox_fwd(s[ 63: 56]);
 220195     r[ 71: 64] = sbox_fwd(s[ 71: 64]); r[ 79: 72] = sbox_fwd(s[ 79: 72]);
 220195     r[ 87: 80] = sbox_fwd(s[ 87: 80]); r[ 95: 88] = sbox_fwd(s[ 95: 88]);
 220195     r[103: 96] = sbox_fwd(s[103: 96]); r[111:104] = sbox_fwd(s[111:104]);
 220195     r[119:112] = sbox_fwd(s[119:112]); r[127:120] = sbox_fwd(s[127:120]);
 220195     return r;
          endfunction
        
 047141   function automatic logic [127:0] sub_bytes_inv(input logic [127:0] s);
 047141     logic [127:0] r;
 047141     r[  7:  0] = sbox_inv(s[  7:  0]); r[ 15:  8] = sbox_inv(s[ 15:  8]);
 047141     r[ 23: 16] = sbox_inv(s[ 23: 16]); r[ 31: 24] = sbox_inv(s[ 31: 24]);
 047141     r[ 39: 32] = sbox_inv(s[ 39: 32]); r[ 47: 40] = sbox_inv(s[ 47: 40]);
 047141     r[ 55: 48] = sbox_inv(s[ 55: 48]); r[ 63: 56] = sbox_inv(s[ 63: 56]);
 047141     r[ 71: 64] = sbox_inv(s[ 71: 64]); r[ 79: 72] = sbox_inv(s[ 79: 72]);
 047141     r[ 87: 80] = sbox_inv(s[ 87: 80]); r[ 95: 88] = sbox_inv(s[ 95: 88]);
 047141     r[103: 96] = sbox_inv(s[103: 96]); r[111:104] = sbox_inv(s[111:104]);
 047141     r[119:112] = sbox_inv(s[119:112]); r[127:120] = sbox_inv(s[127:120]);
 047141     return r;
          endfunction
        
 220195   function automatic logic [127:0] shift_rows_fwd(input logic [127:0] s);
 220195     logic [127:0] r;
 220195     r[ 31: 24] = s[ 31: 24]; r[ 63: 56] = s[ 63: 56];
 220195     r[ 95: 88] = s[ 95: 88]; r[127:120] = s[127:120];
 220195     r[ 23: 16] = s[ 55: 48]; r[ 55: 48] = s[ 87: 80];
 220195     r[ 87: 80] = s[119:112]; r[119:112] = s[ 23: 16];
 220195     r[ 15:  8] = s[ 79: 72]; r[ 47: 40] = s[111:104];
 220195     r[ 79: 72] = s[ 15:  8]; r[111:104] = s[ 47: 40];
 220195     r[  7:  0] = s[103: 96]; r[ 39: 32] = s[  7:  0];
 220195     r[ 71: 64] = s[ 39: 32]; r[103: 96] = s[ 71: 64];
 220195     return r;
          endfunction
        
 047141   function automatic logic [127:0] shift_rows_inv(input logic [127:0] s);
 047141     logic [127:0] r;
 047141     r[ 31: 24] = s[ 31: 24]; r[ 63: 56] = s[ 63: 56];
 047141     r[ 95: 88] = s[ 95: 88]; r[127:120] = s[127:120];
 047141     r[ 23: 16] = s[119:112]; r[ 55: 48] = s[ 23: 16];
 047141     r[ 87: 80] = s[ 55: 48]; r[119:112] = s[ 87: 80];
 047141     r[ 15:  8] = s[ 79: 72]; r[ 47: 40] = s[111:104];
 047141     r[ 79: 72] = s[ 15:  8]; r[111:104] = s[ 47: 40];
 047141     r[  7:  0] = s[ 39: 32]; r[ 39: 32] = s[ 71: 64];
 047141     r[ 71: 64] = s[103: 96]; r[103: 96] = s[  7:  0];
 047141     return r;
          endfunction
        
 517096   function automatic logic [31:0] mix_single_column_fwd(input logic [31:0] din);
 517096     logic [7:0] d0, d1, d2, d3;
 517096     logic [7:0] x0, x1, x2, x3;
 517096     logic [7:0] xm0, xm1, xm2, xm3;
 517096     logic [7:0] o0, o1, o2, o3;
 517096     d0 = din[31:24]; d1 = din[23:16]; d2 = din[15:8]; d3 = din[7:0];
 517096     x0 = d0 ^ d3; x1 = d3 ^ d2; x2 = d2 ^ d1; x3 = d1 ^ d0;
 517096     xm0 = xtime(x0); xm1 = xtime(x1); xm2 = xtime(x2); xm3 = xtime(x3);
 517096     o0 = d1 ^ xm3 ^ x1; // 2*d0 ^ 3*d1 ^ d2 ^ d3
 517096     o1 = d0 ^ xm2 ^ x1; // d0 ^ 2*d1 ^ 3*d2 ^ d3
 517096     o2 = d3 ^ xm1 ^ x3; // d0 ^ d1 ^ 2*d2 ^ 3*d3
 517096     o3 = d2 ^ xm0 ^ x3; // 3*d0 ^ d1 ^ d2 ^ 2*d3
 517096     return {o0, o1, o2, o3};
          endfunction
        
 063600   function automatic logic [31:0] mix_single_column_inv(input logic [31:0] din);
 063600     logic [7:0] d0, d1, d2, d3;
 063600     logic [7:0] x0, x1, x2, x3;
 063600     logic [7:0] xm0, xm1, xm2, xm3;
 063600     logic [7:0] yp0, yp1, y0, y1, y2p, y2, z0, z1;
 063600     logic [7:0] o0, o1, o2, o3;
 063600     d0 = din[31:24]; d1 = din[23:16]; d2 = din[15:8]; d3 = din[7:0];
 063600     x0 = d0 ^ d3; x1 = d3 ^ d2; x2 = d2 ^ d1; x3 = d1 ^ d0;
 063600     xm0 = xtime(x0); xm1 = xtime(x1); xm2 = xtime(x2); xm3 = xtime(x3);
 063600     yp0 = d3 ^ d1; yp1 = d2 ^ d0;
 063600     y0 = xtime4(yp0); y1 = xtime4(yp1);
 063600     y2p = y0 ^ y1; y2 = xtime(y2p);
 063600     z0 = y2 ^ y0; z1 = y2 ^ y1;
 063600     o0 = d1 ^ xm3 ^ x1 ^ z1;
 063600     o1 = d0 ^ xm2 ^ x1 ^ z0;
 063600     o2 = d3 ^ xm1 ^ x3 ^ z1;
 063600     o3 = d2 ^ xm0 ^ x3 ^ z0;
 063600     return {o0, o1, o2, o3};
          endfunction
        
 129274   function automatic logic [127:0] mix_columns_fwd(input logic [127:0] s);
 129274     return {mix_single_column_fwd(s[127:96]), mix_single_column_fwd(s[95:64]),
 129274             mix_single_column_fwd(s[63:32]),  mix_single_column_fwd(s[31:0])};
          endfunction
        
 015900   function automatic logic [127:0] mix_columns_inv(input logic [127:0] s);
 015900     return {mix_single_column_inv(s[127:96]), mix_single_column_inv(s[95:64]),
 015900             mix_single_column_inv(s[63:32]),  mix_single_column_inv(s[31:0])};
          endfunction
        
          typedef enum logic [2:0] {
            FSM_IDLE    = 3'd0,
            FSM_KEY_EXP = 3'd1,
            FSM_INIT    = 3'd2,
            FSM_ROUND   = 3'd3,
            FSM_DONE    = 3'd4
          } fsm_state_e;
        
 000918   fsm_state_e fsm_q;
        
~000038   logic [31:0] key_reg     [4];
 000041   logic [31:0] iv_reg      [4];
 000068   logic [31:0] data_in_reg [4];
 000137   logic [31:0] data_out_reg[4];
        
 000013   logic        ctrl_mode_q;
 000022   logic        ctrl_op_q;
        
 000460   logic        trigger_start;
%000002   logic        trigger_key_clear;
%000002   logic        trigger_dout_clear;
        
 000458   logic        output_valid_q;
 000460   logic        input_ready_q;
        
 000035   logic        intr_state_q;
%000004   logic        intr_enable_q;
        
          logic [127:0] round_key   [11]; // 11 round keys stored as 128-bit
 002295   logic [3:0]   key_exp_ctr_q;
 000459   logic         key_exp_done_q;
 001810   logic [31:0]  ke_last_w   [4];  // last 4 words of key expansion
        
 002294   logic [3:0]  round_ctr_q;
        
 005286   logic [127:0] state_q;
 005687   logic [127:0] state_nxt;
        
~000114   logic [127:0] latched_key;
 000226   logic [127:0] latched_data;
~000046   logic [127:0] latched_iv;
        
 004891   logic         tl_wr_en;
 008415   logic         tl_rd_en;
~009375   logic [7:0]   tl_addr;
 001881   logic [31:0]  tl_wdata;
 001400   logic [31:0]  tl_rdata;
 013306   logic         tl_rvalid;
 000015   logic         tl_err;
%000007   logic [7:0]   tl_source_q;
 008415   logic         rd_pending_q;
        
 000458   logic        round_finishing;
 001477   logic [31:0] data_out_next [4];
 000458   logic        data_out_we;
        
 000460   logic        status_idle;
 000458   logic        status_output_valid;
 000460   logic        status_input_ready;
        
 006123   logic [127:0] current_rk;
        
          wire _unused_mask = &{1'b0, tl_a_mask_i, tl_a_size_i, tl_d_ready_i};
        
          assign tl_a_ready_o = 1'b1;
        
 220474   always_comb begin
 220474     tl_wr_en = tl_a_valid_i & (tl_a_opcode_i == 3'd0);
 220474     tl_rd_en = tl_a_valid_i & (tl_a_opcode_i == 3'd4);
 220474     tl_addr  = tl_a_address_i[7:0];
 220474     tl_wdata = tl_a_data_i;
          end
        
 046862   always_ff @(posedge clk_i or negedge rst_ni) begin
 046545     if (!rst_ni) begin
 000317       tl_rvalid    <= 1'b0;
 000317       tl_rdata     <= 32'h0;
 000317       tl_err       <= 1'b0;
 000317       tl_source_q  <= 8'h0;
 000317       rd_pending_q <= 1'b0;
 046545     end else begin
 046545       tl_rvalid    <= tl_a_valid_i;
 046545       tl_source_q  <= tl_a_source_i;
 046545       tl_err       <= 1'b0;
 046545       rd_pending_q <= tl_rd_en;
 038130       if (tl_rd_en) begin
 008415         case (tl_addr)
 003223           8'h00, 8'h04, 8'h08, 8'h0c: tl_rdata <= 32'h0;
%000006           8'h10: tl_rdata <= iv_reg[0];
%000006           8'h14: tl_rdata <= iv_reg[1];
%000006           8'h18: tl_rdata <= iv_reg[2];
%000006           8'h1c: tl_rdata <= iv_reg[3];
%000008           8'h20, 8'h24, 8'h28, 8'h2c: tl_rdata <= 32'h0;
 000477           8'h30: tl_rdata <= data_out_reg[0];
 000477           8'h34: tl_rdata <= data_out_reg[1];
 000477           8'h38: tl_rdata <= data_out_reg[2];
 000477           8'h3c: tl_rdata <= data_out_reg[3];
%000009           8'h40: tl_rdata <= {30'h0, ctrl_op_q, ctrl_mode_q};
%000003           8'h44: tl_rdata <= 32'h0;
 003207           8'h48: tl_rdata <= {29'h0, status_input_ready, status_output_valid, status_idle};
 000012           8'h4c: tl_rdata <= {31'h0, intr_state_q};
%000004           8'h50: tl_rdata <= {31'h0, intr_enable_q};
%000002           8'h54: tl_rdata <= 32'h0;
 000015           default: begin
 000015             tl_rdata <= 32'h0;
 000015             tl_err   <= 1'b1;
                  end
                endcase
 038130       end else begin
 038130         tl_rdata <= 32'h0;
              end
            end
          end
        
          assign tl_d_valid_o  = tl_rvalid;
 216846   assign tl_d_opcode_o = rd_pending_q ? 3'd1 : 3'd0;
          assign tl_d_data_o   = tl_rdata;
          assign tl_d_source_o = tl_source_q;
          assign tl_d_error_o  = tl_err;
        
 046862   always_ff @(posedge clk_i or negedge rst_ni) begin
 046545     if (!rst_ni) begin
 000317       trigger_start      <= 1'b0;
 000317       trigger_key_clear  <= 1'b0;
 000317       trigger_dout_clear <= 1'b0;
 046545     end else begin
 046545       trigger_start      <= 1'b0;
 046545       trigger_key_clear  <= 1'b0;
 046545       trigger_dout_clear <= 1'b0;
 046083       if (tl_wr_en && (tl_addr == 8'h44)) begin
 000462         trigger_start      <= tl_wdata[0];
 000462         trigger_key_clear  <= tl_wdata[1];
 000462         trigger_dout_clear <= tl_wdata[2];
              end
            end
          end
        
 046862   always_ff @(posedge clk_i or negedge rst_ni) begin
 046545     if (!rst_ni) begin
 000317       key_reg[0] <= 32'h0; key_reg[1] <= 32'h0; key_reg[2] <= 32'h0; key_reg[3] <= 32'h0;
 000317       iv_reg[0]  <= 32'h0; iv_reg[1]  <= 32'h0; iv_reg[2]  <= 32'h0; iv_reg[3]  <= 32'h0;
 000317       data_in_reg[0] <= 32'h0; data_in_reg[1] <= 32'h0;
 000317       data_in_reg[2] <= 32'h0; data_in_reg[3] <= 32'h0;
 000317       ctrl_mode_q <= 1'b0;
 000317       ctrl_op_q   <= 1'b0;
 046545     end else begin
%000002       if (trigger_key_clear) begin
%000002         key_reg[0] <= 32'h0; key_reg[1] <= 32'h0; key_reg[2] <= 32'h0; key_reg[3] <= 32'h0;
%000002         iv_reg[0]  <= 32'h0; iv_reg[1]  <= 32'h0; iv_reg[2]  <= 32'h0; iv_reg[3]  <= 32'h0;
%000002         data_in_reg[0] <= 32'h0; data_in_reg[1] <= 32'h0;
%000002         data_in_reg[2] <= 32'h0; data_in_reg[3] <= 32'h0;
 046085       end else if (round_finishing && ctrl_mode_q && !ctrl_op_q) begin
 000026         iv_reg[0] <= data_out_next[0]; iv_reg[1] <= data_out_next[1];
 000026         iv_reg[2] <= data_out_next[2]; iv_reg[3] <= data_out_next[3];
 046085       end else if (round_finishing && ctrl_mode_q && ctrl_op_q) begin
 000022         iv_reg[0] <= latched_data[31:0];   iv_reg[1] <= latched_data[63:32];
 000022         iv_reg[2] <= latched_data[95:64];  iv_reg[3] <= latched_data[127:96];
 041604       end else if (tl_wr_en) begin
 004891         case (tl_addr)
 000457           8'h00: key_reg[0] <= tl_wdata;
 000478           8'h04: key_reg[1] <= tl_wdata;
 000453           8'h08: key_reg[2] <= tl_wdata;
 000452           8'h0c: key_reg[3] <= tl_wdata;
 000047           8'h10: iv_reg[0]  <= tl_wdata;
 000047           8'h14: iv_reg[1]  <= tl_wdata;
 000047           8'h18: iv_reg[2]  <= tl_wdata;
 000047           8'h1c: iv_reg[3]  <= tl_wdata;
 000477           8'h20: data_in_reg[0] <= tl_wdata;
 000477           8'h24: data_in_reg[1] <= tl_wdata;
 000477           8'h28: data_in_reg[2] <= tl_wdata;
 000477           8'h2c: data_in_reg[3] <= tl_wdata;
 000462           8'h40: begin
 000462             ctrl_mode_q <= tl_wdata[0];
 000462             ctrl_op_q   <= tl_wdata[1];
                  end
 000493           default: ;
                endcase
              end
            end
          end
        
 046862   always_ff @(posedge clk_i or negedge rst_ni) begin
 046545     if (!rst_ni) begin
 000317       intr_state_q  <= 1'b0;
 000317       intr_enable_q <= 1'b0;
 046545     end else begin
 046087       if (round_finishing)
 000458         intr_state_q <= 1'b1;
~046539       if (tl_wr_en && (tl_addr == 8'h4c) && tl_wdata[0])
%000006         intr_state_q <= 1'b0;
~046539       if (tl_wr_en && (tl_addr == 8'h50))
%000006         intr_enable_q <= tl_wdata[0];
~046540       if (tl_wr_en && (tl_addr == 8'h54) && tl_wdata[0])
%000005         intr_state_q <= 1'b1;
            end
          end
        
          assign intr_o  = intr_state_q & intr_enable_q;
          assign alert_o = 1'b0;
        
          assign status_idle         = (fsm_q == FSM_IDLE) || (fsm_q == FSM_DONE);
          assign status_output_valid = output_valid_q;
          assign status_input_ready  = input_ready_q;
        
 046862   always_ff @(posedge clk_i or negedge rst_ni) begin
 046545     if (!rst_ni) begin
 000317       latched_key  <= 128'h0;
 000317       latched_data <= 128'h0;
 000317       latched_iv   <= 128'h0;
 046086     end else if (trigger_start && (fsm_q == FSM_IDLE || fsm_q == FSM_DONE)) begin
 000459       latched_key  <= {key_reg[3], key_reg[2], key_reg[1], key_reg[0]};
 000459       latched_data <= {data_in_reg[3], data_in_reg[2], data_in_reg[1], data_in_reg[0]};
 000459       latched_iv   <= {iv_reg[3], iv_reg[2], iv_reg[1], iv_reg[0]};
            end
          end
        
 046862   always_ff @(posedge clk_i or negedge rst_ni) begin
 046545     if (!rst_ni) begin
 000317       round_key[0]  <= 128'h0; round_key[1]  <= 128'h0; round_key[2]  <= 128'h0;
 000317       round_key[3]  <= 128'h0; round_key[4]  <= 128'h0; round_key[5]  <= 128'h0;
 000317       round_key[6]  <= 128'h0; round_key[7]  <= 128'h0; round_key[8]  <= 128'h0;
 000317       round_key[9]  <= 128'h0; round_key[10] <= 128'h0;
 000317       key_exp_done_q <= 1'b0;
 000317       key_exp_ctr_q  <= 4'd0;
 000317       ke_last_w[0] <= 32'h0; ke_last_w[1] <= 32'h0;
 000317       ke_last_w[2] <= 32'h0; ke_last_w[3] <= 32'h0;
 046545     end else begin
 041496       if (fsm_q == FSM_KEY_EXP && !key_exp_done_q) begin
 004590         if (key_exp_ctr_q == 4'd0) begin
 000459           round_key[0] <= latched_key;
 000459           ke_last_w[0] <= latched_key[31:0];
 000459           ke_last_w[1] <= latched_key[63:32];
 000459           ke_last_w[2] <= latched_key[95:64];
 000459           ke_last_w[3] <= latched_key[127:96];
 000459           key_exp_ctr_q <= 4'd1;
 004590         end else begin : key_exp_step
 004590           logic [31:0] t, w0, w1, w2, w3;
 004590           t  = sub_word(rot_word(ke_last_w[3])) ^ {get_rcon(key_exp_ctr_q - 4'd1), 24'h0};
 004590           w0 = ke_last_w[0] ^ t;
 004590           w1 = ke_last_w[1] ^ w0;
 004590           w2 = ke_last_w[2] ^ w1;
 004590           w3 = ke_last_w[3] ^ w2;
 004590           case (key_exp_ctr_q)
 000459             4'd1:  round_key[1]  <= {w3, w2, w1, w0};
 000459             4'd2:  round_key[2]  <= {w3, w2, w1, w0};
 000459             4'd3:  round_key[3]  <= {w3, w2, w1, w0};
 000459             4'd4:  round_key[4]  <= {w3, w2, w1, w0};
 000459             4'd5:  round_key[5]  <= {w3, w2, w1, w0};
 000459             4'd6:  round_key[6]  <= {w3, w2, w1, w0};
 000459             4'd7:  round_key[7]  <= {w3, w2, w1, w0};
 000459             4'd8:  round_key[8]  <= {w3, w2, w1, w0};
 000459             4'd9:  round_key[9]  <= {w3, w2, w1, w0};
 000459             4'd10: round_key[10] <= {w3, w2, w1, w0};
%000000             default: ;
                  endcase
 004590           ke_last_w[0] <= w0;
 004590           ke_last_w[1] <= w1;
 004590           ke_last_w[2] <= w2;
 004590           ke_last_w[3] <= w3;
 004131           if (key_exp_ctr_q == 4'd10)
 000459             key_exp_done_q <= 1'b1;
                  else
 004131             key_exp_ctr_q <= key_exp_ctr_q + 4'd1;
                end
              end
 046086       if (trigger_start && (fsm_q == FSM_IDLE || fsm_q == FSM_DONE)) begin
 000459         key_exp_done_q <= 1'b0;
 000459         key_exp_ctr_q  <= 4'd0;
              end
            end
          end
        
 267336   always_comb begin
 267336     case (round_ctr_q)
 220195       4'd0:  current_rk = ctrl_op_q ? round_key[10] : round_key[0];
 220195       4'd1:  current_rk = ctrl_op_q ? round_key[9]  : round_key[1];
 220195       4'd2:  current_rk = ctrl_op_q ? round_key[8]  : round_key[2];
 220195       4'd3:  current_rk = ctrl_op_q ? round_key[7]  : round_key[3];
 220195       4'd4:  current_rk = ctrl_op_q ? round_key[6]  : round_key[4];
 220195       4'd5:  current_rk = ctrl_op_q ? round_key[5]  : round_key[5];
 220195       4'd6:  current_rk = ctrl_op_q ? round_key[4]  : round_key[6];
 220195       4'd7:  current_rk = ctrl_op_q ? round_key[3]  : round_key[7];
 220195       4'd8:  current_rk = ctrl_op_q ? round_key[2]  : round_key[8];
 220195       4'd9:  current_rk = ctrl_op_q ? round_key[1]  : round_key[9];
 220195       4'd10: current_rk = ctrl_op_q ? round_key[0]  : round_key[10];
%000000       default: current_rk = 128'h0;
            endcase
          end
        
 220195   function automatic logic [127:0] enc_round(input logic [127:0] s, input logic [127:0] rk, input logic last_round);
 220195     logic [127:0] after_sb, after_sr, after_mc;
 220195     after_sb = sub_bytes_fwd(s);
 220195     after_sr = shift_rows_fwd(after_sb);
%000000     if (last_round)
%000000       return after_sr ^ rk;
%000000     else begin
%000000       after_mc = mix_columns_fwd(after_sr);
%000000       return after_mc ^ rk;
            end
          endfunction
        
 047141   function automatic logic [127:0] dec_round(input logic [127:0] s, input logic [127:0] rk, input logic last_round);
 047141     logic [127:0] after_isr, after_isb, after_ark;
 047141     after_isr = shift_rows_inv(s);
 047141     after_isb = sub_bytes_inv(after_isr);
 047141     after_ark = after_isb ^ rk;
%000000     if (last_round)
%000000       return after_ark;
            else
%000000       return mix_columns_inv(after_ark);
          endfunction
        
 267336   always_comb begin
 220195     if (!ctrl_op_q)
 220195       state_nxt = enc_round(state_q, current_rk, (round_ctr_q == 4'd10));
            else
 047141       state_nxt = dec_round(state_q, current_rk, (round_ctr_q == 4'd10));
          end
        
          assign round_finishing = (fsm_q == FSM_ROUND) && (round_ctr_q == 4'd10);
        
 267336   always_comb begin
 267336     data_out_next[0] = state_nxt[31:0];
 267336     data_out_next[1] = state_nxt[63:32];
 267336     data_out_next[2] = state_nxt[95:64];
 267336     data_out_next[3] = state_nxt[127:96];
 257448     if (ctrl_op_q && ctrl_mode_q) begin
 009888       data_out_next[0] = state_nxt[31:0]   ^ latched_iv[31:0];
 009888       data_out_next[1] = state_nxt[63:32]  ^ latched_iv[63:32];
 009888       data_out_next[2] = state_nxt[95:64]  ^ latched_iv[95:64];
 009888       data_out_next[3] = state_nxt[127:96] ^ latched_iv[127:96];
            end
 267336     data_out_we = round_finishing;
          end
        
 046862   always_ff @(posedge clk_i or negedge rst_ni) begin
 046545     if (!rst_ni) begin
 000317       data_out_reg[0] <= 32'h0; data_out_reg[1] <= 32'h0;
 000317       data_out_reg[2] <= 32'h0; data_out_reg[3] <= 32'h0;
%000002     end else if (trigger_dout_clear) begin
%000002       data_out_reg[0] <= 32'h0; data_out_reg[1] <= 32'h0;
%000002       data_out_reg[2] <= 32'h0; data_out_reg[3] <= 32'h0;
 046085     end else if (data_out_we) begin
 000458       data_out_reg[0] <= data_out_next[0]; data_out_reg[1] <= data_out_next[1];
 000458       data_out_reg[2] <= data_out_next[2]; data_out_reg[3] <= data_out_next[3];
            end
          end
        
 046862   always_ff @(posedge clk_i or negedge rst_ni) begin
 046545     if (!rst_ni) begin
 000317       fsm_q          <= FSM_IDLE;
 000317       round_ctr_q    <= 4'd0;
 000317       output_valid_q <= 1'b0;
 000317       input_ready_q  <= 1'b1;
 000317       state_q        <= 128'h0;
 046545     end else begin
 046545       case (fsm_q)
 014985         FSM_IDLE: begin
 014953           if (trigger_start) begin
 000032             fsm_q          <= FSM_KEY_EXP;
 000032             output_valid_q <= 1'b0;
 000032             input_ready_q  <= 1'b0;
 000032             round_ctr_q    <= 4'd0;
                  end
                end
        
 005508         FSM_KEY_EXP: begin
 005049           if (key_exp_done_q) begin
 000459             fsm_q       <= FSM_INIT;
 000459             round_ctr_q <= 4'd1;
 000343             if (!ctrl_op_q) begin
 000317               if (ctrl_mode_q)
 000026                 state_q <= latched_data ^ latched_iv ^ round_key[0];
                      else
 000317                 state_q <= latched_data ^ round_key[0];
 000116             end else begin
 000116               state_q <= latched_data ^ round_key[NUM_ROUNDS];
                    end
                  end
                end
        
 000459         FSM_INIT: begin
 000459           fsm_q <= FSM_ROUND;
                end
        
 004586         FSM_ROUND: begin
 004586           state_q <= state_nxt;
 004128           if (round_ctr_q < 4'd10) begin
 004128             round_ctr_q <= round_ctr_q + 4'd1;
 000458           end else begin
 000458             fsm_q          <= FSM_DONE;
 000458             output_valid_q <= 1'b1;
 000458             input_ready_q  <= 1'b1;
                  end
                end
        
 021007         FSM_DONE: begin
 020580           if (trigger_start) begin
 000427             fsm_q          <= FSM_KEY_EXP;
 000427             output_valid_q <= 1'b0;
 000427             input_ready_q  <= 1'b0;
 000427             round_ctr_q    <= 4'd0;
                  end
                end
        
%000000         default: begin
%000000           fsm_q <= FSM_IDLE;
                end
              endcase
            end
          end
        
        endmodule
        
