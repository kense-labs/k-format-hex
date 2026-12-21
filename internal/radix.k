namespace radix;
import std;
let HEX_LUT: i8[256] = [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, -1, -1, -1, -1, -1, -1, -1, 10, 11, 12, 13, 14, 15, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 10, 11, 12, 13, 14, 15, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1];
inline fn message(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid character"; } if rc == 2 { return "invalid length or padding"; } if rc == 3 { return "nonzero tail bits"; } return "invalid options"; }

inline fn encode(src: const u8[:], alphabet: const u8[:], width: i64, quantum: i64, padded: bool, out: u8[>..]&) {
    let a = alphabet[0..16];
    var buf: u8[64] = [0; 64];
    var pos: i64    = 0;
    let n = src.len;
    while pos >= 0 && pos + 32 <= n {
        let sl = src[pos..pos + 32];
        for i in 32 {
            let c = sl[i];
            buf[i * 2] = a[((c >> 4) & 15) as i64];
            buf[i * 2 + 1] = a[(c & 15) as i64];
        }
        out.append(buf[..]);
        pos += 32;
    }
    if pos >= 0 && pos < n {
        let rem = n - pos;
        let sl = src[pos..n];
        for i in rem {
            let c = sl[i];
            buf[(i * 2) & 63] = a[((c >> 4) & 15) as i64];
            buf[(i * 2 + 1) & 63] = a[(c & 15) as i64];
        }
        out.append(buf[0..rem * 2]);
    }
}

fn decode(src: const u8[:], alphabet: const u8[:], width: i64, quantum: i64, padded: bool, fold: bool, wrapped: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64 {
    let n = src.len;
    if !wrapped {
        var temp: u8[>..] = [];
        var buf:  u8[64]  = [0; 64];
        var p:    i64     = 0;
        while p >= 0 && p + 128 <= n {
            let sl = src[p..p + 128];
            for i in 64 {
                let hi = HEX_LUT[sl[i * 2] as i64] as i64;
                let lo = HEX_LUT[sl[i * 2 + 1] as i64] as i64;
                if (hi | lo) < 0 { let badc = if hi < 0 { sl[i * 2] } else { sl[i * 2 + 1] }; line = 1; col = p + i * 2 + (if hi < 0 { 1 } else { 2 }); return if badc == 61 { 2 } else { 1 }; }
                buf[i] = ((hi << 4) | lo) as! u8;
            }
            temp.append(buf[..]);
            p += 128;
        }
        var bi: i64 = 0;
        while p >= 0 && p + 2 <= n {
            let hi = HEX_LUT[src[p] as i64] as i64;
            if hi < 0 { line = 1; col = p + 1; return if src[p] == 61 { 2 } else { 1 }; }
            let lo = HEX_LUT[src[p + 1] as i64] as i64;
            if lo < 0 { line = 1; col = p + 2; return if src[p + 1] == 61 { 2 } else { 1 }; }
            buf[bi & 63] = ((hi << 4) | lo) as! u8; bi += 1; p += 2;
        }
        if bi > 0 { temp.append(buf[0..bi]); }
        if p >= 0 && p < n {
            let hi = HEX_LUT[src[p] as i64] as i64;
            if hi < 0 { line = 1; col = p + 1; return if src[p] == 61 { 2 } else { 1 }; }
            line = 1; col = n + 1; return 2;
        }
        line = 1; col = n + 1; out.append(temp); return 0;
    }
    var temp: u8[>..] = [];
    var buf:  u8[64]  = [0; 64];
    var bi:   i64     = 0;
    var has_hi = false; var hi_val: i64 = 0;
    var p: i64 = 0; var row: i64 = 1; var column: i64 = 1;
    while p >= 0 && p < n {
        line = row; col = column; let c = src[p]; p += 1;
        if c == 10 || c == 13 {
            if c == 13 && p < n && src[p] == 10 { p += 1; }
            row += 1; column = 1; continue;
        }
        column += 1;
        let x = HEX_LUT[c as i64] as i64;
        if x < 0 { return if c == 61 { 2 } else { 1 }; }
        if !has_hi { hi_val = x; has_hi = true; }
        else {
            buf[bi & 63] = ((hi_val << 4) | x) as! u8; bi += 1; has_hi = false;
            if bi == 64 { temp.append(buf[..]); bi = 0; }
        }
    }
    line = row; col = column;
    if has_hi { return 2; }
    if bi > 0 { temp.append(buf[0..bi]); }
    out.append(temp); return 0;
}
