import std;
import codec_ubjson from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for t_kind in 4 {
        for cnt in 0..3 {
            for trunc in 2 {
                // Optimized array: t_kind 0='U'(w=1), 1='I'(w=2), 2='l'(w=4), 3='?'(invalid)
                let marker: u8 = if t_kind == 0 { 85 } else if t_kind == 1 { 73 } else if t_kind == 2 { 108 } else { 63 };
                let w = if t_kind == 0 { 1 } else if t_kind == 1 { 2 } else if t_kind == 2 { 4 } else { 0 };
                var buf: u8[>..] = [];
                buf.push(91);
                buf.push(36);
                buf.push(marker);
                buf.push(35);
                buf.push(85);
                buf.push(cnt as! u8);
                let full_pay = if w > 0 { cnt * w } else { cnt };
                let pay = if trunc == 1 && full_pay > 0 { full_pay - 1 } else { full_pay };
                for j in pay { buf.push(7); }
                let expected = w > 0 && (trunc == 0 || cnt == 0);
                var c = codec_ubjson::UbContainer { .. };
                let rc = codec_ubjson::read_container(buf[..], c);
                let actual = rc == 0;
                let post = if expected {
                    c.optimized && c.count == cnt && c.consumed == 6 + cnt * w
                } else {
                    c.consumed == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    var ubuf: u8[>..] = [];
    let raw: u8[3] = [9, 8, 7];
    let ok = codec_ubjson::write_u8_array(raw, ubuf);
    var c1 = codec_ubjson::UbContainer { .. };
    let r1 = codec_ubjson::read_container(ubuf[..], c1);
    let pay = codec_ubjson::optimized_payload_slice(ubuf[..], c1);
    var bbuf: u8[>..] = [];
    let bv: bool[2] = [true, false];
    codec_ubjson::write_bool_array(bv, bbuf);
    var c2 = codec_ubjson::UbContainer { .. };
    let r2 = codec_ubjson::read_container(bbuf[..], c2);
    law(idx, true, ok && r1 == 0 && r2 == 0, pay.len == 3 && pay[2] == 7 && c2.count == 2 && codec_ubjson::scalar_width(108) == 4);
}
