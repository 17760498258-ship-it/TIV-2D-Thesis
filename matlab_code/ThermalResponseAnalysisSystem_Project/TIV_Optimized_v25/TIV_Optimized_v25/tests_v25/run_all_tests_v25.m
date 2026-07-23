function R=run_all_tests_v25()
tiv_startup_v25(fileparts(fileparts(mfilename('fullpath'))));
R.static=run_static_core_tests_v25();
R.transient=run_transient_validation_v25();
end
