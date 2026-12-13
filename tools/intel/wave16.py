#!/usr/bin/env python3
"""Makes larp's ray-tracing replacement shaders declare the host wave of host_wave.hlsli.

Usage: wave16_v2.py <larp root> [--wave 16|32] [--check]

For every shaders/replace/*.hlsl that declares [WaveSize(32)] and traces (a TraceRayInline of its own,
or the include of trace_shadow_rays.hlsli):
  - includes host_wave.hlsli ahead of its first include;
  - [WaveSize(32)] becomes [WaveSize(LARP_HOST_WAVE)];
  - main hands the thread's SV_GroupIndex to LARP_WAVE_ENTER;
  - the group-shared counter that numbers a group's host waves goes through LARP_WAVE_BASE;
  - a host wave's ballot or sum left in group-shared memory goes through LARP_STORE_OR / LARP_STORE_ADD.
host_wave.hlsli is written beside them with LARP_HOST_WAVE's default as --wave says (16, the default
on this branch: Intel's ray-tracing units take SIMD8/16, and 32 removes the device; 32: the build is what
it was upstream, which apps/larp/build.rs refuses on larp-on-arc). A file already converted is left alone. --check changes nothing and
says what would be done. Nothing outside shaders/replace is touched.
"""
import re
import sys
from pathlib import Path

HEADER = Path(__file__).with_name("host_wave.hlsli")
INCLUDE = '#include "host_wave.hlsli"'

BASE_ADD = re.compile(r"InterlockedAdd\((\w+\[[^\]]+\]), \(WaveGetLaneIndex\(\) == 0u\) \? 32u : 0u, (\w+)\);")
STORE_BALLOT = re.compile(r"^(\s*)(\w+\[[^\]=]+\]) = (WaveActiveBallot\(.*\)\.x);\s*$")
STORE_SUM = re.compile(r"^(\s*)(\w+\[[^\]=]+\]) = (WaveActiveSum\(.*\));\s*$")
SIZED = re.compile(r"^\s*\[WaveSize\(32\)\]")
MAIN = re.compile(r"^void main\((.*)\)\s*$")
GROUP_INDEX = re.compile(r"uint\s+(\w+)\s*:\s*SV_GroupIndex")


def traces(text: str) -> bool:
    return "TraceRayInline" in text or '#include "trace_shadow_rays.hlsli"' in text


