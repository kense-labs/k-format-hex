# format_hex API

Import as `format_hex`.

```k
fn hex_diagnostic(rc: i64) -> const u8[:]
fn encoded_len(src_len: i64) -> i64
fn decoded_len(hex_len: i64) -> i64, bool
fn encode_hex(src: const u8[:], upper: bool, out: u8[>..]&)
fn decode_hex(src: const u8[:], wrapped: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64
fn is_valid_hex(src: const u8[:], wrapped: bool) -> bool
fn encode_u64(v: u64, upper: bool, out: u8[>..]&)
fn decode_u64(src: const u8[:]) -> u64, bool
```
