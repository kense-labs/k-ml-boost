namespace ml_boost_core;

import std;

inline fn mse_of(ys: const f64[:], pred: const f64[:], n: i64) -> f64 {
    var s = 0.0;
    for i in 0..n { let d = ys[i] - pred[i]; s += d * d; }
    return s / (n * 1.0);
}
