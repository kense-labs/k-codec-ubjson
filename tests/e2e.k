import std;
import codec_ubjson from "..";

fn main() {
    var c = codec_ubjson::UbContainer { .. };
    // Optimized array: [$U#U\x03\x01\x02\x03
    let opt: u8[9] = [91, 36, 85, 35, 85, 3, 1, 2, 3];
    assert(codec_ubjson::read_container(opt, c) == 0 && c.optimized && c.count == 3 && c.consumed == 9);
    let pay = codec_ubjson::optimized_payload_slice(opt, c);
    assert(pay.len == 3 && pay[0] == 1 && pay[2] == 3);

    // Standard array: [T, F, U 9]
    let std_arr: u8[6] = [91, 84, 70, 85, 9, 93];
    assert(codec_ubjson::read_container(std_arr, c) == 0 && !c.optimized && c.count == 3 && c.consumed == 6);

    // Invalid type marker in optimized array rejected
    let bad_t: u8[7] = [91, 36, 88, 35, 85, 1, 0];
    let rc_b = codec_ubjson::read_container(bad_t, c);
    assert(rc_b == 2 && codec_ubjson::ubjson_diagnostic(rc_b) == "invalid_optimized_header");

    // Missing array start, short optimized header, truncated optimized/standard arrays & diagnostic
    let no_arr: u8[1] = [0];
    assert(codec_ubjson::read_container(no_arr, c) == 1);
    let short_opt: u8[3] = [91, 36, 85];
    assert(codec_ubjson::read_container(short_opt, c) == 2);
    let trunc_opt: u8[7] = [91, 36, 85, 35, 85, 5, 1];
    assert(codec_ubjson::read_container(trunc_opt, c) == 3);
    let unclosed: u8[2] = [91, 84];
    assert(codec_ubjson::read_container(unclosed, c) == 3);
    assert(codec_ubjson::ubjson_diagnostic(3) == "truncated_or_unclosed");

    // New APIs: scalar_width, write_u8_array, write_bool_array
    assert(codec_ubjson::scalar_width(85) == 1 && codec_ubjson::scalar_width(108) == 4 && codec_ubjson::scalar_width(63) == 0);
    var ubuf: u8[>..] = [];
    let raw: u8[3] = [9, 8, 7];
    assert(codec_ubjson::write_u8_array(raw, ubuf));
    assert(codec_ubjson::read_container(ubuf[..], c) == 0 && c.optimized && c.count == 3);
    var bbuf: u8[>..] = [];
    let bv: bool[2] = [true, false];
    codec_ubjson::write_bool_array(bv, bbuf);
    assert(codec_ubjson::read_container(bbuf[..], c) == 0 && !c.optimized && c.count == 2);
    print("E2E OK");
}
