namespace etl_binlog_core;

import std;

inline fn ev_crc(buf: const u8[:], lo: i64, hi: i64) -> u8 {
    var h: i64 = 11;
    for i in lo..hi { h = (h * 29 + (buf[i] as! i64)) % 251; }
    return h as! u8;
}
