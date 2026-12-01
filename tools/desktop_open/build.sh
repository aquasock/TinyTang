#!/usr/bin/env bash
#
# Build TinyTang's desktop core end to end with the open flow.
#
#   tools/desktop_open/build.sh <reconstructed-design-tree> [out-dir]
#
#   NEXTPNR_BUILD   directory holding nextpnr-himbaechel
#                   (default $tang_tools/nextpnr-mathieufro)
#   APICULA_FORK    the fork's apycula (default /run/media/vash/GIT/apicula-mathieufro)
#
# This is the three steps the project has been running by hand: synthesis
# (`synth-desktop.sh`), place and route (`pnr-desktop.sh`), and packing with the
# fork's `gowin_pack`.  It exists because running them by hand cost real time:
#
#  * `pnr-desktop.sh` passes nextpnr NO `*_as_gpio` options, so the packer has to
#    be run without them too.  Passing the vendor's six (mspi, ready, done, i2c,
#    cpu, sspi) makes `gowin_pack` refuse with "i2c_as_gpio has conflicting
#    settings in nexpnr and gowin_pack", which is the packer working correctly.
#    Matching the vendor's pinout would mean passing the options to both tools,
#    and this flow does not do that today.
#  * The packer needs the fork's apycula, whose `get_pll_attrvals` handles the
#    string parameters the slang front end leaves in place; the suite's would
#    reject them.
#  * Nothing here defaults into /tmp.  A build that lives in a temporary
#    directory has cost this project a bitstream before.
#
# The tree is left as it was apart from the build artefacts the two scripts
# write into it (`.open-shim/`, `.open-pnr/`, `desktop-top-open.json`).
#
# Brought over from Tang-Build 737ddb4 (scripts/build-desktop-core.sh with its
# synth, pnr and gate helpers), which owned this flow until TinyTang's core
# build moved to it; tools/build_desktop_core_open.sh is the entry point.
#
# SPDX-License-Identifier: MIT
set -euo pipefail

# Toolchains live in the shared Tang-Build checkout beside this repository;
# TANG_TOOLS (or OSS_CAD_SUITE / NEXTPNR_BUILD / GOWINHOME / PYDEPS) overrides.
tang_tools=${TANG_TOOLS:-$(cd -- "$(git -C "$(dirname -- "${BASH_SOURCE[0]}")" rev-parse --show-toplevel 2>/dev/null)/../Tang-Build/toolchain" 2>/dev/null && pwd)}
OSS_CAD_SUITE=${OSS_CAD_SUITE:-$tang_tools/oss-cad-suite}
NEXTPNR_BUILD=${NEXTPNR_BUILD:-$tang_tools/nextpnr-mathieufro}
GOWINHOME=${GOWINHOME:-$tang_tools/gowin-1.9.11.03}
PYDEPS=${PYDEPS:-$tang_tools/pydeps}
export LC_ALL=C

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

tree=${1:-}
if [[ -z $tree || ! -d $tree ]]; then
    echo "usage: $0 <reconstructed-design-tree> [out-dir]" >&2
    exit 2
fi
tree=$(cd "$tree" && pwd)
out=${2:-$tree/.open-fs}

A=${APICULA_FORK:-/run/media/vash/GIT/apicula-mathieufro}
NPNR=${NEXTPNR_BUILD:-$tang_tools/nextpnr-mathieufro}
# The placement seed.  Placement decides which clock spines each clock takes and
# how much skew it accumulates.  With pll_nes pinned to PLL_R[0], seed 3 is the
# hardware-proven core of desktop ABI 1.3 (24a11e81a46c: `clk` through SPINE18
# with its select ports held at VSS, the pixel clock on global resources only,
# HDMI, VGA, the OLED and the I2C RTC correct; core-log entries 94 and 95) --
# the gate below refuses to publish a placement that is not violation-free.  A
# seed is not a property of the design: any netlist change re-rolls the
# placement, and a timing-clean seed can still load with a dead `clk` when it
# takes an unproven spine (core-log entries 67 and 94, TOOL-021).
SEED=${NEXTPNR_SEED:-3}
export NEXTPNR_SEED=$SEED
PY=${PY:-$tang_tools/oss-cad-suite/py3bin/python3}
PYDEPS=${PYDEPS:-$tang_tools/pydeps}
DEVICE_PART="GW5AST-LV138PG484AC1/I0"
DEVICE_FAMILY="GW5AST-138C"

