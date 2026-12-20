import std;
import etl_binlog from "..";

fn main() {
    var frame: u8[>..] = [];
    etl_binlog::build_event(frame, 2, 7, "row");
    let r = etl_binlog::parse_event(frame[..]);
    assert(r.ok && r.ev_type == 2 && r.table_id == 7 && r.payload_len == 3);

    frame[frame.len - 1] = frame[frame.len - 1] ^ 1;
    let bad = etl_binlog::parse_event(frame[..]);
    assert(!bad.ok && bad.rc == 3);
    assert(etl_binlog::binlog_diagnostic(bad.rc) == "corrupted binlog event checksum");
    print("E2E OK");
}
