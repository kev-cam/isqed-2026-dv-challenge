//      // verilator_coverage annotation
        import dv_common_pkg::*;
        
        module sentinel_hmac (
 018434   input  logic        clk_i,
 000037   input  logic        rst_ni,
        
 006673   input  logic        tl_a_valid_i,
 003981   output logic        tl_a_ready_o,
~004715   input  logic [2:0]  tl_a_opcode_i,
~005731   input  logic [31:0] tl_a_address_i,
 001000   input  logic [31:0] tl_a_data_i,
 000037   input  logic [3:0]  tl_a_mask_i,
%000003   input  logic [7:0]  tl_a_source_i,
~000037   input  logic [1:0]  tl_a_size_i,
        
 006673   output logic        tl_d_valid_o,
 003981   input  logic        tl_d_ready_i,
~001958   output logic [2:0]  tl_d_opcode_o,
 003766   output logic [31:0] tl_d_data_o,
%000003   output logic [7:0]  tl_d_source_o,
%000009   output logic        tl_d_error_o,
        
%000004   output logic [2:0]  intr_o,
%000000   output logic        alert_o
        );
        
          localparam int FifoDepth = 32;
        
 000944   function automatic logic [31:0] h_init(input int idx);
 000944     logic [31:0] rom [0:7];
 000944     rom[0] = 32'h6a09e667;
 000944     rom[1] = 32'hbb67ae85;
 000944     rom[2] = 32'h3c6ef372;
 000944     rom[3] = 32'ha54ff53a;
 000944     rom[4] = 32'h510e527f;
 000944     rom[5] = 32'h9b05688c;
 000944     rom[6] = 32'h1f83d9ab;
 000944     rom[7] = 32'h5be0cd19;
 000944     return rom[idx];
          endfunction
        
%000001   function automatic logic [31:0] k_const(input int idx);
%000001     logic [31:0] rom [0:63];
%000001     rom[0] = 32'h428a2f98;
%000001     rom[1] = 32'h71374491;
%000001     rom[2] = 32'hb5c0fbcf;
%000001     rom[3] = 32'he9b5dba5;
%000001     rom[4] = 32'h3956c25b;
%000001     rom[5] = 32'h59f111f1;
%000001     rom[6] = 32'h923f82a4;
%000001     rom[7] = 32'hab1c5ed5;
%000001     rom[8] = 32'hd807aa98;
%000001     rom[9] = 32'h12835b01;
%000001     rom[10] = 32'h243185be;
%000001     rom[11] = 32'h550c7dc3;
%000001     rom[12] = 32'h72be5d74;
%000001     rom[13] = 32'h80deb1fe;
%000001     rom[14] = 32'h9bdc06a7;
%000001     rom[15] = 32'hc19bf174;
%000001     rom[16] = 32'he49b69c1;
%000001     rom[17] = 32'hefbe4786;
%000001     rom[18] = 32'h0fc19dc6;
%000001     rom[19] = 32'h240ca1cc;
%000001     rom[20] = 32'h2de92c6f;
%000001     rom[21] = 32'h4a7484aa;
%000001     rom[22] = 32'h5cb0a9dc;
%000001     rom[23] = 32'h76f988da;
%000001     rom[24] = 32'h983e5152;
%000001     rom[25] = 32'ha831c66d;
%000001     rom[26] = 32'hb00327c8;
%000001     rom[27] = 32'hbf597fc7;
%000001     rom[28] = 32'hc6e00bf3;
%000001     rom[29] = 32'hd5a79147;
%000001     rom[30] = 32'h06ca6351;
%000001     rom[31] = 32'h14292967;
%000001     rom[32] = 32'h27b70a85;
%000001     rom[33] = 32'h2e1b2138;
%000001     rom[34] = 32'h4d2c6dfc;
%000001     rom[35] = 32'h53380d13;
%000001     rom[36] = 32'h650a7354;
%000001     rom[37] = 32'h766a0abb;
%000001     rom[38] = 32'h81c2c92e;
%000001     rom[39] = 32'h92722c85;
%000001     rom[40] = 32'ha2bfe8a1;
%000001     rom[41] = 32'ha81a664b;
%000001     rom[42] = 32'hc24b8b70;
%000001     rom[43] = 32'hc76c51a3;
%000001     rom[44] = 32'hd192e819;
%000001     rom[45] = 32'hd6990624;
%000001     rom[46] = 32'hf40e3585;
%000001     rom[47] = 32'h106aa070;
%000001     rom[48] = 32'h19a4c116;
%000001     rom[49] = 32'h1e376c08;
%000001     rom[50] = 32'h2748774c;
%000001     rom[51] = 32'h34b0bcb5;
%000001     rom[52] = 32'h391c0cb3;
%000001     rom[53] = 32'h4ed8aa4a;
%000001     rom[54] = 32'h5b9cca4f;
%000001     rom[55] = 32'h682e6ff3;
%000001     rom[56] = 32'h748f82ee;
%000001     rom[57] = 32'h78a5636f;
%000001     rom[58] = 32'h84c87814;
%000001     rom[59] = 32'h8cc70208;
%000001     rom[60] = 32'h90befffa;
%000001     rom[61] = 32'ha4506ceb;
%000001     rom[62] = 32'hbef9a3f7;
%000001     rom[63] = 32'hc67178f2;
%000001     return rom[idx];
          endfunction
        