log() { printf '%s\n' "$*" >&2; }

if [[ -z ${OSS_CAD_SUITE_SOURCED:-} ]]; then
    for env in "$OSS_CAD_SUITE/environment" /opt/oss-cad-suite/environment; do
        # shellcheck disable=SC1090
        [[ -f $env ]] && { source "$env"; SUITE=$(cd "$(dirname "$env")" && pwd); break; }
    done
fi
[[ -n ${SUITE:-} ]] && export PYTHONHOME="$SUITE"
export PYTHONPATH="$A:$PYDEPS:${PYTHONPATH:-}"
[[ -d $A/apycula ]] || { log "no fork apycula at $A"; exit 2; }
mkdir -p "$out"

# --------------------------------------------------------------- 1. synthesis
log "=== 1. synthesis ==="
bash "$here/synth.sh" "$tree" "$tree/desktop-top-open.json"
[[ -f $tree/desktop-top-open.json ]] || { log "no netlist produced"; exit 1; }

# ---------------------------------------------------------- 2. place and route
log "=== 2. place and route ==="
bash "$here/pnr.sh" "$tree" "$tree/desktop-top-open.json"
[[ -f $tree/.open-pnr/pnr.json ]] || { log "no routed netlist produced"; exit 1; }

# A routed netlist is not a working bitstream.  `pnr-desktop.sh` passes nextpnr
# `--timing-allow-fail`, so a violated path is reported and the flow carries on
# and packs it -- and a build with a hold violation is a build that runs by
# luck, whatever the screen happens to do.  TinyTang's Gowin recipe sets the
# same bar for its own binary ("zero setup/hold violations"), so require it here
# and refuse to pack.  tools/pnr-timing.py explains why this reads the log:
# hold violations appear in no structured field of nextpnr's report.
log "=== 2b. timing gate: setup and hold (seed $SEED) ==="
if ! "$PY" "$here/pnr_timing.py" "$tree/.open-pnr/nextpnr.log" \
    --require-clock desktop_sockets.sys_clk=50 \
    --require-clock desktop_sockets.pixel_clk=74.25 \
    --require-clock clk=21.49; then
    log ""
    log "REFUSING TO PACK: the place-and-route has setup or hold violations."
    log "A bitstream from this netlist is not one to put on the board."
    log "The paths and their slack are above; the PLL site that decides the"
    log "main clock's skew is recorded in $tree/src/desktop/desktop.cst and"
    log "Tang-Build's evidence/hclk-route-gap.txt."
    exit 1
fi

