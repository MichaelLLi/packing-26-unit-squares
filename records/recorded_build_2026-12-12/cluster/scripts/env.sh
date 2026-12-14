# environment of the clean build (sourced by every job script)
export H=$HOME/sq26cb/run
export S=$H/scripts
export R=/tmp/sq26cb_run1
export T=$HOME/.elan/toolchains/leanprover--lean4---v4.36.0
export CENV=/usr/local/app/rcs_bin/grid3.5/envs/rcs_2024.09
export CB_HOST=<BUILD_HOST>
export CB_EST_FACTOR=${CB_EST_FACTOR:-1.5}
export PYTHONDONTWRITEBYTECODE=1
