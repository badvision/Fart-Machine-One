#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
set -eu
cd "$(dirname "$0")/.."
mkdir -p build/fmo build/gen
python3 tools/import_samples.py --placeholder --output build/gen/fmo_test_bank.h
CC="${CC:-cc}"
$CC -O1 -g -fsanitize=address,undefined -ffp-contract=off -Wall -Wextra -Werror -DOM_HOST -DFMO_SAMPLE_BANK_HEADER=\"fmo_test_bank.h\" -Ibuild/gen -Ifirmware/src/dsp tests/fmo/dsp_test.c firmware/src/dsp/omni.c -o build/fmo/dsp_test
build/fmo/dsp_test
python3 tests/fmo/import_test.py
FMO_TEST_BANK=1 sh host/build_host.sh
build/host/omni_host tests/fmo/play.omni build/fmo
$CC -O1 -g -fsanitize=address,undefined -ffp-contract=off -Wall -Wextra -Wno-unused-function -Wno-unused-parameter -DOM_HOST -DFMO_SAMPLE_BANK_HEADER=\"fmo_test_bank.h\" -Ibuild/gen -Ifirmware/src -Ifirmware/src/dsp tests/fmo/ui_test.c firmware/src/dsp/omni.c -lm -o build/fmo/ui_test
build/fmo/ui_test
$CC -O1 -g -fsanitize=address,undefined -ffp-contract=off -Wall -Wextra -Werror -DOM_HOST -Ifirmware/src/dsp tests/fmo/sequencer_test.c firmware/src/dsp/omni.c -o build/fmo/sequencer_test
build/fmo/sequencer_test
$CC -O1 -g -fsanitize=address,undefined -ffp-contract=off -Wall -Wextra -Wno-unused-function -Wno-unused-parameter -DOM_HOST -Ibuild/gen -Ifirmware/src -Ifirmware/src/dsp tests/fmo/sequencer_ui_test.c firmware/src/dsp/omni.c -lm -o build/fmo/sequencer_ui_test
build/fmo/sequencer_ui_test
for name in encoder uac trs; do
  $CC -O2 -w -Ifirmware/src -Ifirmware/hal "tests/host/${name}_test.c" -lm -o "build/fmo/${name}_test"
  "build/fmo/${name}_test"
done
$CC -O2 tests/storage_test.c -o build/fmo/storage_test
build/fmo/storage_test
if [ -f build/fart-machine-one.fwsc ]; then
  $CC tests/ota_test.c -o build/fmo/ota_test
  build/fmo/ota_test build/fart-machine-one.fwsc
fi

# SMK-37 Pro (BOARD_SMK37): the flash map, the store owner tag, the package layout, the OTA staging
# and the loader windows on SMK-layout packages (made here from the FM-1 binaries: only the layout
# and the protocol are under test)
$CC -DBOARD_SMK37=1 -Ifirmware/hal -o build/fmo/smk_flash_test tests/smk_flash_test.c
build/fmo/smk_flash_test
$CC -DBOARD_SMK37=1 -Ifirmware/hal -o build/fmo/smk_owner_test tests/smk_owner_test.c
build/fmo/smk_owner_test
python3 tools/fm1pkg_make.py --board smk37 build/omni.bin build/loader/ota.bin build/fmo/smk_new.fwsc >/dev/null
python3 tests/smk_pkg_test.py build/fmo/smk_new.fwsc
for m in 0 1 2; do                       # the MODEL=elite / mke builds of ota.c
  $CC -DBOARD_SMK37=1 -DT_MODEL=$m -o build/fmo/ota_test_smk$m tests/ota_test.c
  build/fmo/ota_test_smk$m build/fmo/smk_new.fwsc
done
for spec in "fart-machine-one-smk37.fwsc SMK-37 Pro_900" "fart-machine-one-smk37-elite.fwsc SMK-37 Elite_900" "fart-machine-one-smk37-mke.fwsc MKE-P37_900"; do
  set -- $spec
  [ -f "build/$1" ] && python3 tests/smk_pkg_test.py "build/$1" "$2"
done
$CC -DBOARD_SMK37=1 -o build/fmo/ldr_test_smk tests/ldr_test.c
build/fmo/ldr_test_smk build/fmo/smk_new.fwsc build/fmo/smk_new.fwsc
$CC -DFM1_HOST_TEST -DBOARD_SMK37=1 -Ifirmware/hal -o build/fmo/smk_btn_debounce_test tests/smk_btn_debounce_test.c
build/fmo/smk_btn_debounce_test