# --------------------------------------------------------------------------
# 2c. clock topology gate.
#
# A clean violation count is NOT evidence that the clocks work.  The chipdb's
# HCLK interconnect is incomplete, so nextpnr can route a clock on general
# fabric -- or complete it on "global resources only" -- and report no problem
# at all.  On 2026-10-09 a build passed every timing check here and did not
# boot on the board, while the build that does boot also fails this gate.  A
# pass has to be measured, not assumed, so every clock net is inventoried and
# any one that does not ride the dedicated network stops the build.
#
# The override exists because experimental bitstreams still have to be built to
# be tested on hardware.  It bypasses ONLY this topology gate -- never the
# setup/hold gate above -- and the build is then labelled unverified on the way
# out.  Do not describe such a build as a good core.
# --------------------------------------------------------------------------
# 2c. clock topology check.
#
# NOT a demand that every clock be dedicated.  On this die a PLL's clock
# reaches the clock plane through fabric and a logic gate, and nextpnr says so
# itself: "no clock gate reaches both its source and its loads".  No build on
# record has every clock dedicated -- the hardware-proven baseline, the seed-3
# core with pll_nes at PLL_R[0], has `clk` and the pixel clock on global
# resources only and clk27 and hclk5 on fabric -- so an all-dedicated gate refuses
# every build forever, which is a wall, not a check.  "Global resources only"
# is not by itself the dead TLPLL0CLK0 route TOOL-017 records: it is that route
# only with pll_nes at PLL_L[0], which the profile no longer guards against, so
# pll_nes stays at PLL_R[0] (fpga/desktop/desktop.cst).  Nor does a matching
# verdict prove a global route works: the dead PLL_R[0] cores on record
# (seeds 6 and 16, entries 67 and 70, and the I2C cores of entries 87 and 91)
# took `clk` through a select spine whose select ports were not held at VSS
# (TOOL-021), which this check does not look at.  What is checked instead is *regression*: the
# run is compared with the recorded profile of the hardware-proven build, and
# it stops only when a clock that was better has become worse.  The full
# topology is written beside the log, so a fabric fallback is visible and
# recorded rather than silent.
#
# A pass here still proves nothing about the clock: a run that matches the
# profile is exactly as unverified as that build is.  Only the board decides.
log "=== 2c. clock topology check (vs the recorded profile) ==="
topo=$tree/.open-pnr/clock-topology.txt
# Wrapped in `if` so `set -e` cannot abort before the exit code is read.  A
# bare failing command here killed the script at the inventory, which made the
# ALLOW_UNVERIFIED_CLOCK override below unreachable -- the override could never
# be used on the one run it exists for.
if "$PY" "$here/clock_route_inventory.py" "$tree/.open-pnr/nextpnr.log" \
    --compare "$here/clock_profile.json" > "$topo" 2>&1; then
    rc_topo=0
else
    rc_topo=1
fi
sed 's/^/   /' "$topo"
if (( rc_topo != 0 )); then
    log ""
    if [[ -z ${ALLOW_UNVERIFIED_CLOCK:-} ]]; then
        log "REFUSING TO PACK: the clock topology regressed against the"
        log "recorded profile above.  Set ALLOW_UNVERIFIED_CLOCK=1 to pack"
        log "anyway; the result is an experimental bitstream, not a core."
        exit 1
    fi
    log "ALLOW_UNVERIFIED_CLOCK is set: packing a REGRESSED-clock build."
    log "Label it experimental.  It is not a good core until the board says so."
fi

# --------------------------------------------------------------------------
# 2d. suspect clock hops.
#
# The checks above trust the device database's model of every connection.
# This one reads the route itself and refuses a build whose `clk` goes through
# SPINE17, the hop shared by both timing-clean cores on record that loaded with
# `clk` dead -- desktop ABI 1.2 seeds 6 and 16 -- against the working cores,
# which avoid it (core-log entries 67 and 70, TOOL-017).  The report is kept
# beside the topology one.
#
# The override exists for the same reason 2c's does: a router or chipdb fix
# could make this hop real, and an experimental bitstream still has to be built
# to be tested.  A build made with it is not a core.
log "=== 2d. suspect clock hops ==="
hops=$tree/.open-pnr/clock-hops.txt
# Wrapped in `if`, as 2c is, so `set -e` cannot abort before the exit code is
# read -- the override below would otherwise be unreachable.
if "$PY" "$here/clock_route_hops.py" "$tree/.open-pnr/pnr.json" > "$hops" 2>&1; then
    rc_hops=0
else
    rc_hops=$?
fi
sed 's/^/   /' "$hops"
# The checker returns 2 when it cannot read the file and 1 when it finds a hop.
if (( rc_hops == 2 )); then
    log ''
    log "REFUSING TO PACK: the clock-hop check could not read $tree/.open-pnr/pnr.json"
    exit 1
fi
if (( rc_hops != 0 )); then
    log ''
    if [[ -z ${ALLOW_SPINE17_CLOCK:-} ]]; then
        log 'REFUSING TO PACK: this placement routes `clk` through SPINE17, the hop'
        log 'shared by both timing-clean cores that loaded with `clk` dead (seeds 6'
        log 'and 16, core-log entries 67 and 70).  Set ALLOW_SPINE17_CLOCK=1 to'
        log 'pack anyway; the result is an experimental bitstream, not a core.'
        exit 1
    fi
    log 'ALLOW_SPINE17_CLOCK is set: packing a SPINE17-routed build.'
    log 'Label it experimental.  It is not a good core until the board says so.'