%000001   function automatic logic [31:0] sigma0(input logic [31:0] x);
%000001     return ({x[6:0], x[31:7]} ^ {x[17:0], x[31:18]} ^ (x >> 3));
          endfunction
        
%000001   function automatic logic [31:0] sigma1(input logic [31:0] x);
%000001     return ({x[16:0], x[31:17]} ^ {x[18:0], x[31:19]} ^ (x >> 10));
          endfunction
        
%000001   function automatic logic [31:0] big_sigma0(input logic [31:0] x);
%000001     return ({x[1:0], x[31:2]} ^ {x[12:0], x[31:13]} ^ {x[21:0], x[31:22]});
          endfunction
        
%000001   function automatic logic [31:0] big_sigma1(input logic [31:0] x);
%000001     return ({x[5:0], x[31:6]} ^ {x[10:0], x[31:11]} ^ {x[24:0], x[31:25]});
          endfunction
        
%000001   function automatic logic [31:0] ch_fn(input logic [31:0] e_v, f_v, g_v);
%000001     return ((e_v & f_v) ^ (~e_v & g_v));
          endfunction
        
%000001   function automatic logic [31:0] maj_fn(input logic [31:0] a_v, b_v, c_v);
%000001     return ((a_v & b_v) ^ (a_v & c_v) ^ (b_v & c_v));
          endfunction
        
 000241   function automatic logic [31:0] endian_swap32(input logic [31:0] d);
 000241     return {d[7:0], d[15:8], d[23:16], d[31:24]};
          endfunction
        
          typedef enum logic [3:0] {
            ST_IDLE,
            ST_HMAC_IPAD,
            ST_SHA_WAIT_BLOCK,
            ST_SHA_ROUND,
            ST_SHA_DONE_BLOCK,
            ST_PAD_FILL,
            ST_PAD_LENGTH,
            ST_HMAC_INNER_DONE,
            ST_HMAC_OPAD,
            ST_HMAC_OUTER_MSG,
            ST_HMAC_OUTER_PAD,
            ST_HMAC_OUTER_LEN,
            ST_DONE
          } state_e;
        
 000318   state_e state_q, state_d;
        
 000012   logic        cfg_hmac_en;
 000027   logic        cfg_sha_en;
%000008   logic        cfg_endian_swap;
%000005   logic        cfg_digest_swap;
        
 000089   logic        cmd_hash_start;
%000006   logic        cmd_hash_process;
 000089   logic        cmd_hash_stop;
        
%000005   logic        wipe_secret;
        
~000018   logic [31:0] key_reg [8];
 000034   logic [31:0] digest_reg [8];
~000641   logic [31:0] msg_len_lo;
%000000   logic [31:0] msg_len_hi;
        
~000088   logic [2:0]  intr_state;
%000004   logic [2:0]  intr_enable;
        
          logic [31:0] fifo_mem [FifoDepth];
 000641   logic [5:0]  fifo_wptr;
~000320   logic [5:0]  fifo_rptr;
 000880   logic [5:0]  fifo_count;
 000015   logic        fifo_full;
 000486   logic        fifo_empty;
 001267   logic        fifo_push;
 000457   logic        fifo_pop;
 000658   logic [31:0] fifo_wdata;
 000322   logic [31:0] fifo_rdata;
 000486   logic        fifo_was_empty;
        
          logic [31:0] block_reg [16];
 000320   logic [3:0]  block_idx;
 000028   logic        block_ready;
        
 000110   logic [31:0] h_reg [8];
 003460   logic [31:0] a_val, b_val, c_val, d_val, e_val, f_val, g_val, h_val;
 006528   logic [6:0]  round_cnt;
          logic [31:0] w_reg [16];
 002743   logic [31:0] w_cur;
        
 000085   logic        hash_stop_pending;
