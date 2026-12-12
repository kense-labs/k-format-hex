namespace format_hex;
import std;
import .internal.radix;
fn hex_diagnostic(rc: i64) -> const u8[:] { return radix::message(rc); }
fn encode_hex(src: const u8[:], upper: bool, out: u8[>..]&) {
    let chars = if upper { "0123456789ABCDEF" } else { "0123456789abcdef" };
    radix::encode(src, chars, 4, 2, false, out);
}
fn decode_hex(src: const u8[:], wrapped: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64 {
    return radix::decode(src, "0123456789ABCDEF", 4, 2, false, true, wrapped, out, line, col);
}
