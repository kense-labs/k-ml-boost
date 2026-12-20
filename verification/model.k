import std;
import ml_boost from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let xs = [1.0, 2.0, 3.0, 4.0];
    let ys = [0.0, 0.0, 4.0, 4.0];
    let rs = [0, 1, 5, 10];
    let lrs = [0.0, 0.5, 1.0];
    for ri in 0..4 {
        let rnd = rs[ri];
        for li in 0..3 {
            let lr = lrs[li];
            let res = ml_boost::fit_boost(xs[..], ys[..], rnd, lr);
            let expected = rnd >= 1 && rnd <= 10 && lr > 0.0 && lr <= 1.0;
            let post = if expected {
                res.rc == 0 && res.final_mse <= res.init_mse + 1.0e-12
            } else {
                res.rc == 1
            };
            law(idx, expected, res.ok, post);
            idx += 1;
        }
    }
}
