// Simulation with order: a=00, b=01, c=10, d=11. Target 0 is the left bit
module tb_hadamard;
    typedef logic signed [15:0] amp_t;
    localparam amp_t ONE = 16384;
    localparam amp_t H = 11585;
    logic target;
    amp_t a_re, a_im, b_re, b_im, c_re, c_im, d_re, d_im;
    amp_t a_re_out, a_im_out, b_re_out, b_im_out;
    amp_t c_re_out, c_im_out, d_re_out, d_im_out;
    int tests = 0;
    int failures = 0;

    // connect the signals above to the identically named ports in hadamard.sv
    hadamard dut (.*);

    task automatic drive(input logic which,
                         input amp_t ar, ai, br, bi, cr, ci, dr, di);
        target = which;
        {a_re, a_im, b_re, b_im, c_re, c_im, d_re, d_im}
            = {ar, ai, br, bi, cr, ci, dr, di};
        #1;
    endtask

    task automatic check_state(input string label,
                               input amp_t ar, ai, br, bi, cr, ci, dr, di);
        tests++;
        if ({a_re_out, a_im_out, b_re_out, b_im_out,
             c_re_out, c_im_out, d_re_out, d_im_out}
             !== {ar, ai, br, bi, cr, ci, dr, di}) begin
            failures++;
            $display("FAIL %s (target=%0d)", label, target);
            $display("  expected (re,im): a=(%0d,%0d) b=(%0d,%0d) c=(%0d,%0d) d=(%0d,%0d)",
                     ar, ai, br, bi, cr, ci, dr, di);
            $display("  actual   (re,im): a=(%0d,%0d) b=(%0d,%0d) c=(%0d,%0d) d=(%0d,%0d)",
                     a_re_out, a_im_out, b_re_out, b_im_out,
                     c_re_out, c_im_out, d_re_out, d_im_out);
        end else begin
            $display("PASS %s", label);
        end
    endtask

    initial begin
        // arguments after the target or label are four (real, imaginary) pairs
        drive(0, ONE,0, 0,0, 0,0, 0,0);
        check_state("H0 |00>", H,0, 0,0, H,0, 0,0);
        drive(0, 0,0, ONE,0, 0,0, 0,0);
        check_state("H0 |01>", 0,0, H,0, 0,0, H,0);
        drive(0, 0,0, 0,0, ONE,0, 0,0);
        check_state("H0 |10>", H,0, 0,0, -H,0, 0,0);
        drive(0, 0,0, 0,0, 0,0, ONE,0);
        check_state("H0 |11>", 0,0, H,0, 0,0, -H,0);

        drive(1, ONE,0, 0,0, 0,0, 0,0);
        check_state("H1 |00>", H,0, H,0, 0,0, 0,0);
        drive(1, 0,0, ONE,0, 0,0, 0,0);
        check_state("H1 |01>", H,0, -H,0, 0,0, 0,0);
        drive(1, 0,0, 0,0, ONE,0, 0,0);
        check_state("H1 |10>", 0,0, 0,0, H,0, H,0);
        drive(1, 0,0, 0,0, 0,0, ONE,0);
        check_state("H1 |11>", 0,0, 0,0, H,0, -H,0);

        // feed the actual first result back into the same combinational gate
        // (2 * 11585 * 11585) >>> 14 gives 16383 with truncation
        for (int q = 0; q < 2; q++) begin
            drive(q[0], ONE,0, 0,0, 0,0, 0,0);
            drive(q[0], a_re_out,a_im_out, b_re_out,b_im_out,
                        c_re_out,c_im_out, d_re_out,d_im_out);
            check_state($sformatf("H%0d twice on |00>", q), 16383,0, 0,0, 0,0, 0,0);
        end

        // signed arithmetic shift rounds toward minus infinity
        // H * H >>> 14 = 8191, while (-H * H) >>> 14 = -8192
        drive(0, H,0, 0,0, 0,H, 0,0);
        check_state("H0 on (|00> + i|10>)/sqrt(2)", 8191,8191, 0,0, 8191,-8192, 0,0);
        drive(1, 0,0, 0,0, H,0, 0,H);
        check_state("H1 on (|10> + i|11>)/sqrt(2)", 0,0, 0,0, 8191,8191, 8191,-8192);
        drive(0, 0,0, 0,H, 0,0, 0,-H);
        check_state("H0 imaginary cancellation", 0,0, 0,0, 0,0, 0,16383);
        drive(1, 0,H, 0,-H, 0,0, 0,0);
        check_state("H1 imaginary cancellation", 0,0, 0,16383, 0,0, 0,0);
        drive(0, H,0, 0,0, 0,0, H,0);
        check_state("H0 on Bell state Phi+", 8191,0, 8191,0, 8191,0, -8192,0);
        drive(1, H,0, 0,0, 0,0, H,0);
        check_state("H1 on Bell state Phi+", 8191,0, 8191,0, 8191,0, -8192,0);

        if (failures != 0)
            $fatal(1, "%0d of %0d Hadamard tests failed", failures, tests);
        $display("PASS: all %0d Hadamard tests", tests);
        $finish;
    end
endmodule