def convert(name: str, text: str):
    """The converted text and what was done, or None when the file is not one to convert."""
    if not any(SIZED.match(l) for l in text.splitlines()) or not traces(text):
        return None
    lines = text.split("\n")
    notes = []
    groupshared = set(re.findall(r"^groupshared\s+\w+\s+(\w+)\[", text, re.M))

    # 1. The include, ahead of the first include (macros: before any use).
    first = next((i for i, l in enumerate(lines) if l.startswith("#include ")), None)
    if first is None:
        raise SystemExit(f"{name}: no #include to put host_wave.hlsli ahead of")
    lines.insert(first, INCLUDE)

    # 2. The declared size.
    sized = [i for i, l in enumerate(lines) if SIZED.match(l)]
    if len(sized) != 1:
        raise SystemExit(f"{name}: {len(sized)} [WaveSize(32)] lines, expected 1")
    lines[sized[0]] = lines[sized[0]].replace("[WaveSize(32)]", "[WaveSize(LARP_HOST_WAVE)]", 1)

    # 3. main: the thread's index to LARP_WAVE_ENTER.
    mains = [i for i, l in enumerate(lines) if MAIN.match(l)]
    if len(mains) != 1:
        raise SystemExit(f"{name}: {len(mains)} main functions, expected 1")
    m = mains[0]
    params = MAIN.match(lines[m]).group(1)
    brace = next(i for i in range(m, m + 3) if lines[i].strip().startswith("{"))
    if lines[brace].strip() != "{":
        raise SystemExit(f"{name}: main's brace line holds code")
    if "SPIRV_Cross_Input stage_input" in params:
        s = next(i for i, l in enumerate(lines) if l.strip() == "struct SPIRV_Cross_Input")
        e = next(i for i in range(s, len(lines)) if lines[i].strip() == "};")
        field = next((GROUP_INDEX.search(lines[i]) for i in range(s, e) if GROUP_INDEX.search(lines[i])), None)
        if field:
            enter = f"stage_input.{field.group(1)}"
        else:
            lines[e:e] = ["#if LARP_HOST_WAVE != 32", "    uint larp_thread_in : SV_GroupIndex;", "#endif"]
            enter = "stage_input.larp_thread_in"
            brace += 3
            notes.append("SV_GroupIndex added to the input")
    else:
        own = GROUP_INDEX.search(params)
        if own:
            enter = own.group(1)
        else:
            # A parameter only the 16-lane build has: the macro is empty with 32.
            lines[m] = lines[m].replace(params, params + " LARP_WAVE_PARAM")
            enter = "larp_thread_in"
            lines[m:m] = [
                "#if LARP_HOST_WAVE != 32",
                "#define LARP_WAVE_PARAM , uint larp_thread_in : SV_GroupIndex",
                "#else",
                "#define LARP_WAVE_PARAM",
                "#endif",
            ]
            brace += 5
            notes.append("SV_GroupIndex added to main")
    lines.insert(brace + 1, f"    LARP_WAVE_ENTER({enter});")

    # 4. The counter that numbers the group's host waves.
    bases = 0
    for i, l in enumerate(lines):
        add = BASE_ADD.search(l)
        if not add:
            continue
        got = add.group(2)
        read = re.compile(rf"^(\s*uint \w+ = )WaveReadLaneFirst\({got}\);\s*$")
        for j in range(i + 1, min(i + 4, len(lines))):
            r = read.match(lines[j])
            if r:
                lines[j] = f"{r.group(1)}LARP_WAVE_BASE(WaveReadLaneFirst({got}));"
                bases += 1
                break
        else:
            raise SystemExit(f"{name}: line {i + 1}: the wave counter's read was not found")
    if bases:
        notes.append(f"{bases} wave counter")

    # 5. Ballots and sums a host wave leaves in group-shared memory.
    ors = adds = 0
    for i, l in enumerate(lines):
        for pattern, macro in ((STORE_BALLOT, "LARP_STORE_OR"), (STORE_SUM, "LARP_STORE_ADD")):
            s = pattern.match(l)
            if s and s.group(2).split("[")[0] in groupshared:
                lines[i] = f"{s.group(1)}{macro}({s.group(2)}, {s.group(3)});"
                if macro == "LARP_STORE_OR":
                    ors += 1
                else:
                    adds += 1
    if ors or adds:
        notes.append(f"{ors} ballot and {adds} sum stores")
    threads = re.search(r"\[numthreads\((\d+)", text)
    return "\n".join(lines), notes, int(threads.group(1)) if threads else 0


def main():
    argv = sys.argv[1:]
    wave = "16"
    if "--wave" in argv:
        at = argv.index("--wave")
        if at + 1 >= len(argv):
            raise SystemExit("--wave 16 or 32")
        wave = argv[at + 1]
        del argv[at : at + 2]
    check = "--check" in argv
    args = [a for a in argv if not a.startswith("--")]
    if len(args) != 1:
        raise SystemExit(__doc__)
    if wave not in ("16", "32"):
        raise SystemExit("--wave 16 or 32")
    replace = Path(args[0]) / "shaders" / "replace"
    if not replace.is_dir():
        raise SystemExit(f"{replace}: not there")
    done = left = 0
    for path in sorted(replace.glob("*.hlsl")):
        with open(path, encoding="utf-8", newline="") as f:
            text = f.read()
        if INCLUDE in text:
            left += 1
            continue
        crlf = "\r\n" in text
        out = convert(path.name, text.replace("\r\n", "\n"))
        if out is None:
            continue
        new, notes, threads = out
        done += 1
        print(f"{path.name}: {threads} threads" + ("; " + ", ".join(notes) if notes else ""))
        if not check:
            with open(path, "w", encoding="utf-8", newline="") as f:
                f.write(new.replace("\n", "\r\n") if crlf else new)
    header = HEADER.read_text(encoding="utf-8")
    header = re.sub(r"#define LARP_HOST_WAVE \d+\n#endif", f"#define LARP_HOST_WAVE {wave}\n#endif", header, count=1)
    if not check:
        with open(replace / "host_wave.hlsli", "w", encoding="utf-8", newline="") as f:
            f.write(header)
    print(f"{done} converted, {left} already converted; host_wave.hlsli: LARP_HOST_WAVE {wave} by default" + (" (check: nothing written)" if check else ""))


if __name__ == "__main__":
    main()
