import std;
import etl_binlog from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for et in 0..5 {
        for bad_m in 0..2 {
            for bad_c in 0..2 {
                var f: u8[>..] = [];
                etl_binlog::build_event(f, et, 3, "ab");
                if bad_m == 1 { f[0] = 0x10; }
                if bad_c == 1 { f[f.len - 1] = f[f.len - 1] ^ 1; }
                let exp = et >= 1 && et <= 3 && bad_m == 0 && bad_c == 0;
                let r = etl_binlog::parse_event(f[..]);
                let post = if exp { r.rc == 0 && r.ev_type == et && r.table_id == 3 && r.payload_len == 2 } else { r.rc > 0 && r.ev_type == 0 };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