%000000   logic        hash_process_pending;
~000013   logic [31:0] inner_digest [8];
%000004   logic        pad_extra_pending;
        
          logic [31:0] pad_block [16];
        
~000641   logic [63:0] total_msg_bits;
        
 006673   logic        tl_req_valid;
 001957   logic        tl_is_write;
 004715   logic        tl_is_read;
~005731   logic [31:0] tl_addr;
 001000   logic [31:0] tl_wdata;
 000037   logic [3:0]  tl_wmask;
 003766   logic [31:0] tl_rdata;
%000009   logic        tl_err;
 006673   logic        tl_resp_valid;
        
 000204   logic        sha_start_block;
        
 000085   logic        returning_from_pad;
 000029   logic        returning_from_hmac_ipad;
 000029   logic        returning_from_opad;
 000029   logic        returning_from_outer_msg;
%000000   logic        returning_from_outer_pad;
        
 000320   logic [3:0]  pad_start_word;
 000032   logic        pad_needs_extra_block;
~000641   logic [63:0] pad_total_bits;
        
          assign tl_a_ready_o = tl_d_ready_i;
        
          assign tl_req_valid = tl_a_valid_i & tl_a_ready_o;
          assign tl_is_write  = tl_req_valid & (tl_a_opcode_i == 3'd0);
          assign tl_is_read   = tl_req_valid & (tl_a_opcode_i == 3'd4);
          assign tl_addr      = tl_a_address_i;
          assign tl_wdata     = tl_a_data_i;
          assign tl_wmask     = tl_a_mask_i;
        
          assign tl_resp_valid = tl_req_valid;
        
          assign tl_d_valid_o  = tl_resp_valid;
 081388   assign tl_d_opcode_o = tl_is_write ? 3'd0 : 3'd1;
          assign tl_d_data_o   = tl_rdata;
          assign tl_d_source_o = tl_a_source_i;
          assign tl_d_error_o  = tl_err;
        
          assign fifo_count = fifo_wptr - fifo_rptr;
          assign fifo_full  = (fifo_count == FifoDepth[5:0]);
          assign fifo_empty = (fifo_count == 6'd0);
          assign fifo_rdata = fifo_mem[fifo_rptr[4:0]];
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       fifo_wptr <= 6'd0;
 000089     end else if (cmd_hash_start) begin
 000089       fifo_wptr <= 6'd0;
%000005     end else if (wipe_secret) begin
%000005       fifo_wptr <= 6'd0;
 016913     end else if (fifo_push && !fifo_full) begin
 001242       fifo_mem[fifo_wptr[4:0]] <= fifo_wdata;
 001242       fifo_wptr <= fifo_wptr + 6'd1;
            end
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       fifo_rptr <= 6'd0;
 000089     end else if (cmd_hash_start) begin
 000089       fifo_rptr <= 6'd0;
%000005     end else if (wipe_secret) begin
%000005       fifo_rptr <= 6'd0;
 017535     end else if (fifo_pop && !fifo_empty) begin
 000620       fifo_rptr <= fifo_rptr + 6'd1;
            end
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       fifo_was_empty <= 1'b1;
 018249     end else begin
 018249       fifo_was_empty <= fifo_empty;
            end
          end
        
 000476   logic intr_fifo_empty_pulse;
          assign intr_fifo_empty_pulse = fifo_empty & ~fifo_was_empty;
        
 109643   always_comb begin
 109643     cmd_hash_start   = 1'b0;
 109643     cmd_hash_process = 1'b0;
 109643     cmd_hash_stop    = 1'b0;
 109643     wipe_secret      = 1'b0;
 109643     fifo_push        = 1'b0;
 109643     fifo_wdata       = 32'd0;
 109643     tl_rdata         = 32'd0;
 109643     tl_err           = 1'b0;
        
 097901     if (tl_is_write) begin
 011742       case (tl_addr[7:0])
 001056         8'h04: begin
 000534           if (tl_wdata[0]) cmd_hash_start   = 1'b1;
 001020           if (tl_wdata[1]) cmd_hash_process = 1'b1;
 000534           if (tl_wdata[2]) cmd_hash_stop    = 1'b1;
                end
 000042         8'h0C: begin
 000030           if (tl_wdata[0]) wipe_secret = 1'b1;
                end
 007602         8'h64: begin
 007602           fifo_push = 1'b1;
 011426           fifo_wdata = cfg_endian_swap ? endian_swap32(tl_wdata) : tl_wdata;
                end
 003042         default: ;
              endcase
            end
        
 081353     if (tl_is_read) begin
 028290       case (tl_addr[7:0])
 000090         8'h00: tl_rdata = {28'd0, cfg_digest_swap, cfg_endian_swap, cfg_sha_en, cfg_hmac_en};
 000030         8'h04: tl_rdata = 32'd0;
 023134         8'h08: tl_rdata = {23'd0, (state_q == ST_IDLE || state_q == ST_DONE), fifo_count, fifo_empty, fifo_full};
%000006         8'h0C: tl_rdata = 32'd0;
 000060         8'h10: tl_rdata = 32'd0;
 000012         8'h14: tl_rdata = 32'd0;
 000012         8'h18: tl_rdata = 32'd0;
 000012         8'h1C: tl_rdata = 32'd0;
 000012         8'h20: tl_rdata = 32'd0;
 000012         8'h24: tl_rdata = 32'd0;
 000012         8'h28: tl_rdata = 32'd0;
 000012         8'h2C: tl_rdata = 32'd0;
 026562         8'h30: tl_rdata = cfg_digest_swap ? endian_swap32(digest_reg[0]) : digest_reg[0];
 026562         8'h34: tl_rdata = cfg_digest_swap ? endian_swap32(digest_reg[1]) : digest_reg[1];
 026562         8'h38: tl_rdata = cfg_digest_swap ? endian_swap32(digest_reg[2]) : digest_reg[2];
 026562         8'h3C: tl_rdata = cfg_digest_swap ? endian_swap32(digest_reg[3]) : digest_reg[3];
 026562         8'h40: tl_rdata = cfg_digest_swap ? endian_swap32(digest_reg[4]) : digest_reg[4];
 026562         8'h44: tl_rdata = cfg_digest_swap ? endian_swap32(digest_reg[5]) : digest_reg[5];
 026562         8'h48: tl_rdata = cfg_digest_swap ? endian_swap32(digest_reg[6]) : digest_reg[6];
 026562         8'h4C: tl_rdata = cfg_digest_swap ? endian_swap32(digest_reg[7]) : digest_reg[7];
 000042         8'h50: tl_rdata = msg_len_lo;
 000024         8'h54: tl_rdata = msg_len_hi;
 023664         8'h58: tl_rdata = {29'd0, intr_state};
 000030         8'h5C: tl_rdata = {29'd0, intr_enable};
