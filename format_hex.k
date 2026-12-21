namespace format_hex;
import std;
import .internal.radix;

const HEX_UPPER = "0123456789ABCDEF";
const HEX_LOWER = "0123456789abcdef";

inline fn hex_nibble(c: u8) -> i64 {
    if c >= 48 && c <= 57 { return (c - 48) as i64; }
    let lc = c | 32;
    if lc >= 97 && lc <= 102 { return (lc - 87) as i64; }
    return -1;
}

inline fn hex_diagnostic(rc: i64) -> const u8[:] {
    return radix::message(rc);
}

inline fn encoded_len(src_len: i64) -> i64 {
    return if src_len <= 0 { 0 } else { src_len * 2 };
}

inline fn decoded_len(hex_len: i64) -> i64, bool {
    if hex_len < 0 || (hex_len & 1) != 0 { return 0, false; }
    return hex_len >> 1, true;
}

fn encode_hex(src: const u8[:], upper: bool, out: u8[>..]&) {
    let chars = if upper { HEX_UPPER } else { HEX_LOWER };
    for b in src {
        out.push(chars[(b >> 4) & 15]);
        out.push(chars[b & 15]);
    }
}

fn decode_hex(src: const u8[:], wrapped: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64 {
    line = 1;
    col = 1;
    let saved = out.len;
    var have_hi = false;
    var hi: u8 = 0;
    let n = src.len;
    var i: i64 = 0;
    while i >= 0 && i < n {
        let c = src[i];
        i += 1;
        if wrapped && (c == 10 || c == 13) {
            if c == 13 && i < n && src[i] == 10 { i += 1; }
            line += 1;
            col = 1;
            continue;
        }
        let v = hex_nibble(c);
        if v < 0 {
            while out.len > saved { out.pop(); }
            if c == 61 { return 2; }
            return 1;
        }
        if !have_hi {
            hi = (v as u8) << 4;
            have_hi = true;
        } else {
            out.push(hi | (v as u8));
            have_hi = false;
        }
        col += 1;
    }
    if have_hi {
        while out.len > saved { out.pop(); }
        return 2;
    }
    return 0;
}

fn is_valid_hex(src: const u8[:], wrapped: bool) -> bool {
    var odd = false;
    let n = src.len;
    var i: i64 = 0;
    while i >= 0 && i < n {
        let c = src[i];
        i += 1;
        if wrapped && (c == 10 || c == 13) {
            if c == 13 && i < n && src[i] == 10 { i += 1; }
            continue;
        }
        if hex_nibble(c) < 0 { return false; }
        odd = !odd;
    }
    return !odd;
}

inline fn encode_u64(v: u64, upper: bool, out: u8[>..]&) {
    let chars = if upper { HEX_UPPER } else { HEX_LOWER };
    var shift: i64 = 60;
    while shift >= 0 {
        out.push(chars[((v >> (shift as u64)) & 15) as i64]);
        shift -= 4;
    }
}

inline fn decode_u64(src: const u8[:]) -> u64, bool {
    if src.len == 0 || src.len > 16 { return 0, false; }
    var acc: u64 = 0;
    for c in src {
        let v = hex_nibble(c);
        if v < 0 { return 0, false; }
        acc = (acc << 4) | (v as u64);
    }
    return acc, true;
}
