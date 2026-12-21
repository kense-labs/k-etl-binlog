namespace etl_binlog;

import std;
import .internal.etl_binlog_core;

struct BinlogEvent {
    ok:          bool = false,
    rc:          i64  = 0,
    ev_type:     i64  = 0,
    table_id:    i64  = 0,
    payload_len: i64  = 0,
}

inline fn binlog_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid binlog header or magic"; }
    if rc == 2 { return "unsupported binlog event type"; }
    return "corrupted binlog event checksum";
}

inline fn build_event(out: u8[>..]&, ev_type: i64, table_id: i64, payload: const u8[:]) {
    out.push(0xFE);
    out.push(ev_type as! u8);
    out.push(table_id as! u8);
    out.push(payload.len as! u8);
    for i in 0..payload.len { out.push(payload[i]); }
    let c = etl_binlog_core::ev_crc(out[..], 0, out.len);
    out.push(c);
}

inline fn parse_event(buf: const u8[:]) -> BinlogEvent {
    if buf.len < 5 || buf[0] != 0xFE {
        return BinlogEvent { ok: false, rc: 1, .. };
    }
    let et = buf[1] as! i64;
    let tid = buf[2] as! i64;
    let plen = buf[3] as! i64;
    if et < 1 || et > 3 || tid <= 0 {
        return BinlogEvent { ok: false, rc: 2, .. };
    }
    let end = 4 + plen;
    if end + 1 != buf.len {
        return BinlogEvent { ok: false, rc: 1, .. };
    }
    if buf[end] != etl_binlog_core::ev_crc(buf, 0, end) {
        return BinlogEvent { ok: false, rc: 3, .. };
    }
    return BinlogEvent { ok: true, rc: 0, ev_type: et, table_id: tid, payload_len: plen };
}
