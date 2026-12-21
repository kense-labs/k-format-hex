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
    assert(format_hex::encoded_len(6) == 12);
    let dl, dlok = format_hex::decoded_len(12); assert(dlok && dl == 6);
    let _, dlbad = format_hex::decoded_len(11); assert(!dlbad);
    assert(format_hex::is_valid_hex("666F6f626172", false) && format_hex::is_valid_hex("61\r\n62\n", true));
    assert(!format_hex::is_valid_hex("61\r\n62", false) && !format_hex::is_valid_hex("61x", false) && !format_hex::is_valid_hex("612", false));
    var uhex: u8[>..] = []; format_hex::encode_u64(0x0123456789abcdef, true, uhex);
    assert(uhex[..] == "0123456789ABCDEF");
    let uv, uok = format_hex::decode_u64(uhex[..]); assert(uok && uv == 0x0123456789abcdef);
    let _, ubad = format_hex::decode_u64("xyz"); assert(!ubad);
    var big_hex: u8[80]  = [0xab; 80]; var henc: u8[>..] = []; format_hex::encode_hex(big_hex[..], false, henc);
    var hdec:    u8[>..] = []; var hl = 0; var hc = 0;
    assert(format_hex::decode_hex(henc[..], false, hdec, hl, hc) == 0 && hdec[..] == big_hex[..]);
    hdec.clear(); assert(format_hex::decode_hex(henc[..], true, hdec, hl, hc) == 0 && hdec[..] == big_hex[..]);
    henc[10] = 90; assert(format_hex::decode_hex(henc[..], false, hdec, hl, hc) == 1);
    assert(format_hex::decode_hex("aZ", false, hdec, hl, hc) == 1 && format_hex::decode_hex("a", false, hdec, hl, hc) == 2 && format_hex::decode_hex("Z", false, hdec, hl, hc) == 1);
    assert(format_hex::decode_hex("a\r\nb\n", true, hdec, hl, hc) == 0 && format_hex::decode_hex("a", true, hdec, hl, hc) == 2 && format_hex::decode_hex("Z", true, hdec, hl, hc) == 1);
    print("E2E OK");
}