fi

# ----------------------------------------------------------------- 3. packing
# No *_as_gpio options: see the note at the top of this script.
#
# The plain packer, with no fuses added by hand.  Entry 38's four interim
# lane-0 fuses at R58C182/R59C182 went in core-log entry 39, once the fork's
# chipdb (>= 93761f4) served row 57 from HCLK block 3 as the
# vendor does; nextpnr now gives all three TMDS serialisers block 3 lane 2,
# which the board proved.
log "=== 3. pack (gowin_pack, the fork's apycula) ==="
"$PY" -W ignore -m apycula.gowin_pack -d "$DEVICE_FAMILY" \
    -o "$out/desktop.fs" "$tree/.open-pnr/pnr.json" 2>&1 \
    | grep -vE "warnings.warn|UserWarning|DeprecationWarning" | sed 's/^/   /' || true

log ""
if [[ -f $out/desktop.fs ]]; then
    ls -l "$out/desktop.fs" | sed 's/^/   /'
    sha256sum "$out/desktop.fs" | sed 's/^/   /'
    log "   packed ok"
else
    log "   NO BITSTREAM"
    exit 1
fi

# ------------------------------------------------------- 4. provenance stamp
# Name every build after its own contents, and emit the binary too.
#
# Why: the vertical-line hunt lost a cycle to Tang-Build's `evidence/desktop-open.bin`
# (`fadd00ba...`) -- an artefact that renders the display perfectly and whose
# source nobody recorded.  Recovering it meant guessing at a reconstruction,
# and guessing failed.  A stamped copy of every build makes that situation
# impossible.
#
# The stamp is the first 12 hex characters of the artefact's own sha256, which
# is this project's existing convention in prose (`7b95d942`, `84915457`,
# `fadd00ba`) written into the filename.  It is content-addressed, so the name
# IS the identity and two builds with the same name are the same bits; it says
# nothing about anyone's repository or working tree; and it is computed here,
# on the host.  Nothing hashes on the board -- the BL616 only ever receives a
# byte stream.
#
# The plain `desktop.fs` / `desktop.bin` names are still written, because the
# card's boot path and other tools expect them.
get_bin() {
    "$PY" "$here/fs_to_bin.py" "$out/desktop.fs" -o "$out/desktop.bin" \
        > /dev/null 2>&1 || { log "   bin conversion failed"; exit 1; }
}
short() { sha256sum "$1" | cut -c1-12; }
get_bin
BINHASH=$(short "$out/desktop.bin")
FSHASH=$(short "$out/desktop.fs")
log ""
log "=== 4. provenance stamp ==="
cp -f "$out/desktop.bin" "$out/desktop.$BINHASH.bin"
cp -f "$out/desktop.fs"  "$out/desktop.$FSHASH.fs"

# ------------------------------------------------------------ provenance
# The stamp names the artefact; it says nothing about what made it.  Two
# bitstreams can carry the same design at different placements, and until
# 2026-11-03 the only way to find out which core was current was to hash
# candidates off the card and compare them with file mtimes.  So every build
# writes the tuple it was made from beside the artefact, and
# tools/check_desktop_provenance.py compares two of these.
#
# The device database is compiled INTO nextpnr (its CMake turns
# chipdb-GW5AST-138C.bba into a .bin the binary links), so the binary's
# sha256 is the one token that pins nextpnr's source, the compiler that built
# it, apicula's architecture tables and the exact database together.  The
# packer reads the msgpack from the apicula tree at run time, so that digest
# is recorded too: the two are different questions and both bite.
#
# `built_at` is the only line that differs between two builds of the same
# tuple, and the checker ignores it.  Everything else must match.
prov() { printf '%s\n' "$1"; }
sha_or_unknown() { [[ -f "$1" ]] && sha256sum "$1" | cut -d' ' -f1 || printf 'absent'; }
git_or_unknown() { local d=$1; shift; git -C "$d" "$@" 2>/dev/null || printf 'unknown'; }
# `cmd | head -1 || echo unknown` is a trap: head succeeds on empty input, so the
# fallback never runs and the field comes out blank.  A blank field then differs
# from another build's blank field only by luck.  nextpnr needs its interpreter
# environment unsullied and does die here -- oss-cad-suite's environment sets a
# PYTHONHOME its embedded interpreter cannot use (see pnr.sh) -- so an empty
# answer is the expected case, not an edge one.
# The stream varies by tool: nextpnr prints its version on stderr, yosys and
# python on stdout.  Take whichever one answered rather than assuming.
first_line_or_unknown() {
    local v
    v=$("$@" 2>&1 | head -1)
    printf '%s' "${v:-unknown}"
}
# The binary pnr.sh will actually run, resolved the same way it resolves it.
if [[ -n ${NEXTPNR_BUILD:-} ]]; then
    nextpnr_bin=${NEXTPNR_HIMBAECHEL:-$NEXTPNR_BUILD/nextpnr-himbaechel}
