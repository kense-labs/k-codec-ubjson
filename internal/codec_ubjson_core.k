namespace codec_ubjson_core;

import std;

inline fn scalar_width(marker: u8) -> i64 {
    if marker == 105 || marker == 85 { return 1; } // 'i', 'U'
    if marker == 73 { return 2; } // 'I'
    if marker == 108 { return 4; } // 'l'
    if marker == 76 { return 8; } // 'L'
    return 0;
}
