namespace ml_boost;

import std;
import .internal.ml_boost_core;

struct BoostResult {
    ok:        bool    = false,
    rc:        i64     = 0,
    rounds:    i64     = 0,
    init_mse:  f64     = 0.0,
    final_mse: f64     = 0.0,
    preds:     f64[16] = [0.0; 16],
}

inline fn boost_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "invalid sample size, boosting rounds, or learning rate";
}

inline fn fit_boost(xs: const f64[:], ys: const f64[:], rounds: i64, lr: f64) -> BoostResult {
    let n = xs.len;
    if n < 2 || n > 16 || ys.len != n || rounds < 1 || rounds > 10 || lr <= 0.0 || lr > 1.0 {
        return BoostResult { ok: false, rc: 1, .. };
    }
    var mean_y = 0.0;
    for i in 0..n { mean_y += ys[i]; }
    mean_y /= (n * 1.0);
    var out = BoostResult { ok: true, rc: 0, rounds: rounds, .. };
    for i in 0..n { out.preds[i] = mean_y; }
    out.init_mse = ml_boost_core::mse_of(ys, out.preds[..], n);

    for r in 0..rounds {
        var res: f64[16] = [0.0; 16];
        for i in 0..n { res[i] = ys[i] - out.preds[i]; }
        var best_err = 1.0e30;
        var best_th = xs[0];
        var best_lv = 0.0;
        var best_rv = 0.0;
        for i in 0..n {
            let th = xs[i];
            var ls = 0.0; var lc: i64 = 0;
            var rs = 0.0; var rc: i64 = 0;
            for j in 0..n {
                if xs[j] <= th { ls += res[j]; lc += 1; } else { rs += res[j]; rc += 1; }
            }
            let lv = if lc > 0 { ls / (lc * 1.0) } else { 0.0 };
            let rv = if rc > 0 { rs / (rc * 1.0) } else { 0.0 };
            var sse = 0.0;
            for j in 0..n {
                let p = if xs[j] <= th { lv } else { rv };
                let d = res[j] - p;
                sse += d * d;
            }
            if sse < best_err {
                best_err = sse;
                best_th = th;
                best_lv = lv;
                best_rv = rv;
            }
        }
        for j in 0..n {
            out.preds[j] += lr * (if xs[j] <= best_th { best_lv } else { best_rv });
        }
    }
    out.final_mse = ml_boost_core::mse_of(ys, out.preds[..], n);
    return out;
}
