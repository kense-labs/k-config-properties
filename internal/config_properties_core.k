namespace config_properties_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn is_ws(b: u8) -> bool {
    return b == 32 || b == 9 || b == 13;
}

inline fn unescape(src: const u8[:], out: u8[>..]&) -> bool {
    out.clear();
    var i: i64 = 0;
    while i < src.len {
        let b = src[i];
        if b == 92 {
            if i + 1 >= src.len {
                return false;
            }
            let nxt = src[i + 1];
            if nxt == 110 {
                out.push(10);
            } else if nxt == 116 {
                out.push(9);
            } else if nxt == 114 {
                out.push(13);
            } else if nxt == 92 || nxt == 61 || nxt == 58 {
                out.push(nxt);
            } else {
                return false;
            }
            i += 2;
        } else {
            out.push(b);
            i += 1;
        }
    }
    return true;
}

inline fn split_prop_line(line: const u8[:]) -> i64, i64, i64, i64, bool {
    var i: i64 = 0;
    while i < line.len && is_ws(line[i]) {
        i += 1;
    }
    if i >= line.len || line[i] == 35 || line[i] == 33 {
        return 0, 0, 0, 0, false;
    }
    let k_start = i;
    while i < line.len && line[i] != 61 && line[i] != 58 && !is_ws(line[i]) {
        i += 1;
    }
    let k_end = i;
    while i < line.len && is_ws(line[i]) {
        i += 1;
    }
    if i < line.len && (line[i] == 61 || line[i] == 58) {
        i += 1;
    }
    while i < line.len && is_ws(line[i]) {
        i += 1;
    }
    var v_end = line.len;
    while v_end > i && v_end > 0 && v_end <= line.len && (line[v_end - 1] == 13 || line[v_end - 1] == 32 || line[v_end - 1] == 9) {
        v_end -= 1;
    }
    return k_start, k_end, i, v_end, true;
}
