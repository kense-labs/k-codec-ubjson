import std;
import codec_ubjson from "..";

fn main() {
    var c = codec_ubjson::UbContainer { .. };
    // Optimized array: [$U#U\x03\x01\x02\x03
    let opt: u8[9] = [91, 36, 85, 35, 85, 3, 1, 2, 3];
    assert(codec_ubjson::read_container(opt, c) == 0 && c.optimized && c.count == 3 && c.consumed == 9);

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
    print("E2E OK");
}
