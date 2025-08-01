#!/bin/bash
matlab -nodisplay -nosplash -r "try, Rand_Walk_acc, catch e, disp(getReport(e)), exit(1), end, exit(0);"