# Project knowledge

## Code Pitfalls

- [LEARN:code] `cg.get_inst_coverage()` with default options → set `option.per_instance = 1` in the covergroup — applies when: reading per-instance coverage on VCS L-2016.06 (returns 0 or -1 otherwise, while `get_coverage()` is correct)
- [LEARN:code] `$sformatf("%s", ok ? "ACK" : "NACK")` prints " ACK" → select between `string` variables or arguments instead of literals (`pick()` in `i2c_pkg`) — applies when: building messages with `?:`, because the shorter literal is padded to the longer one
