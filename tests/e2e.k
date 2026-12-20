import std;
import ml_boost from "..";

fn main() {
    let xs = [1.0, 2.0, 3.0, 4.0];
    let ys = [1.0, 1.0, 5.0, 5.0];
    let r = ml_boost::fit_boost(xs[..], ys[..], 5, 0.5);
    assert(r.ok && r.final_mse < r.init_mse && r.final_mse < 0.01);

    let bad = ml_boost::fit_boost(xs[..], ys[..], 0, 0.5);
    assert(!bad.ok && bad.rc == 1);
    assert(ml_boost::boost_diagnostic(bad.rc) == "invalid sample size, boosting rounds, or learning rate");
    print("E2E OK");
}
