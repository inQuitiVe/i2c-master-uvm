# Project knowledge

## Code Pitfalls

- [LEARN:code] `cg.get_inst_coverage()` with default options → set `option.per_instance = 1` in the covergroup — applies when: reading per-instance coverage on VCS L-2016.06 (returns 0 or -1 otherwise, while `get_coverage()` is correct)
