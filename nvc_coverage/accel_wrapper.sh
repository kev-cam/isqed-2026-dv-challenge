#!/bin/bash
# Wrapper for gen_statemachine that maps VHDL paths back to original SV
# Usage: GEN_STATEMACHINE=accel_wrapper.sh nvc ... --accel

GENSM=/usr/local/src/sv2ghdl/yosys/gen_statemachine
SRC="$1"
MODULE="$2"
OUTPUT="$3"

# If source is .vhd, try to find the original .sv
if [[ "$SRC" == *.vhd ]]; then
    # Extract module name (strip architecture suffix like "-from_verilog")
    MODBASE="${MODULE%%-*}"
    # Search for original SV
    for dir in /usr/local/src/isqed-challenge/duts/*; do
        sv="$dir/${MODBASE}.sv"
        if [[ -f "$sv" ]]; then
            # Strip import line and use preprocessed version
            TMPDIR="${TMPDIR:-/tmp}"
            PREPROC="$TMPDIR/${MODBASE}_noimport.sv"
            sed 's/import dv_common_pkg::\*;//' "$sv" > "$PREPROC"
            exec "$GENSM" "$PREPROC" "$MODBASE" "$OUTPUT"
        fi
    done
    echo "accel_wrapper: no .sv found for module $MODBASE" >&2
    exit 1
fi

# Not VHDL — pass through directly
exec "$GENSM" "$SRC" "$MODULE" "$OUTPUT"