else
    nextpnr_bin=${NEXTPNR_HIMBAECHEL:-$NPNR/nextpnr-himbaechel}
fi
# source.sha256 is written beside the staging directory, not inside it.
stage_parent=$(dirname "$tree")
# The two submodule trees are always dirty here, because the carried patches
# are applied to them at every configure.  Counting them would make every
# build look modified; they are identified by their own gitlink instead.
repo=$(cd "$here/../.." && pwd)
tt_status=$( ( git -C "$repo" status --porcelain 2>/dev/null || true ) \
             | grep -v -e '^ m third_party/' -e '^m third_party/' | wc -l )

{
    prov "# desktop core build provenance"
    prov "# compared by tools/check_desktop_provenance.py; only built_at may differ"
    prov "built_at=$(date -Iseconds)"
    prov "seed=$SEED"
    prov "device=$DEVICE_PART"
    prov "device_family=$DEVICE_FAMILY"
    prov "source_sha256=$(sha_or_unknown "$stage_parent/source.sha256")"
    prov "tinytang_head=$(git_or_unknown "$repo" rev-parse HEAD)"
    prov "tinytang_status_files=$tt_status"
    prov "apicula_head=$(git_or_unknown "$A" rev-parse HEAD)"
    # --untracked-files=no: the device database is generated into this tree and
    # is never tracked, so counting it would report every build as dirty.
    prov "apicula_status_files=$( ( git -C "$A" status --porcelain --untracked-files=no 2>/dev/null || true ) | wc -l )"
    prov "apicula_chipdb_sha256=$(sha_or_unknown "$A/apycula/$DEVICE_FAMILY.msgpack.xz")"
    prov "nextpnr_version=$(first_line_or_unknown "$nextpnr_bin" --version)"
    prov "nextpnr_binary_sha256=$(sha_or_unknown "$nextpnr_bin")"
    prov "yosys_version=$(first_line_or_unknown "${SUITE:-/nonexistent}/bin/yosys" -V)"
    prov "python_version=$(first_line_or_unknown "$PY" -V)"
    prov "desktop_fs_sha256=$(sha256sum "$out/desktop.fs" | cut -d' ' -f1)"
    prov "desktop_fs_bytes=$(stat -c %s "$out/desktop.fs")"
    prov "desktop_bin_sha256=$(sha256sum "$out/desktop.bin" | cut -d' ' -f1)"
    prov "desktop_bin_bytes=$(stat -c %s "$out/desktop.bin")"
} > "$out/provenance.txt"
cp -f "$out/provenance.txt" "$out/provenance.$BINHASH.txt"

ls -l "$out/desktop.$BINHASH.bin" "$out/desktop.$FSHASH.fs" | sed 's/^/   /'
log "   desktop.$BINHASH.bin  <- put this on the card for tangload"
log "   desktop.$FSHASH.fs  <- this one is for openFPGALoader"
log "   provenance.$BINHASH.txt  <- what made it; check with check_desktop_provenance.py"
log "   record both stamps, the pair, and the provenance file, in the log entry for this build."