%000006         8'h60: tl_rdata = 32'd0;
%000006         8'h64: tl_rdata = 32'd0;
 000048         default: begin
 000048           tl_rdata = 32'd0;
 000048           tl_err   = 1'b1;
                end
              endcase
            end
        
~109637     if (tl_req_valid && !tl_is_write && !tl_is_read) begin
%000006       tl_err = 1'b1;
            end
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       cfg_hmac_en     <= 1'b0;
 000221       cfg_sha_en      <= 1'b0;
 000221       cfg_endian_swap <= 1'b0;
 000221       cfg_digest_swap <= 1'b0;
 018157     end else if (tl_is_write && tl_addr[7:0] == 8'h00) begin
 000092       cfg_hmac_en     <= tl_wdata[0];
 000092       cfg_sha_en      <= tl_wdata[1];
 000092       cfg_endian_swap <= tl_wdata[2];
 000092       cfg_digest_swap <= tl_wdata[3];
            end
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 001768       for (int i = 0; i < 8; i++) key_reg[i] <= 32'd0;
%000005     end else if (wipe_secret) begin
~000040       for (int i = 0; i < 8; i++) key_reg[i] <= 32'd0;
 016292     end else if (tl_is_write) begin
 001952       case (tl_addr[7:0])
 000040         8'h10: key_reg[0] <= tl_wdata;
 000032         8'h14: key_reg[1] <= tl_wdata;
 000032         8'h18: key_reg[2] <= tl_wdata;
 000032         8'h1C: key_reg[3] <= tl_wdata;
 000032         8'h20: key_reg[4] <= tl_wdata;
 000032         8'h24: key_reg[5] <= tl_wdata;
 000032         8'h28: key_reg[6] <= tl_wdata;
 000032         8'h2C: key_reg[7] <= tl_wdata;
 001688         default: ;
              endcase
            end
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       intr_state <= 3'd0;
 018249     end else begin
 018164       if (state_q != ST_DONE && state_d == ST_DONE)
 000085         intr_state[0] <= 1'b1;
 017774       if (intr_fifo_empty_pulse)
 000475         intr_state[1] <= 1'b1;
        
~018242       if (tl_is_write && tl_addr[7:0] == 8'h60) begin
%000007         intr_state <= intr_state | tl_wdata[2:0];
              end
        
 018157       if (tl_is_write && tl_addr[7:0] == 8'h58) begin
 000092         intr_state <= intr_state & ~tl_wdata[2:0];
              end
            end
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       intr_enable <= 3'd0;
~018243     end else if (tl_is_write && tl_addr[7:0] == 8'h5C) begin
%000006       intr_enable <= tl_wdata[2:0];
            end
          end
        
          assign intr_o = intr_state & intr_enable;
          assign alert_o = 1'b0;
        
          assign total_msg_bits = {msg_len_hi, msg_len_lo};
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       msg_len_lo <= 32'd0;
 000221       msg_len_hi <= 32'd0;
 000089     end else if (cmd_hash_start) begin
 000089       msg_len_lo <= 32'd0;
 000089       msg_len_hi <= 32'd0;
 016918     end else if (fifo_push && !fifo_full) begin
 001242       {msg_len_hi, msg_len_lo} <= {msg_len_hi, msg_len_lo} + 64'd32;
            end
          end
        
 002462   logic [31:0] w_next;
%000001   always_comb begin
%000001     w_next = sigma1(w_reg[14]) + w_reg[9] + sigma0(w_reg[1]) + w_reg[0];
          end
        
 109643   always_comb begin
 083586     if (round_cnt < 7'd16)
 026057       w_cur = w_reg[round_cnt[3:0]];
            else
 083586       w_cur = w_reg[15];
          end
        
 003409   logic [31:0] t1, t2;
%000001   always_comb begin
%000001     t1 = h_val + big_sigma1(e_val) + ch_fn(e_val, f_val, g_val) + k_const(round_cnt[5:0]) + w_cur;
%000001     t2 = big_sigma0(a_val) + maj_fn(a_val, b_val, c_val);
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       state_q <= ST_IDLE;
 018249     end else begin
 018249       state_q <= state_d;
            end
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       hash_stop_pending    <= 1'b0;
 000221       hash_process_pending <= 1'b0;
 018249     end else begin
 018160       if (cmd_hash_start) begin
 000089         hash_stop_pending    <= 1'b0;
 000089         hash_process_pending <= 1'b0;
 018160       end else begin
 018075         if (cmd_hash_stop)    hash_stop_pending    <= 1'b1;
~018158         if (cmd_hash_process) hash_process_pending <= 1'b1;
~018071         if (state_d == ST_PAD_FILL || state_d == ST_PAD_LENGTH)
 000089           hash_stop_pending <= 1'b0;
 018132         if (state_d == ST_SHA_ROUND && state_q == ST_SHA_WAIT_BLOCK && !hash_stop_pending)
 000028           hash_process_pending <= 1'b0;
              end
            end
          end
        
 109643   always_comb begin
 109643     pad_start_word = block_idx;
 055759     if (cfg_hmac_en)
 055759       pad_total_bits = total_msg_bits + 64'd512;
            else
 053884       pad_total_bits = total_msg_bits;
 109643     pad_needs_extra_block = (pad_start_word >= 4'd14);
          end
        
 109643   always_comb begin
 1754288     for (int i = 0; i < 16; i++) pad_block[i] = 32'd0;
        
 1754288     for (int i = 0; i < 16; i++) begin
 1619573       if (i[3:0] < pad_start_word)
 134715         pad_block[i] = block_reg[i];
            end
        
~109643     if (pad_start_word < 4'd16) begin
%000000       pad_block[pad_start_word] = 32'h80000000;
            end
        
 105691     if (!pad_needs_extra_block) begin
 105691       pad_block[14] = pad_total_bits[63:32];
 105691       pad_block[15] = pad_total_bits[31:0];
            end
          end
        
          logic [31:0] pad_len_block [16];
 109643   always_comb begin
 1535002     for (int i = 0; i < 14; i++) pad_len_block[i] = 32'd0;
 109643     pad_len_block[14] = pad_total_bits[63:32];
 109643     pad_len_block[15] = pad_total_bits[31:0];
          end
        
          logic [31:0] ipad_block [16];
          logic [31:0] opad_block [16];
 109643   always_comb begin
 877144     for (int i = 0; i < 8; i++) begin
 877144       ipad_block[i] = key_reg[i] ^ 32'h36363636;
 877144       opad_block[i] = key_reg[i] ^ 32'h5c5c5c5c;
            end
 877144     for (int i = 8; i < 16; i++) begin
 877144       ipad_block[i] = 32'h36363636;
 877144       opad_block[i] = 32'h5c5c5c5c;
            end
          end
        
          logic [31:0] outer_msg_block [16];
%000001   logic [63:0] hmac_outer_total_bits;
 109643   always_comb begin
 109643     hmac_outer_total_bits = 64'd768;
 877144     for (int i = 0; i < 8; i++)
 877144       outer_msg_block[i] = inner_digest[i];
 109643     outer_msg_block[8]  = 32'h80000000;
 548215     for (int i = 9; i < 14; i++)
 548215       outer_msg_block[i] = 32'd0;
 109643     outer_msg_block[14] = hmac_outer_total_bits[63:32];
 109643     outer_msg_block[15] = hmac_outer_total_bits[31:0];
          end
        
 109643   always_comb begin
 109643     state_d = state_q;
 109643     sha_start_block = 1'b0;
        
 109643     case (state_q)
 004669       ST_IDLE: begin
 109109         if (cmd_hash_start && cfg_sha_en) begin
 000100           if (cfg_hmac_en)
 000025             state_d = ST_HMAC_IPAD;
                  else
 000100             state_d = ST_SHA_WAIT_BLOCK;
                end
              end
        
 000174       ST_HMAC_IPAD: begin
 000174         sha_start_block = 1'b1;
 000174         state_d = ST_SHA_ROUND;
              end
        
 010176       ST_SHA_WAIT_BLOCK: begin
 000510         if (hash_stop_pending) begin
 000510           state_d = ST_PAD_FILL;
 009500         end else if (block_ready) begin
 000166           sha_start_block = 1'b1;
 000166           state_d = ST_SHA_ROUND;
                end
              end
        
 078004       ST_SHA_ROUND: begin
 076786         if (round_cnt == 7'd63) begin
 001218           state_d = ST_SHA_DONE_BLOCK;
                end
              end
        
 001218       ST_SHA_DONE_BLOCK: begin
 000024         if (pad_extra_pending) begin
 000024           state_d = ST_PAD_LENGTH;
 000726         end else if (returning_from_pad && !cfg_hmac_en) begin
 000336           state_d = ST_DONE;
 000684         end else if (returning_from_pad && cfg_hmac_en) begin
 000174           state_d = ST_HMAC_INNER_DONE;
 000174         end else if (returning_from_hmac_ipad) begin
 000174           state_d = ST_SHA_WAIT_BLOCK;
 000174         end else if (returning_from_opad) begin
 000174           state_d = ST_HMAC_OUTER_MSG;
 000174         end else if (returning_from_outer_msg) begin
 000174           state_d = ST_DONE;
~000162         end else if (returning_from_outer_pad) begin
%000000           state_d = ST_HMAC_OUTER_LEN;
 000162         end else begin
 000162           state_d = ST_SHA_WAIT_BLOCK;
                end
              end
        
 000510       ST_PAD_FILL: begin
 000510         sha_start_block = 1'b1;
 000510         state_d = ST_SHA_ROUND;
              end
        
 000024       ST_PAD_LENGTH: begin
 000024         sha_start_block = 1'b1;
 000024         state_d = ST_SHA_ROUND;
              end
        
 000174       ST_HMAC_INNER_DONE: begin
 000174         state_d = ST_HMAC_OPAD;
              end
        
 000174       ST_HMAC_OPAD: begin
 000174         sha_start_block = 1'b1;
 000174         state_d = ST_SHA_ROUND;
              end
        
 000174       ST_HMAC_OUTER_MSG: begin
 000174         sha_start_block = 1'b1;
 000174         state_d = ST_SHA_ROUND;
              end
        
%000000       ST_HMAC_OUTER_PAD: begin
%000000         sha_start_block = 1'b1;
%000000         state_d = ST_SHA_ROUND;
              end
        
%000000       ST_HMAC_OUTER_LEN: begin
%000000         sha_start_block = 1'b1;
%000000         state_d = ST_SHA_ROUND;
              end
        
 014346       ST_DONE: begin
 109109         if (cmd_hash_start && cfg_sha_en) begin
 000180           if (cfg_hmac_en)
 000120             state_d = ST_HMAC_IPAD;
                  else
 000180             state_d = ST_SHA_WAIT_BLOCK;
                end
              end
        
%000000       default: state_d = ST_IDLE;
            endcase
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       returning_from_pad       <= 1'b0;
 000221       returning_from_hmac_ipad <= 1'b0;
 000221       returning_from_opad      <= 1'b0;
 000221       returning_from_outer_msg <= 1'b0;
 000221       returning_from_outer_pad <= 1'b0;
 000221       pad_extra_pending        <= 1'b0;
 018249     end else begin
 018160       if (cmd_hash_start) begin
 000089         returning_from_pad       <= 1'b0;
 000089         returning_from_hmac_ipad <= 1'b0;
 000089         returning_from_opad      <= 1'b0;
 000089         returning_from_outer_msg <= 1'b0;
 000089         returning_from_outer_pad <= 1'b0;
 000089         pad_extra_pending        <= 1'b0;
              end
        
 000085       if (state_q == ST_PAD_FILL) begin
~000081         if (pad_needs_extra_block) begin
%000004           returning_from_pad <= 1'b0;
%000004           pad_extra_pending  <= 1'b1;
 000081         end else begin
 000081           returning_from_pad <= 1'b1;
                end
%000004       end else if (state_q == ST_PAD_LENGTH) begin
%000004         returning_from_pad <= 1'b1;
%000004         pad_extra_pending  <= 1'b0;
 018075       end else if (state_q == ST_SHA_DONE_BLOCK && returning_from_pad) begin
 000085         returning_from_pad <= 1'b0;
              end
        
~018245       if (state_q == ST_SHA_DONE_BLOCK && pad_extra_pending)
%000004         pad_extra_pending <= 1'b0;
        
 000029       if (state_q == ST_HMAC_IPAD)
 000029         returning_from_hmac_ipad <= 1'b1;
 018191       else if (state_q == ST_SHA_DONE_BLOCK && returning_from_hmac_ipad)
 000029         returning_from_hmac_ipad <= 1'b0;
        
 000029       if (state_q == ST_HMAC_OPAD)
 000029         returning_from_opad <= 1'b1;
 018191       else if (state_q == ST_SHA_DONE_BLOCK && returning_from_opad)
 000029         returning_from_opad <= 1'b0;
        
 000029       if (state_q == ST_HMAC_OUTER_MSG)
 000029         returning_from_outer_msg <= 1'b1;
 018191       else if (state_q == ST_SHA_DONE_BLOCK && returning_from_outer_msg)
 000029         returning_from_outer_msg <= 1'b0;
        
%000000       if (state_q == ST_HMAC_OUTER_PAD)
%000000         returning_from_outer_pad <= 1'b1;
~018249       else if (state_q == ST_SHA_DONE_BLOCK && returning_from_outer_pad)
%000000         returning_from_outer_pad <= 1'b0;
            end
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 000221       block_idx   <= 4'd0;
 000221       block_ready <= 1'b0;
 018249     end else begin
 000089       if (cmd_hash_start) begin
 000089         block_idx   <= 4'd0;
 000089         block_ready <= 1'b0;
 000204       end else if (state_q == ST_SHA_DONE_BLOCK) begin
 000204         block_idx   <= 4'd0;
 000204         block_ready <= 1'b0;
 017336       end else if (state_q == ST_SHA_WAIT_BLOCK && !fifo_empty && !block_ready && !hash_stop_pending) begin
 000620         block_reg[block_idx] <= fifo_rdata;
 000620         block_idx <= block_idx + 4'd1;
 000592         if (block_idx == 4'd15) block_ready <= 1'b1;
              end
            end
          end
        
          assign fifo_pop = (state_q == ST_SHA_WAIT_BLOCK && !fifo_empty && !block_ready && !hash_stop_pending);
        
 003594   logic [31:0] final_h [8];
 109643   always_comb begin
 877144     for (int i = 0; i < 8; i++) begin
 877144       case (i)
 109643         0: final_h[i] = h_reg[0] + a_val;
 109643         1: final_h[i] = h_reg[1] + b_val;
 109643         2: final_h[i] = h_reg[2] + c_val;
 109643         3: final_h[i] = h_reg[3] + d_val;
 109643         4: final_h[i] = h_reg[4] + e_val;
 109643         5: final_h[i] = h_reg[5] + f_val;
 109643         6: final_h[i] = h_reg[6] + g_val;
 109643         default: final_h[i] = h_reg[7] + h_val;
              endcase
            end
          end
        
 018470   always_ff @(posedge clk_i or negedge rst_ni) begin
 018249     if (!rst_ni) begin
 001768       for (int i = 0; i < 8; i++) h_reg[i] <= 32'd0;
 000221       a_val <= 32'd0; b_val <= 32'd0; c_val <= 32'd0; d_val <= 32'd0;
 000221       e_val <= 32'd0; f_val <= 32'd0; g_val <= 32'd0; h_val <= 32'd0;
 000221       round_cnt <= 7'd0;
 003536       for (int i = 0; i < 16; i++) w_reg[i] <= 32'd0;
 001768       for (int i = 0; i < 8; i++) digest_reg[i] <= 32'd0;
 001768       for (int i = 0; i < 8; i++) inner_digest[i] <= 32'd0;
 018249     end else begin
 018160       if (cmd_hash_start) begin
 000712         for (int i = 0; i < 8; i++) h_reg[i] <= h_init(i);
              end
        
~018244       if (wipe_secret) begin
~000040         for (int i = 0; i < 8; i++) h_reg[i] <= 32'd0;
~000080         for (int i = 0; i < 16; i++) w_reg[i] <= 32'd0;
~000040         for (int i = 0; i < 8; i++) digest_reg[i] <= 32'd0;
%000005         a_val <= 32'd0; b_val <= 32'd0; c_val <= 32'd0; d_val <= 32'd0;
%000005         e_val <= 32'd0; f_val <= 32'd0; g_val <= 32'd0; h_val <= 32'd0;
              end
        
 018045       if (sha_start_block) begin
 000204         round_cnt <= 7'd0;
 000204         a_val <= h_reg[0]; b_val <= h_reg[1]; c_val <= h_reg[2]; d_val <= h_reg[3];
 000204         e_val <= h_reg[4]; f_val <= h_reg[5]; g_val <= h_reg[6]; h_val <= h_reg[7];
        
 000029         if (state_q == ST_HMAC_IPAD) begin
 000464           for (int i = 0; i < 16; i++) w_reg[i] <= ipad_block[i];
 000029         end else if (state_q == ST_HMAC_OPAD) begin
 000464           for (int i = 0; i < 16; i++) w_reg[i] <= opad_block[i];
 000029         end else if (state_q == ST_HMAC_OUTER_MSG) begin
 000464           for (int i = 0; i < 16; i++) w_reg[i] <= outer_msg_block[i];
 000085         end else if (state_q == ST_PAD_FILL) begin
 001360           for (int i = 0; i < 16; i++) w_reg[i] <= pad_block[i];
~000028         end else if (state_q == ST_PAD_LENGTH) begin
~000064           for (int i = 0; i < 16; i++) w_reg[i] <= pad_len_block[i];
 000028         end else begin
 000448           for (int i = 0; i < 16; i++) w_reg[i] <= block_reg[i];
                end
              end
        
 013056       if (state_q == ST_SHA_ROUND) begin
 013056         h_val <= g_val;
 013056         g_val <= f_val;
 013056         f_val <= e_val;
 013056         e_val <= d_val + t1;
 013056         d_val <= c_val;
 013056         c_val <= b_val;
 013056         b_val <= a_val;
 013056         a_val <= t1 + t2;
        
 009996         if (round_cnt >= 7'd15) begin
 149940           for (int i = 0; i < 15; i++) w_reg[i] <= w_reg[i+1];
 009996           w_reg[15] <= w_next;
                end
        
 013056         round_cnt <= round_cnt + 7'd1;
              end
        
 018045       if (state_q == ST_SHA_DONE_BLOCK) begin
 000204         h_reg[0] <= h_reg[0] + a_val;
 000204         h_reg[1] <= h_reg[1] + b_val;
 000204         h_reg[2] <= h_reg[2] + c_val;
 000204         h_reg[3] <= h_reg[3] + d_val;
 000204         h_reg[4] <= h_reg[4] + e_val;
 000204         h_reg[5] <= h_reg[5] + f_val;
 000204         h_reg[6] <= h_reg[6] + g_val;
 000204         h_reg[7] <= h_reg[7] + h_val;
              end
        
 018164       if (state_q == ST_SHA_DONE_BLOCK && returning_from_pad) begin
 000056         if (cfg_hmac_en) begin
 000232           for (int i = 0; i < 8; i++)
 000232             inner_digest[i] <= final_h[i];
 000056         end else begin
 000448           for (int i = 0; i < 8; i++)
 000448             digest_reg[i] <= final_h[i];
                end
              end
        
 018220       if (state_q == ST_SHA_DONE_BLOCK && returning_from_outer_msg) begin
 000232         for (int i = 0; i < 8; i++)
 000232           digest_reg[i] <= final_h[i];
              end
        
 018220       if (state_q == ST_HMAC_INNER_DONE) begin
 000232         for (int i = 0; i < 8; i++) h_reg[i] <= h_init(i);
              end
            end
          end
        
        endmodule
        
