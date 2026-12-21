namespace codec_ubjson;

import std;
import .internal.codec_ubjson_core;

struct UbContainer {
    optimized: bool = false,
    elem_type: u8   = 0,
    count:     i64  = 0,
    consumed:  i64  = 0,
}

inline fn ubjson_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_array_start"; }
    if rc == 2 { return "invalid_optimized_header"; }
    return "truncated_or_unclosed";
}

inline fn read_container(buf: const u8[:], out: UbContainer&) -> i64 {
    out = UbContainer { .. };
    if buf.len < 2 || buf[0] != 91 {
        return 1;
    }
    // Optimized typed+counted array: '[' '$' <type> '#' 'U' <count> <payload>
    if buf[1] == 36 {
        if buf.len < 6 || buf[3] != 35 || buf[4] != 85 {
            return 2;
        }
        let elem_t = buf[2];
        let elem_w = codec_ubjson_core::scalar_width(elem_t);
        if elem_w == 0 {
            return 2;
        }
        let cnt = buf[5] as i64;
        let need = 6 + cnt * elem_w;
        if need > buf.len {
            return 3;
        }
        out = UbContainer { optimized: true, elem_type: elem_t, count: cnt, consumed: need };
        return 0;
    }
    // Standard delimited array '[' (T|F|Z|U<byte>)* ']'
    var p:   i64 = 1;
    var cnt: i64 = 0;
    while p < buf.len {
        let m = buf[p];
        p += 1;
        if m == 93 {
            out = UbContainer { optimized: false, elem_type: 0, count: cnt, consumed: p };
            return 0;
        }
        if m == 84 || m == 70 || m == 90 {
            cnt += 1;
        } else if m == 85 || m == 105 {
            if p >= buf.len { return 3; }
            p += 1;
            cnt += 1;
        } else {
            return 2;
        }
    }
    return 3;
}
