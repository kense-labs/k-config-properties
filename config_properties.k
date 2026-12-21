namespace config_properties;

import std;
import .internal.config_properties_core;

struct PropEntry {
    key:   u8[..63]  = "",
    value: u8[..127] = "",
    line:  i64       = 0,
}

struct Properties {
    entries:    PropEntry[32] = [PropEntry { .. }; 32],
    count:      i64           = 0,
    error_line: i64           = 0,
    error_code: i64           = 0,
}

inline fn properties_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 {
        return "ok";
    }
    if rc == 1 {
        return "empty_key";
    }
    if rc == 2 {
        return "duplicate_key";
    }
    if rc == 3 {
        return "invalid_escape";
    }
    if rc == 4 {
        return "capacity_exceeded";
    }
    return "unknown_error";
}

inline fn find_key(p: Properties&, key: const u8[:]) -> i64 {
    for i in p.count {
        if p.entries[(i) & 31].key[..] == key {
            return i;
        }
    }
    return -1;
}

inline fn has_key(p: Properties&, key: const u8[:]) -> bool {
    return find_key(p, key) >= 0;
}

inline fn get_value(p: Properties&, key: const u8[:]) -> const u8[:] {
    let idx = find_key(p, key);
    if idx < 0 {
        return "";
    }
    return p.entries[(idx) & 31].value[..];
}

inline fn get_or_default(p: Properties&, key: const u8[:], fallback: const u8[:]) -> const u8[:] {
    let idx = find_key(p, key);
    if idx < 0 {
        return fallback;
    }
    return p.entries[(idx) & 31].value[..];
}

fn set_property(p: Properties&, key: const u8[:], value: const u8[:]) -> i64 {
    if key.len == 0 || key.len > 63 {
        return 1;
    }
    if value.len > 127 {
        return 3;
    }
    let idx = find_key(p, key);
    if idx >= 0 {
        p.entries[(idx) & 31].value = value;
        return 0;
    }
    if p.count >= 32 {
        return 4;
    }
    p.entries[(p.count) & 31] = PropEntry { key: key, value: value, line: 0 };
    p.count += 1;
    return 0;
}

fn format_properties(p: Properties&, out: u8[>..]&) -> i64 {
    for i in p.count {
        let k = p.entries[(i) & 31].key[..];
        let v = p.entries[(i) & 31].value[..];
        out.append(k);
        out.push(61);
        for c in v {
            if c == 10 {
                out.push(92); out.push(110);
            } else if c == 9 {
                out.push(92); out.push(116);
            } else if c == 13 {
                out.push(92); out.push(114);
            } else if c == 92 {
                out.push(92); out.push(92);
            } else {
                out.push(c);
            }
        }
        out.push(10);
    }
    return 0;
}

fn parse_properties(p: Properties&, input: const u8[:], max_entries: i64) -> i64 {
    var next = Properties { .. };
    var limit = max_entries;
    if limit <= 0 || limit > 32 {
        limit = 32;
    }
    var pos:     i64     = 0;
    var lineno:  i64     = 1;
    var val_buf: u8[>..] = [];
    while pos <= input.len {
        var end = pos;
        while end < input.len && input[end] != 10 {
            end += 1;
        }
        let line = input[pos..end];
        let ks, ke, vs, ve, has_kv = config_properties_core::split_prop_line(line);
        if has_kv {
            let key = config_properties_core::_k_sub(line[..], ks, ke);
            if key.len == 0 || key.len > 63 {
                p.error_line = lineno;
                p.error_code = 1;
                return 1;
            }
            let dup = find_key(next, key);
            if dup >= 0 {
                p.error_line = lineno;
                p.error_code = 2;
                return 2;
            }
            if !config_properties_core::unescape(config_properties_core::_k_sub(line[..], vs, ve), val_buf) || val_buf.len > 127 {
                p.error_line = lineno;
                p.error_code = 3;
                return 3;
            }
            if next.count >= limit {
                p.error_line = lineno;
                p.error_code = 4;
                return 4;
            }
            next.entries[(next.count) & 31] = PropEntry { key: key, value: val_buf[..], line: lineno };
            next.count += 1;
        }
        if end >= input.len {
            break;
        }
        pos = end + 1;
        lineno += 1;
    }
    for i in next.count {
        p.entries[(i) & 31] = next.entries[(i) & 31];
    }
    p.count = next.count;
    p.error_line = 0;
    p.error_code = 0;
    return 0;
}
