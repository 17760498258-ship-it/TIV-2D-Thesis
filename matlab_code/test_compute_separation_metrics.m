function results = test_compute_separation_metrics()
%TEST_COMPUTE_SEPARATION_METRICS Synthetic regression tests.

    fprintf('Running compute_separation_metrics tests...\n');
    results = struct();

    t = (0:0.1:300).';
    f1 = 0.08;
    opts = struct('f1',f1,'heat_flux_start_time',0, ...
        'heat_flux_rise_time',50,'primary_window','transient');

    % Case 1: quasi-static plus decaying dynamic response.
    qs1 = 5e-3*(1-exp(-t/30));
    dyn1 = 8e-4*sin(2*pi*f1*t).*exp(-0.004*t);
    total1 = qs1 + dyn1;
    s1 = compute_separation_metrics(total1,qs1,t,2.0,opts);
    assert(s1.transient.metric_valid,'Case 1 should be valid.');
    assert(s1.transient.disp_sq_dynamic_fraction > 0, ...
        'Case 1 dynamic share must be positive.');
    assert(s1.transient.disp_sq_dynamic_fraction < 1, ...
        'Case 1 dynamic share must be below one.');
    results.case1_dynamic_pct = 100*s1.transient.disp_sq_dynamic_fraction;

    % Case 2: purely quasi-static response.
    qs2 = 5e-3*(1-exp(-t/30));
    total2 = qs2;
    s2 = compute_separation_metrics(total2,qs2,t,2.0,opts);
    assert(abs(s2.transient.disp_sq_dynamic_fraction) < 1e-14, ...
        'Case 2 dynamic share should be zero.');
    results.case2_dynamic_pct = 100*s2.transient.disp_sq_dynamic_fraction;

    % Case 3: pure dynamic response. Ratio is invalid because qs reference is zero,
    % but the mean-square share must be 100% dynamic, not 100% static.
    qs3 = zeros(size(t));
    total3 = 8e-4*sin(2*pi*f1*t);
    s3 = compute_separation_metrics(total3,qs3,t,2.0,opts);
    assert(~s3.transient.ratio_valid,'Case 3 ratio should be invalid.');
    assert(abs(s3.transient.disp_sq_dynamic_fraction-1) < 1e-12, ...
        'Case 3 must be 100% dynamic by component mean square.');
    assert(abs(s3.energy_dynamic-100) < 1e-10, ...
        'Backward-compatible dynamic percentage must remain 100%.');
    results.case3_dynamic_pct = s3.energy_dynamic;

    % Case 4: invalid data must throw, not silently become 0% dynamic.
    bad = total1;
    bad(10) = NaN;
    didThrow = false;
    try
        compute_separation_metrics(bad,qs1,t,2.0,opts);
    catch ME
        didThrow = strcmp(ME.identifier,'TIV:Separation:NonFiniteInput');
    end
    assert(didThrow,'Case 4 must throw TIV:Separation:NonFiniteInput.');
    results.case4_error_caught = didThrow;

    fprintf('All separation metric tests passed.\n');
    fprintf('Case 1 transient dynamic share: %.6f%%\n',results.case1_dynamic_pct);
    fprintf('Case 2 transient dynamic share: %.6f%%\n',results.case2_dynamic_pct);
    fprintf('Case 3 transient dynamic share: %.6f%%\n',results.case3_dynamic_pct);
end
