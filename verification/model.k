import std;
import format_hex from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for byte in 256 {
        var src = str(""); src.push(byte as u8); var encoded = str(""); format_hex::encode_hex(src, true, encoded);
        let want = "0123456789ABCDEF"; let high = want[byte / 16]; let low = want[byte % 16];
        for mode in 3 {
            var s = str(""); s.push(high); if mode == 1 { s.append("\r\n"); } s.push(if mode == 2 { 71 } else { low });
            var out = str("!"); var row = 0; var col = 0; let rc = format_hex::decode_hex(s, true, out, row, col);
            let ok = encoded.len == 2 && encoded[0] == high && encoded[1] == low && (if mode != 2 { out[1..] == src[..] } else { out.len == 1 && row == 1 && col == 2 && rc == 1 });
            law(k, mode != 2, rc == 0, ok); k += 1;
        } }
    var uhex: u8[>..] = []; format_hex::encode_u64(0xdeadbeef01234567, false, uhex);
    let uv, uok = format_hex::decode_u64(uhex[..]);
    let dl, dlok = format_hex::decoded_len(uhex.len);
    law(k, true, uok, uv == 0xdeadbeef01234567 && dlok && dl == 8 && format_hex::encoded_len(8) == 16 && format_hex::is_valid_hex(uhex[..], false));
}
