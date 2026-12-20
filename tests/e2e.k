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
    // edge coverage
    let short_b: u8[3] = [0xFE, 1, 1];
    let e_hdr = etl_binlog::parse_event(short_b[..]);
    assert(!e_hdr.ok && e_hdr.rc == 1 && etl_binlog::binlog_diagnostic(e_hdr.rc) == "invalid binlog header or magic");
    let bad_et: u8[5] = [0xFE, 9, 1, 0, 0];
    let e_et = etl_binlog::parse_event(bad_et[..]);
    assert(!e_et.ok && e_et.rc == 2 && etl_binlog::binlog_diagnostic(e_et.rc) == "unsupported binlog event type");
    let bad_len: u8[5] = [0xFE, 1, 1, 5, 0];
    let e_len = etl_binlog::parse_event(bad_len[..]);
    assert(!e_len.ok && e_len.rc == 1);
    print("E2E OK");
}
