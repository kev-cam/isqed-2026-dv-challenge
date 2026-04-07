import dv_common_pkg::*;

module aegis_aes_mod (
  input  logic        clk_i,
  input  logic        rst_ni,
  input  logic        tl_a_valid_i,
  output logic        tl_a_ready_o,
  input  logic [2:0]  tl_a_opcode_i,
  input  logic [31:0] tl_a_address_i,
  input  logic [31:0] tl_a_data_i,
  input  logic [3:0]  tl_a_mask_i,
  input  logic [7:0]  tl_a_source_i,
  input  logic [1:0]  tl_a_size_i,
  output logic        tl_d_valid_o,
  input  logic        tl_d_ready_i,
  output logic [2:0]  tl_d_opcode_o,
  output logic [31:0] tl_d_data_o,
  output logic [7:0]  tl_d_source_o,
  output logic        tl_d_error_o,
  output logic        intr_o,
  output logic        alert_o
);

  localparam int unsigned NUM_ROUNDS = 10;

  function automatic logic [7:0] sbox_fwd(input logic [7:0] v);
    logic [7:0] rom [0:255];
    rom[8'h00] = 8'h63;
    rom[8'h01] = 8'h7C;
    rom[8'h02] = 8'h77;
    rom[8'h03] = 8'h7B;
    rom[8'h04] = 8'hF2;
    rom[8'h05] = 8'h6B;
    rom[8'h06] = 8'h6F;
    rom[8'h07] = 8'hC5;
    rom[8'h08] = 8'h30;
    rom[8'h09] = 8'h01;
    rom[8'h0A] = 8'h67;
    rom[8'h0B] = 8'h2B;
    rom[8'h0C] = 8'hFE;
    rom[8'h0D] = 8'hD7;
    rom[8'h0E] = 8'hAB;
    rom[8'h0F] = 8'h76;
    rom[8'h10] = 8'hCA;
    rom[8'h11] = 8'h82;
    rom[8'h12] = 8'hC9;
    rom[8'h13] = 8'h7D;
    rom[8'h14] = 8'hFA;
    rom[8'h15] = 8'h59;
    rom[8'h16] = 8'h47;
    rom[8'h17] = 8'hF0;
    rom[8'h18] = 8'hAD;
    rom[8'h19] = 8'hD4;
    rom[8'h1A] = 8'hA2;
    rom[8'h1B] = 8'hAF;
    rom[8'h1C] = 8'h9C;
    rom[8'h1D] = 8'hA4;
    rom[8'h1E] = 8'h72;
    rom[8'h1F] = 8'hC0;
    rom[8'h20] = 8'hB7;
    rom[8'h21] = 8'hFD;
    rom[8'h22] = 8'h93;
    rom[8'h23] = 8'h26;
    rom[8'h24] = 8'h36;
    rom[8'h25] = 8'h3F;
    rom[8'h26] = 8'hF7;
    rom[8'h27] = 8'hCC;
    rom[8'h28] = 8'h34;
    rom[8'h29] = 8'hA5;
    rom[8'h2A] = 8'hE5;
    rom[8'h2B] = 8'hF1;
    rom[8'h2C] = 8'h71;
    rom[8'h2D] = 8'hD8;
    rom[8'h2E] = 8'h31;
    rom[8'h2F] = 8'h15;
    rom[8'h30] = 8'h04;
    rom[8'h31] = 8'hC7;
    rom[8'h32] = 8'h23;
    rom[8'h33] = 8'hC3;
    rom[8'h34] = 8'h18;
    rom[8'h35] = 8'h96;
    rom[8'h36] = 8'h05;
    rom[8'h37] = 8'h9A;
    rom[8'h38] = 8'h07;
    rom[8'h39] = 8'h12;
    rom[8'h3A] = 8'h80;
    rom[8'h3B] = 8'hE2;
    rom[8'h3C] = 8'hEB;
    rom[8'h3D] = 8'h27;
    rom[8'h3E] = 8'hB2;
    rom[8'h3F] = 8'h75;
    rom[8'h40] = 8'h09;
    rom[8'h41] = 8'h83;
    rom[8'h42] = 8'h2C;
    rom[8'h43] = 8'h1A;
    rom[8'h44] = 8'h1B;
    rom[8'h45] = 8'h6E;
    rom[8'h46] = 8'h5A;
    rom[8'h47] = 8'hA0;
    rom[8'h48] = 8'h52;
    rom[8'h49] = 8'h3B;
    rom[8'h4A] = 8'hD6;
    rom[8'h4B] = 8'hB3;
    rom[8'h4C] = 8'h29;
    rom[8'h4D] = 8'hE3;
    rom[8'h4E] = 8'h2F;
    rom[8'h4F] = 8'h84;
    rom[8'h50] = 8'h53;
    rom[8'h51] = 8'hD1;
    rom[8'h52] = 8'h00;
    rom[8'h53] = 8'hED;
    rom[8'h54] = 8'h20;
    rom[8'h55] = 8'hFC;
    rom[8'h56] = 8'hB1;
    rom[8'h57] = 8'h5B;
    rom[8'h58] = 8'h6A;
    rom[8'h59] = 8'hCB;
    rom[8'h5A] = 8'hBE;
    rom[8'h5B] = 8'h39;
    rom[8'h5C] = 8'h4A;
    rom[8'h5D] = 8'h4C;
    rom[8'h5E] = 8'h58;
    rom[8'h5F] = 8'hCF;
    rom[8'h60] = 8'hD0;
    rom[8'h61] = 8'hEF;
    rom[8'h62] = 8'hAA;
    rom[8'h63] = 8'hFB;
    rom[8'h64] = 8'h43;
    rom[8'h65] = 8'h4D;
    rom[8'h66] = 8'h33;
    rom[8'h67] = 8'h85;
    rom[8'h68] = 8'h45;
    rom[8'h69] = 8'hF9;
    rom[8'h6A] = 8'h02;
    rom[8'h6B] = 8'h7F;
    rom[8'h6C] = 8'h50;
    rom[8'h6D] = 8'h3C;
    rom[8'h6E] = 8'h9F;
    rom[8'h6F] = 8'hA8;
    rom[8'h70] = 8'h51;
    rom[8'h71] = 8'hA3;
    rom[8'h72] = 8'h40;
    rom[8'h73] = 8'h8F;
    rom[8'h74] = 8'h92;
    rom[8'h75] = 8'h9D;
    rom[8'h76] = 8'h38;
    rom[8'h77] = 8'hF5;
    rom[8'h78] = 8'hBC;
    rom[8'h79] = 8'hB6;
    rom[8'h7A] = 8'hDA;
    rom[8'h7B] = 8'h21;
    rom[8'h7C] = 8'h10;
    rom[8'h7D] = 8'hFF;
    rom[8'h7E] = 8'hF3;
    rom[8'h7F] = 8'hD2;
    rom[8'h80] = 8'hCD;
    rom[8'h81] = 8'h0C;
    rom[8'h82] = 8'h13;
    rom[8'h83] = 8'hEC;
    rom[8'h84] = 8'h5F;
    rom[8'h85] = 8'h97;
    rom[8'h86] = 8'h44;
    rom[8'h87] = 8'h17;
    rom[8'h88] = 8'hC4;
    rom[8'h89] = 8'hA7;
    rom[8'h8A] = 8'h7E;
    rom[8'h8B] = 8'h3D;
    rom[8'h8C] = 8'h64;
    rom[8'h8D] = 8'h5D;
    rom[8'h8E] = 8'h19;
    rom[8'h8F] = 8'h73;
    rom[8'h90] = 8'h60;
    rom[8'h91] = 8'h81;
    rom[8'h92] = 8'h4F;
    rom[8'h93] = 8'hDC;
    rom[8'h94] = 8'h22;
    rom[8'h95] = 8'h2A;
    rom[8'h96] = 8'h90;
    rom[8'h97] = 8'h88;
    rom[8'h98] = 8'h46;
    rom[8'h99] = 8'hEE;
    rom[8'h9A] = 8'hB8;
    rom[8'h9B] = 8'h14;
    rom[8'h9C] = 8'hDE;
    rom[8'h9D] = 8'h5E;
    rom[8'h9E] = 8'h0B;
    rom[8'h9F] = 8'hDB;
    rom[8'hA0] = 8'hE0;
    rom[8'hA1] = 8'h32;
    rom[8'hA2] = 8'h3A;
    rom[8'hA3] = 8'h0A;
    rom[8'hA4] = 8'h49;
    rom[8'hA5] = 8'h06;
    rom[8'hA6] = 8'h24;
    rom[8'hA7] = 8'h5C;
    rom[8'hA8] = 8'hC2;
    rom[8'hA9] = 8'hD3;
    rom[8'hAA] = 8'hAC;
    rom[8'hAB] = 8'h62;
    rom[8'hAC] = 8'h91;
    rom[8'hAD] = 8'h95;
    rom[8'hAE] = 8'hE4;
    rom[8'hAF] = 8'h79;
    rom[8'hB0] = 8'hE7;
    rom[8'hB1] = 8'hC8;
    rom[8'hB2] = 8'h37;
    rom[8'hB3] = 8'h6D;
    rom[8'hB4] = 8'h8D;
    rom[8'hB5] = 8'hD5;
    rom[8'hB6] = 8'h4E;
    rom[8'hB7] = 8'hA9;
    rom[8'hB8] = 8'h6C;
    rom[8'hB9] = 8'h56;
    rom[8'hBA] = 8'hF4;
    rom[8'hBB] = 8'hEA;
    rom[8'hBC] = 8'h65;
    rom[8'hBD] = 8'h7A;
    rom[8'hBE] = 8'hAE;
    rom[8'hBF] = 8'h08;
    rom[8'hC0] = 8'hBA;
    rom[8'hC1] = 8'h78;
    rom[8'hC2] = 8'h25;
    rom[8'hC3] = 8'h2E;
    rom[8'hC4] = 8'h1C;
    rom[8'hC5] = 8'hA6;
    rom[8'hC6] = 8'hB4;
    rom[8'hC7] = 8'hC6;
    rom[8'hC8] = 8'hE8;
    rom[8'hC9] = 8'hDD;
    rom[8'hCA] = 8'h74;
    rom[8'hCB] = 8'h1F;
    rom[8'hCC] = 8'h4B;
    rom[8'hCD] = 8'hBD;
    rom[8'hCE] = 8'h8B;
    rom[8'hCF] = 8'h8A;
    rom[8'hD0] = 8'h70;
    rom[8'hD1] = 8'h3E;
    rom[8'hD2] = 8'hB5;
    rom[8'hD3] = 8'h66;
    rom[8'hD4] = 8'h48;
    rom[8'hD5] = 8'h03;
    rom[8'hD6] = 8'hF6;
    rom[8'hD7] = 8'h0E;
    rom[8'hD8] = 8'h61;
    rom[8'hD9] = 8'h35;
    rom[8'hDA] = 8'h57;
    rom[8'hDB] = 8'hB9;
    rom[8'hDC] = 8'h86;
    rom[8'hDD] = 8'hC1;
    rom[8'hDE] = 8'h1D;
    rom[8'hDF] = 8'h9E;
    rom[8'hE0] = 8'hE1;
    rom[8'hE1] = 8'hF8;
    rom[8'hE2] = 8'h98;
    rom[8'hE3] = 8'h11;
    rom[8'hE4] = 8'h69;
    rom[8'hE5] = 8'hD9;
    rom[8'hE6] = 8'h8E;
    rom[8'hE7] = 8'h94;
    rom[8'hE8] = 8'h9B;
    rom[8'hE9] = 8'h1E;
    rom[8'hEA] = 8'h87;
    rom[8'hEB] = 8'hE9;
    rom[8'hEC] = 8'hCE;
    rom[8'hED] = 8'h55;
    rom[8'hEE] = 8'h28;
    rom[8'hEF] = 8'hDF;
    rom[8'hF0] = 8'h8C;
    rom[8'hF1] = 8'hA1;
    rom[8'hF2] = 8'h89;
    rom[8'hF3] = 8'h0D;
    rom[8'hF4] = 8'hBF;
    rom[8'hF5] = 8'hE6;
    rom[8'hF6] = 8'h42;
    rom[8'hF7] = 8'h68;
    rom[8'hF8] = 8'h41;
    rom[8'hF9] = 8'h99;
    rom[8'hFA] = 8'h2D;
    rom[8'hFB] = 8'h0F;
    rom[8'hFC] = 8'hB0;
    rom[8'hFD] = 8'h54;
    rom[8'hFE] = 8'hBB;
    rom[8'hFF] = 8'h16;
    return rom[v];
  endfunction

  function automatic logic [7:0] sbox_inv(input logic [7:0] v);
    logic [7:0] rom [0:255];
    rom[8'h00] = 8'h52;
    rom[8'h01] = 8'h09;
    rom[8'h02] = 8'h6A;
    rom[8'h03] = 8'hD5;
    rom[8'h04] = 8'h30;
    rom[8'h05] = 8'h36;
    rom[8'h06] = 8'hA5;
    rom[8'h07] = 8'h38;
    rom[8'h08] = 8'hBF;
    rom[8'h09] = 8'h40;
    rom[8'h0A] = 8'hA3;
    rom[8'h0B] = 8'h9E;
    rom[8'h0C] = 8'h81;
    rom[8'h0D] = 8'hF3;
    rom[8'h0E] = 8'hD7;
    rom[8'h0F] = 8'hFB;
    rom[8'h10] = 8'h7C;
    rom[8'h11] = 8'hE3;
    rom[8'h12] = 8'h39;
    rom[8'h13] = 8'h82;
    rom[8'h14] = 8'h9B;
    rom[8'h15] = 8'h2F;
    rom[8'h16] = 8'hFF;
    rom[8'h17] = 8'h87;
    rom[8'h18] = 8'h34;
    rom[8'h19] = 8'h8E;
    rom[8'h1A] = 8'h43;
    rom[8'h1B] = 8'h44;
    rom[8'h1C] = 8'hC4;
    rom[8'h1D] = 8'hDE;
    rom[8'h1E] = 8'hE9;
    rom[8'h1F] = 8'hCB;
    rom[8'h20] = 8'h54;
    rom[8'h21] = 8'h7B;
    rom[8'h22] = 8'h94;
    rom[8'h23] = 8'h32;
    rom[8'h24] = 8'hA6;
    rom[8'h25] = 8'hC2;
    rom[8'h26] = 8'h23;
    rom[8'h27] = 8'h3D;
    rom[8'h28] = 8'hEE;
    rom[8'h29] = 8'h4C;
    rom[8'h2A] = 8'h95;
    rom[8'h2B] = 8'h0B;
    rom[8'h2C] = 8'h42;
    rom[8'h2D] = 8'hFA;
    rom[8'h2E] = 8'hC3;
    rom[8'h2F] = 8'h4E;
    rom[8'h30] = 8'h08;
    rom[8'h31] = 8'h2E;
    rom[8'h32] = 8'hA1;
    rom[8'h33] = 8'h66;
    rom[8'h34] = 8'h28;
    rom[8'h35] = 8'hD9;
    rom[8'h36] = 8'h24;
    rom[8'h37] = 8'hB2;
    rom[8'h38] = 8'h76;
    rom[8'h39] = 8'h5B;
    rom[8'h3A] = 8'hA2;
    rom[8'h3B] = 8'h49;
    rom[8'h3C] = 8'h6D;
    rom[8'h3D] = 8'h8B;
    rom[8'h3E] = 8'hD1;
    rom[8'h3F] = 8'h25;
    rom[8'h40] = 8'h72;
    rom[8'h41] = 8'hF8;
    rom[8'h42] = 8'hF6;
    rom[8'h43] = 8'h64;
    rom[8'h44] = 8'h86;
    rom[8'h45] = 8'h68;
    rom[8'h46] = 8'h98;
    rom[8'h47] = 8'h16;
    rom[8'h48] = 8'hD4;
    rom[8'h49] = 8'hA4;
    rom[8'h4A] = 8'h5C;
    rom[8'h4B] = 8'hCC;
    rom[8'h4C] = 8'h5D;
    rom[8'h4D] = 8'h65;
    rom[8'h4E] = 8'hB6;
    rom[8'h4F] = 8'h92;
    rom[8'h50] = 8'h6C;
    rom[8'h51] = 8'h70;
    rom[8'h52] = 8'h48;
    rom[8'h53] = 8'h50;
    rom[8'h54] = 8'hFD;
    rom[8'h55] = 8'hED;
    rom[8'h56] = 8'hB9;
    rom[8'h57] = 8'hDA;
    rom[8'h58] = 8'h5E;
    rom[8'h59] = 8'h15;
    rom[8'h5A] = 8'h46;
    rom[8'h5B] = 8'h57;
    rom[8'h5C] = 8'hA7;
    rom[8'h5D] = 8'h8D;
    rom[8'h5E] = 8'h9D;
    rom[8'h5F] = 8'h84;
    rom[8'h60] = 8'h90;
    rom[8'h61] = 8'hD8;
    rom[8'h62] = 8'hAB;
    rom[8'h63] = 8'h00;
    rom[8'h64] = 8'h8C;
    rom[8'h65] = 8'hBC;
    rom[8'h66] = 8'hD3;
    rom[8'h67] = 8'h0A;
    rom[8'h68] = 8'hF7;
    rom[8'h69] = 8'hE4;
    rom[8'h6A] = 8'h58;
    rom[8'h6B] = 8'h05;
    rom[8'h6C] = 8'hB8;
    rom[8'h6D] = 8'hB3;
    rom[8'h6E] = 8'h45;
    rom[8'h6F] = 8'h06;
    rom[8'h70] = 8'hD0;
    rom[8'h71] = 8'h2C;
    rom[8'h72] = 8'h1E;
    rom[8'h73] = 8'h8F;
    rom[8'h74] = 8'hCA;
    rom[8'h75] = 8'h3F;
    rom[8'h76] = 8'h0F;
    rom[8'h77] = 8'h02;
    rom[8'h78] = 8'hC1;
    rom[8'h79] = 8'hAF;
    rom[8'h7A] = 8'hBD;
    rom[8'h7B] = 8'h03;
    rom[8'h7C] = 8'h01;
    rom[8'h7D] = 8'h13;
    rom[8'h7E] = 8'h8A;
    rom[8'h7F] = 8'h6B;
    rom[8'h80] = 8'h3A;
    rom[8'h81] = 8'h91;
    rom[8'h82] = 8'h11;
    rom[8'h83] = 8'h41;
    rom[8'h84] = 8'h4F;
    rom[8'h85] = 8'h67;
    rom[8'h86] = 8'hDC;
    rom[8'h87] = 8'hEA;
    rom[8'h88] = 8'h97;
    rom[8'h89] = 8'hF2;
    rom[8'h8A] = 8'hCF;
    rom[8'h8B] = 8'hCE;
    rom[8'h8C] = 8'hF0;
    rom[8'h8D] = 8'hB4;
    rom[8'h8E] = 8'hE6;
    rom[8'h8F] = 8'h73;
    rom[8'h90] = 8'h96;
    rom[8'h91] = 8'hAC;
    rom[8'h92] = 8'h74;
    rom[8'h93] = 8'h22;
    rom[8'h94] = 8'hE7;
    rom[8'h95] = 8'hAD;
    rom[8'h96] = 8'h35;
    rom[8'h97] = 8'h85;
    rom[8'h98] = 8'hE2;
    rom[8'h99] = 8'hF9;
    rom[8'h9A] = 8'h37;
    rom[8'h9B] = 8'hE8;
    rom[8'h9C] = 8'h1C;
    rom[8'h9D] = 8'h75;
    rom[8'h9E] = 8'hDF;
    rom[8'h9F] = 8'h6E;
    rom[8'hA0] = 8'h47;
    rom[8'hA1] = 8'hF1;
    rom[8'hA2] = 8'h1A;
    rom[8'hA3] = 8'h71;
    rom[8'hA4] = 8'h1D;
    rom[8'hA5] = 8'h29;
    rom[8'hA6] = 8'hC5;
    rom[8'hA7] = 8'h89;
    rom[8'hA8] = 8'h6F;
    rom[8'hA9] = 8'hB7;
    rom[8'hAA] = 8'h62;
    rom[8'hAB] = 8'h0E;
    rom[8'hAC] = 8'hAA;
    rom[8'hAD] = 8'h18;
    rom[8'hAE] = 8'hBE;
    rom[8'hAF] = 8'h1B;
    rom[8'hB0] = 8'hFC;
    rom[8'hB1] = 8'h56;
    rom[8'hB2] = 8'h3E;
    rom[8'hB3] = 8'h4B;
    rom[8'hB4] = 8'hC6;
    rom[8'hB5] = 8'hD2;
    rom[8'hB6] = 8'h79;
    rom[8'hB7] = 8'h20;
    rom[8'hB8] = 8'h9A;
    rom[8'hB9] = 8'hDB;
    rom[8'hBA] = 8'hC0;
    rom[8'hBB] = 8'hFE;
    rom[8'hBC] = 8'h78;
    rom[8'hBD] = 8'hCD;
    rom[8'hBE] = 8'h5A;
    rom[8'hBF] = 8'hF4;
    rom[8'hC0] = 8'h1F;
    rom[8'hC1] = 8'hDD;
    rom[8'hC2] = 8'hA8;
    rom[8'hC3] = 8'h33;
    rom[8'hC4] = 8'h88;
    rom[8'hC5] = 8'h07;
    rom[8'hC6] = 8'hC7;
    rom[8'hC7] = 8'h31;
    rom[8'hC8] = 8'hB1;
    rom[8'hC9] = 8'h12;
    rom[8'hCA] = 8'h10;
    rom[8'hCB] = 8'h59;
    rom[8'hCC] = 8'h27;
    rom[8'hCD] = 8'h80;
    rom[8'hCE] = 8'hEC;
    rom[8'hCF] = 8'h5F;
    rom[8'hD0] = 8'h60;
    rom[8'hD1] = 8'h51;
    rom[8'hD2] = 8'h7F;
    rom[8'hD3] = 8'hA9;
    rom[8'hD4] = 8'h19;
    rom[8'hD5] = 8'hB5;
    rom[8'hD6] = 8'h4A;
    rom[8'hD7] = 8'h0D;
    rom[8'hD8] = 8'h2D;
    rom[8'hD9] = 8'hE5;
    rom[8'hDA] = 8'h7A;
    rom[8'hDB] = 8'h9F;
    rom[8'hDC] = 8'h93;
    rom[8'hDD] = 8'hC9;
    rom[8'hDE] = 8'h9C;
    rom[8'hDF] = 8'hEF;
    rom[8'hE0] = 8'hA0;
    rom[8'hE1] = 8'hE0;
    rom[8'hE2] = 8'h3B;
    rom[8'hE3] = 8'h4D;
    rom[8'hE4] = 8'hAE;
    rom[8'hE5] = 8'h2A;
    rom[8'hE6] = 8'hF5;
    rom[8'hE7] = 8'hB0;
    rom[8'hE8] = 8'hC8;
    rom[8'hE9] = 8'hEB;
    rom[8'hEA] = 8'hBB;
    rom[8'hEB] = 8'h3C;
    rom[8'hEC] = 8'h83;
    rom[8'hED] = 8'h53;
    rom[8'hEE] = 8'h99;
    rom[8'hEF] = 8'h61;
    rom[8'hF0] = 8'h17;
    rom[8'hF1] = 8'h2B;
    rom[8'hF2] = 8'h04;
    rom[8'hF3] = 8'h7E;
    rom[8'hF4] = 8'hBA;
    rom[8'hF5] = 8'h77;
    rom[8'hF6] = 8'hD6;
    rom[8'hF7] = 8'h26;
    rom[8'hF8] = 8'hE1;
    rom[8'hF9] = 8'h69;
    rom[8'hFA] = 8'h14;
    rom[8'hFB] = 8'h63;
    rom[8'hFC] = 8'h55;
    rom[8'hFD] = 8'h21;
    rom[8'hFE] = 8'h0C;
    rom[8'hFF] = 8'h7D;
    return rom[v];
  endfunction

  function automatic logic [7:0] xtime(input logic [7:0] b);
    return {b[6], b[5], b[4], b[3]^b[7], b[2]^b[7], b[1], b[0]^b[7], b[7]};
  endfunction

  function automatic logic [7:0] xtime4(input logic [7:0] b);
    return xtime(xtime(b));
  endfunction

  function automatic logic [31:0] bswap32(input logic [31:0] w);
    return {w[7:0], w[15:8], w[23:16], w[31:24]};
  endfunction

  function automatic logic [31:0] sub_word(input logic [31:0] w);
    return {sbox_fwd(w[31:24]), sbox_fwd(w[23:16]), sbox_fwd(w[15:8]), sbox_fwd(w[7:0])};
  endfunction

  function automatic logic [31:0] rot_word(input logic [31:0] w);
    return {w[23:16], w[15:8], w[7:0], w[31:24]};
  endfunction

  function automatic logic [7:0] get_rcon(input logic [3:0] idx);
    case (idx)
      4'd0: return 8'h01; 4'd1: return 8'h02; 4'd2: return 8'h04; 4'd3: return 8'h08;
      4'd4: return 8'h10; 4'd5: return 8'h20; 4'd6: return 8'h40; 4'd7: return 8'h80;
      4'd8: return 8'h1b; 4'd9: return 8'h36;
      default: return 8'h00;
    endcase
  endfunction


  function automatic logic [127:0] sub_bytes_fwd(input logic [127:0] s);
    logic [127:0] r;
    r[  7:  0] = sbox_fwd(s[  7:  0]); r[ 15:  8] = sbox_fwd(s[ 15:  8]);
    r[ 23: 16] = sbox_fwd(s[ 23: 16]); r[ 31: 24] = sbox_fwd(s[ 31: 24]);
    r[ 39: 32] = sbox_fwd(s[ 39: 32]); r[ 47: 40] = sbox_fwd(s[ 47: 40]);
    r[ 55: 48] = sbox_fwd(s[ 55: 48]); r[ 63: 56] = sbox_fwd(s[ 63: 56]);
    r[ 71: 64] = sbox_fwd(s[ 71: 64]); r[ 79: 72] = sbox_fwd(s[ 79: 72]);
    r[ 87: 80] = sbox_fwd(s[ 87: 80]); r[ 95: 88] = sbox_fwd(s[ 95: 88]);
    r[103: 96] = sbox_fwd(s[103: 96]); r[111:104] = sbox_fwd(s[111:104]);
    r[119:112] = sbox_fwd(s[119:112]); r[127:120] = sbox_fwd(s[127:120]);
    return r;
  endfunction

  function automatic logic [127:0] sub_bytes_inv(input logic [127:0] s);
    logic [127:0] r;
    r[  7:  0] = sbox_inv(s[  7:  0]); r[ 15:  8] = sbox_inv(s[ 15:  8]);
    r[ 23: 16] = sbox_inv(s[ 23: 16]); r[ 31: 24] = sbox_inv(s[ 31: 24]);
    r[ 39: 32] = sbox_inv(s[ 39: 32]); r[ 47: 40] = sbox_inv(s[ 47: 40]);
    r[ 55: 48] = sbox_inv(s[ 55: 48]); r[ 63: 56] = sbox_inv(s[ 63: 56]);
    r[ 71: 64] = sbox_inv(s[ 71: 64]); r[ 79: 72] = sbox_inv(s[ 79: 72]);
    r[ 87: 80] = sbox_inv(s[ 87: 80]); r[ 95: 88] = sbox_inv(s[ 95: 88]);
    r[103: 96] = sbox_inv(s[103: 96]); r[111:104] = sbox_inv(s[111:104]);
    r[119:112] = sbox_inv(s[119:112]); r[127:120] = sbox_inv(s[127:120]);
    return r;
  endfunction

  function automatic logic [127:0] shift_rows_fwd(input logic [127:0] s);
    logic [127:0] r;
    r[ 31: 24] = s[ 31: 24]; r[ 63: 56] = s[ 63: 56];
    r[ 95: 88] = s[ 95: 88]; r[127:120] = s[127:120];
    r[ 23: 16] = s[ 55: 48]; r[ 55: 48] = s[ 87: 80];
    r[ 87: 80] = s[119:112]; r[119:112] = s[ 23: 16];
    r[ 15:  8] = s[ 79: 72]; r[ 47: 40] = s[111:104];
    r[ 79: 72] = s[ 15:  8]; r[111:104] = s[ 47: 40];
    r[  7:  0] = s[103: 96]; r[ 39: 32] = s[  7:  0];
    r[ 71: 64] = s[ 39: 32]; r[103: 96] = s[ 71: 64];
    return r;
  endfunction

  function automatic logic [127:0] shift_rows_inv(input logic [127:0] s);
    logic [127:0] r;
    r[ 31: 24] = s[ 31: 24]; r[ 63: 56] = s[ 63: 56];
    r[ 95: 88] = s[ 95: 88]; r[127:120] = s[127:120];
    r[ 23: 16] = s[119:112]; r[ 55: 48] = s[ 23: 16];
    r[ 87: 80] = s[ 55: 48]; r[119:112] = s[ 87: 80];
    r[ 15:  8] = s[ 79: 72]; r[ 47: 40] = s[111:104];
    r[ 79: 72] = s[ 15:  8]; r[111:104] = s[ 47: 40];
    r[  7:  0] = s[ 39: 32]; r[ 39: 32] = s[ 71: 64];
    r[ 71: 64] = s[103: 96]; r[103: 96] = s[  7:  0];
    return r;
  endfunction

  function automatic logic [31:0] mix_single_column_fwd(input logic [31:0] din);
    logic [7:0] d0, d1, d2, d3;
    logic [7:0] x0, x1, x2, x3;
    logic [7:0] xm0, xm1, xm2, xm3;
    logic [7:0] o0, o1, o2, o3;
    d0 = din[31:24]; d1 = din[23:16]; d2 = din[15:8]; d3 = din[7:0];
    x0 = d0 ^ d3; x1 = d3 ^ d2; x2 = d2 ^ d1; x3 = d1 ^ d0;
    xm0 = xtime(x0); xm1 = xtime(x1); xm2 = xtime(x2); xm3 = xtime(x3);
    o0 = d1 ^ xm3 ^ x1; // 2*d0 ^ 3*d1 ^ d2 ^ d3
    o1 = d0 ^ xm2 ^ x1; // d0 ^ 2*d1 ^ 3*d2 ^ d3
    o2 = d3 ^ xm1 ^ x3; // d0 ^ d1 ^ 2*d2 ^ 3*d3
    o3 = d2 ^ xm0 ^ x3; // 3*d0 ^ d1 ^ d2 ^ 2*d3
    return {o0, o1, o2, o3};
  endfunction

  function automatic logic [31:0] mix_single_column_inv(input logic [31:0] din);
    logic [7:0] d0, d1, d2, d3;
    logic [7:0] x0, x1, x2, x3;
    logic [7:0] xm0, xm1, xm2, xm3;
    logic [7:0] yp0, yp1, y0, y1, y2p, y2, z0, z1;
    logic [7:0] o0, o1, o2, o3;
    d0 = din[31:24]; d1 = din[23:16]; d2 = din[15:8]; d3 = din[7:0];
    x0 = d0 ^ d3; x1 = d3 ^ d2; x2 = d2 ^ d1; x3 = d1 ^ d0;
    xm0 = xtime(x0); xm1 = xtime(x1); xm2 = xtime(x2); xm3 = xtime(x3);
    yp0 = d3 ^ d1; yp1 = d2 ^ d0;
    y0 = xtime4(yp0); y1 = xtime4(yp1);
    y2p = y0 ^ y1; y2 = xtime(y2p);
    z0 = y2 ^ y0; z1 = y2 ^ y1;
    o0 = d1 ^ xm3 ^ x1 ^ z1;
    o1 = d0 ^ xm2 ^ x1 ^ z0;
    o2 = d3 ^ xm1 ^ x3 ^ z1;
    o3 = d2 ^ xm0 ^ x3 ^ z0;
    return {o0, o1, o2, o3};
  endfunction

  function automatic logic [127:0] mix_columns_fwd(input logic [127:0] s);
    return {mix_single_column_fwd(s[127:96]), mix_single_column_fwd(s[95:64]),
            mix_single_column_fwd(s[63:32]),  mix_single_column_fwd(s[31:0])};
  endfunction

  function automatic logic [127:0] mix_columns_inv(input logic [127:0] s);
    return {mix_single_column_inv(s[127:96]), mix_single_column_inv(s[95:64]),
            mix_single_column_inv(s[63:32]),  mix_single_column_inv(s[31:0])};
  endfunction

  typedef enum logic [2:0] {
    FSM_IDLE    = 3'd0,
    FSM_KEY_EXP = 3'd1,
    FSM_INIT    = 3'd2,
    FSM_ROUND   = 3'd3,
    FSM_DONE    = 3'd4
  } fsm_state_e;

  fsm_state_e fsm_q;

  logic [31:0] key_reg     [4];
  logic [31:0] iv_reg      [4];
  logic [31:0] data_in_reg [4];
  logic [31:0] data_out_reg[4];

  logic        ctrl_mode_q;
  logic        ctrl_op_q;

  logic        trigger_start;
  logic        trigger_key_clear;
  logic        trigger_dout_clear;

  logic        output_valid_q;
  logic        input_ready_q;

  logic        intr_state_q;
  logic        intr_enable_q;

  logic [127:0] round_key   [11]; // 11 round keys stored as 128-bit
  logic [3:0]   key_exp_ctr_q;
  logic         key_exp_done_q;
  logic [31:0]  ke_last_w   [4];  // last 4 words of key expansion

  logic [3:0]  round_ctr_q;

  logic [127:0] state_q;
  logic [127:0] state_nxt;

  logic [127:0] latched_key;
  logic [127:0] latched_data;
  logic [127:0] latched_iv;

  logic         tl_wr_en;
  logic         tl_rd_en;
  logic [7:0]   tl_addr;
  logic [31:0]  tl_wdata;
  logic [31:0]  tl_rdata;
  logic         tl_rvalid;
  logic         tl_err;
  logic [7:0]   tl_source_q;
  logic         rd_pending_q;

  logic        round_finishing;
  logic [31:0] data_out_next [4];
  logic        data_out_we;

  logic        status_idle;
  logic        status_output_valid;
  logic        status_input_ready;

  logic [127:0] current_rk;

  wire _unused_mask = &{1'b0, tl_a_mask_i, tl_a_size_i, tl_d_ready_i};

  assign tl_a_ready_o = 1'b1;

  always_comb begin
    tl_wr_en = tl_a_valid_i & (tl_a_opcode_i == 3'd0);
    tl_rd_en = tl_a_valid_i & (tl_a_opcode_i == 3'd4);
    tl_addr  = tl_a_address_i[7:0];
    tl_wdata = tl_a_data_i;
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      tl_rvalid    <= 1'b0;
      tl_rdata     <= 32'h0;
      tl_err       <= 1'b0;
      tl_source_q  <= 8'h0;
      rd_pending_q <= 1'b0;
    end else begin
      tl_rvalid    <= tl_a_valid_i;
      tl_source_q  <= tl_a_source_i;
      tl_err       <= 1'b0;
      rd_pending_q <= tl_rd_en;
      if (tl_rd_en) begin
        case (tl_addr)
          8'h00, 8'h04, 8'h08, 8'h0c: tl_rdata <= 32'h0;
          8'h10: tl_rdata <= iv_reg[0];
          8'h14: tl_rdata <= iv_reg[1];
          8'h18: tl_rdata <= iv_reg[2];
          8'h1c: tl_rdata <= iv_reg[3];
          8'h20, 8'h24, 8'h28, 8'h2c: tl_rdata <= 32'h0;
          8'h30: tl_rdata <= data_out_reg[0];
          8'h34: tl_rdata <= data_out_reg[1];
          8'h38: tl_rdata <= data_out_reg[2];
          8'h3c: tl_rdata <= data_out_reg[3];
          8'h40: tl_rdata <= {30'h0, ctrl_op_q, ctrl_mode_q};
          8'h44: tl_rdata <= 32'h0;
          8'h48: tl_rdata <= {29'h0, status_input_ready, status_output_valid, status_idle};
          8'h4c: tl_rdata <= {31'h0, intr_state_q};
          8'h50: tl_rdata <= {31'h0, intr_enable_q};
          8'h54: tl_rdata <= 32'h0;
          default: begin
            tl_rdata <= 32'h0;
            tl_err   <= 1'b1;
          end
        endcase
      end else begin
        tl_rdata <= 32'h0;
      end
    end
  end

  assign tl_d_valid_o  = tl_rvalid;
  assign tl_d_opcode_o = rd_pending_q ? 3'd1 : 3'd0;
  assign tl_d_data_o   = tl_rdata;
  assign tl_d_source_o = tl_source_q;
  assign tl_d_error_o  = tl_err;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      trigger_start      <= 1'b0;
      trigger_key_clear  <= 1'b0;
      trigger_dout_clear <= 1'b0;
    end else begin
      trigger_start      <= 1'b0;
      trigger_key_clear  <= 1'b0;
      trigger_dout_clear <= 1'b0;
      if (tl_wr_en && (tl_addr == 8'h44)) begin
        trigger_start      <= tl_wdata[0];
        trigger_key_clear  <= tl_wdata[1];
        trigger_dout_clear <= tl_wdata[2];
      end
    end
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      key_reg[0] <= 32'h0; key_reg[1] <= 32'h0; key_reg[2] <= 32'h0; key_reg[3] <= 32'h0;
      iv_reg[0]  <= 32'h0; iv_reg[1]  <= 32'h0; iv_reg[2]  <= 32'h0; iv_reg[3]  <= 32'h0;
      data_in_reg[0] <= 32'h0; data_in_reg[1] <= 32'h0;
      data_in_reg[2] <= 32'h0; data_in_reg[3] <= 32'h0;
      ctrl_mode_q <= 1'b0;
      ctrl_op_q   <= 1'b0;
    end else begin
      if (trigger_key_clear) begin
        key_reg[0] <= 32'h0; key_reg[1] <= 32'h0; key_reg[2] <= 32'h0; key_reg[3] <= 32'h0;
        iv_reg[0]  <= 32'h0; iv_reg[1]  <= 32'h0; iv_reg[2]  <= 32'h0; iv_reg[3]  <= 32'h0;
        data_in_reg[0] <= 32'h0; data_in_reg[1] <= 32'h0;
        data_in_reg[2] <= 32'h0; data_in_reg[3] <= 32'h0;
      end else if (round_finishing && ctrl_mode_q && !ctrl_op_q) begin
        iv_reg[0] <= data_out_next[0]; iv_reg[1] <= data_out_next[1];
        iv_reg[2] <= data_out_next[2]; iv_reg[3] <= data_out_next[3];
      end else if (round_finishing && ctrl_mode_q && ctrl_op_q) begin
        iv_reg[0] <= latched_data[31:0];   iv_reg[1] <= latched_data[63:32];
        iv_reg[2] <= latched_data[95:64];  iv_reg[3] <= latched_data[127:96];
      end else if (tl_wr_en) begin
        case (tl_addr)
          8'h00: key_reg[0] <= tl_wdata;
          8'h04: key_reg[1] <= tl_wdata;
          8'h08: key_reg[2] <= tl_wdata;
          8'h0c: key_reg[3] <= tl_wdata;
          8'h10: iv_reg[0]  <= tl_wdata;
          8'h14: iv_reg[1]  <= tl_wdata;
          8'h18: iv_reg[2]  <= tl_wdata;
          8'h1c: iv_reg[3]  <= tl_wdata;
          8'h20: data_in_reg[0] <= tl_wdata;
          8'h24: data_in_reg[1] <= tl_wdata;
          8'h28: data_in_reg[2] <= tl_wdata;
          8'h2c: data_in_reg[3] <= tl_wdata;
          8'h40: begin
            ctrl_mode_q <= tl_wdata[0];
            ctrl_op_q   <= tl_wdata[1];
          end
          default: ;
        endcase
      end
    end
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      intr_state_q  <= 1'b0;
      intr_enable_q <= 1'b0;
    end else begin
      if (round_finishing)
        intr_state_q <= 1'b1;
      if (tl_wr_en && (tl_addr == 8'h4c) && tl_wdata[0])
        intr_state_q <= 1'b0;
      if (tl_wr_en && (tl_addr == 8'h50))
        intr_enable_q <= tl_wdata[0];
      if (tl_wr_en && (tl_addr == 8'h54) && tl_wdata[0])
        intr_state_q <= 1'b1;
    end
  end

  assign intr_o  = intr_state_q & intr_enable_q;
  assign alert_o = 1'b0;

  assign status_idle         = (fsm_q == FSM_IDLE) || (fsm_q == FSM_DONE);
  assign status_output_valid = output_valid_q;
  assign status_input_ready  = input_ready_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      latched_key  <= 128'h0;
      latched_data <= 128'h0;
      latched_iv   <= 128'h0;
    end else if (trigger_start && (fsm_q == FSM_IDLE || fsm_q == FSM_DONE)) begin
      latched_key  <= {key_reg[3], key_reg[2], key_reg[1], key_reg[0]};
      latched_data <= {data_in_reg[3], data_in_reg[2], data_in_reg[1], data_in_reg[0]};
      latched_iv   <= {iv_reg[3], iv_reg[2], iv_reg[1], iv_reg[0]};
    end
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      round_key[0]  <= 128'h0; round_key[1]  <= 128'h0; round_key[2]  <= 128'h0;
      round_key[3]  <= 128'h0; round_key[4]  <= 128'h0; round_key[5]  <= 128'h0;
      round_key[6]  <= 128'h0; round_key[7]  <= 128'h0; round_key[8]  <= 128'h0;
      round_key[9]  <= 128'h0; round_key[10] <= 128'h0;
      key_exp_done_q <= 1'b0;
      key_exp_ctr_q  <= 4'd0;
      ke_last_w[0] <= 32'h0; ke_last_w[1] <= 32'h0;
      ke_last_w[2] <= 32'h0; ke_last_w[3] <= 32'h0;
    end else begin
      if (fsm_q == FSM_KEY_EXP && !key_exp_done_q) begin
        if (key_exp_ctr_q == 4'd0) begin
          round_key[0] <= latched_key;
          ke_last_w[0] <= latched_key[31:0];
          ke_last_w[1] <= latched_key[63:32];
          ke_last_w[2] <= latched_key[95:64];
          ke_last_w[3] <= latched_key[127:96];
          key_exp_ctr_q <= 4'd1;
        end else begin : key_exp_step
          logic [31:0] t, w0, w1, w2, w3;
          t  = sub_word(rot_word(ke_last_w[3])) ^ {get_rcon(key_exp_ctr_q - 4'd1), 24'h0};
          w0 = ke_last_w[0] ^ t;
          w1 = ke_last_w[1] ^ w0;
          w2 = ke_last_w[2] ^ w1;
          w3 = ke_last_w[3] ^ w2;
          case (key_exp_ctr_q)
            4'd1:  round_key[1]  <= {w3, w2, w1, w0};
            4'd2:  round_key[2]  <= {w3, w2, w1, w0};
            4'd3:  round_key[3]  <= {w3, w2, w1, w0};
            4'd4:  round_key[4]  <= {w3, w2, w1, w0};
            4'd5:  round_key[5]  <= {w3, w2, w1, w0};
            4'd6:  round_key[6]  <= {w3, w2, w1, w0};
            4'd7:  round_key[7]  <= {w3, w2, w1, w0};
            4'd8:  round_key[8]  <= {w3, w2, w1, w0};
            4'd9:  round_key[9]  <= {w3, w2, w1, w0};
            4'd10: round_key[10] <= {w3, w2, w1, w0};
            default: ;
          endcase
          ke_last_w[0] <= w0;
          ke_last_w[1] <= w1;
          ke_last_w[2] <= w2;
          ke_last_w[3] <= w3;
          if (key_exp_ctr_q == 4'd10)
            key_exp_done_q <= 1'b1;
          else
            key_exp_ctr_q <= key_exp_ctr_q + 4'd1;
        end
      end
      if (trigger_start && (fsm_q == FSM_IDLE || fsm_q == FSM_DONE)) begin
        key_exp_done_q <= 1'b0;
        key_exp_ctr_q  <= 4'd0;
      end
    end
  end

  always_comb begin
    case (round_ctr_q)
      4'd0:  current_rk = ctrl_op_q ? round_key[10] : round_key[0];
      4'd1:  current_rk = ctrl_op_q ? round_key[9]  : round_key[1];
      4'd2:  current_rk = ctrl_op_q ? round_key[8]  : round_key[2];
      4'd3:  current_rk = ctrl_op_q ? round_key[7]  : round_key[3];
      4'd4:  current_rk = ctrl_op_q ? round_key[6]  : round_key[4];
      4'd5:  current_rk = ctrl_op_q ? round_key[5]  : round_key[5];
      4'd6:  current_rk = ctrl_op_q ? round_key[4]  : round_key[6];
      4'd7:  current_rk = ctrl_op_q ? round_key[3]  : round_key[7];
      4'd8:  current_rk = ctrl_op_q ? round_key[2]  : round_key[8];
      4'd9:  current_rk = ctrl_op_q ? round_key[1]  : round_key[9];
      4'd10: current_rk = ctrl_op_q ? round_key[0]  : round_key[10];
      default: current_rk = 128'h0;
    endcase
  end

  function automatic logic [127:0] enc_round(input logic [127:0] s, input logic [127:0] rk, input logic last_round);
    logic [127:0] after_sb, after_sr, after_mc;
    after_sb = sub_bytes_fwd(s);
    after_sr = shift_rows_fwd(after_sb);
    if (last_round)
      return after_sr ^ rk;
    else begin
      after_mc = mix_columns_fwd(after_sr);
      return after_mc ^ rk;
    end
  endfunction

  function automatic logic [127:0] dec_round(input logic [127:0] s, input logic [127:0] rk, input logic last_round);
    logic [127:0] after_isr, after_isb, after_ark;
    after_isr = shift_rows_inv(s);
    after_isb = sub_bytes_inv(after_isr);
    after_ark = after_isb ^ rk;
    if (last_round)
      return after_ark;
    else
      return mix_columns_inv(after_ark);
  endfunction

  always_comb begin
    if (!ctrl_op_q)
      state_nxt = enc_round(state_q, current_rk, (round_ctr_q == 4'd10));
    else
      state_nxt = dec_round(state_q, current_rk, (round_ctr_q == 4'd10));
  end

  assign round_finishing = (fsm_q == FSM_ROUND) && (round_ctr_q == 4'd10);

  always_comb begin
    data_out_next[0] = state_nxt[31:0];
    data_out_next[1] = state_nxt[63:32];
    data_out_next[2] = state_nxt[95:64];
    data_out_next[3] = state_nxt[127:96];
    if (ctrl_op_q && ctrl_mode_q) begin
      data_out_next[0] = state_nxt[31:0]   ^ latched_iv[31:0];
      data_out_next[1] = state_nxt[63:32]  ^ latched_iv[63:32];
      data_out_next[2] = state_nxt[95:64]  ^ latched_iv[95:64];
      data_out_next[3] = state_nxt[127:96] ^ latched_iv[127:96];
    end
    data_out_we = round_finishing;
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      data_out_reg[0] <= 32'h0; data_out_reg[1] <= 32'h0;
      data_out_reg[2] <= 32'h0; data_out_reg[3] <= 32'h0;
    end else if (trigger_dout_clear) begin
      data_out_reg[0] <= 32'h0; data_out_reg[1] <= 32'h0;
      data_out_reg[2] <= 32'h0; data_out_reg[3] <= 32'h0;
    end else if (data_out_we) begin
      data_out_reg[0] <= data_out_next[0]; data_out_reg[1] <= data_out_next[1];
      data_out_reg[2] <= data_out_next[2]; data_out_reg[3] <= data_out_next[3];
    end
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      fsm_q          <= FSM_IDLE;
      round_ctr_q    <= 4'd0;
      output_valid_q <= 1'b0;
      input_ready_q  <= 1'b1;
      state_q        <= 128'h0;
    end else begin
      case (fsm_q)
        FSM_IDLE: begin
          if (trigger_start) begin
            fsm_q          <= FSM_KEY_EXP;
            output_valid_q <= 1'b0;
            input_ready_q  <= 1'b0;
            round_ctr_q    <= 4'd0;
          end
        end

        FSM_KEY_EXP: begin
          if (key_exp_done_q) begin
            fsm_q       <= FSM_INIT;
            round_ctr_q <= 4'd1;
            if (!ctrl_op_q) begin
              if (ctrl_mode_q)
                state_q <= latched_data ^ latched_iv ^ round_key[0];
              else
                state_q <= latched_data ^ round_key[0];
            end else begin
              state_q <= latched_data ^ round_key[NUM_ROUNDS];
            end
          end
        end

        FSM_INIT: begin
          fsm_q <= FSM_ROUND;
        end

        FSM_ROUND: begin
          state_q <= state_nxt;
          if (round_ctr_q < 4'd10) begin
            round_ctr_q <= round_ctr_q + 4'd1;
          end else begin
            fsm_q          <= FSM_DONE;
            output_valid_q <= 1'b1;
            input_ready_q  <= 1'b1;
          end
        end

        FSM_DONE: begin
          if (trigger_start) begin
            fsm_q          <= FSM_KEY_EXP;
            output_valid_q <= 1'b0;
            input_ready_q  <= 1'b0;
            round_ctr_q    <= 4'd0;
          end
        end

        default: begin
          fsm_q <= FSM_IDLE;
        end
      endcase
    end
  end

endmodule
