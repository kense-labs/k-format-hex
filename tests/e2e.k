import std;
import format_hex from "..";
fn main() {
    var out = str(""); var row = 0; var col = 0;
    assert(format_hex::decode_hex("666F6f626172", false, out, row, col) == 0 && out[..] == "foobar");
    assert(format_hex::hex_diagnostic(format_hex::decode_hex("61\r\nb", true, out, row, col)) == "invalid length or padding" && row == 2 && col == 2);
    assert(format_hex::decode_hex("61\r\n6x", true, out, row, col) == 1 && row == 2 && col == 2 && out.len == 6);
    var encoded = str(""); let s = "\x00,|\r\n茶"; format_hex::encode_hex(s, false, encoded);
    assert(format_hex::decode_hex(encoded, false, out, row, col) == 0 && out[6..] == s);
    assert(format_hex::decode_hex("61=", false, out, row, col) == 2);
    print("E2E OK");
}
