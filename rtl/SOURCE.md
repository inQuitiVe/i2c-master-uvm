# Origin of the design under test

OpenCores I2C master core by Richard Herveille, Verilog version, unmodified.

| | |
|---|---|
| Upstream | https://opencores.org/projects/i2c, SVN trunk, revision 76 |
| Fetched from | https://github.com/freecores/i2c, commit `dba90b2e048987c0f67a6b7037697633c466629b` |
| Date | 2026-12-22 |
| Check | every file below is byte-identical to the OpenCores SVN trunk copy (2026-12-22) |
| License | permissive, in each file header: use and distribution without restriction if the copyright notice and disclaimer are kept |

Later commits of the GitHub mirror add I2C slave support to the RTL, so its
latest version is a different design and is not used here.

`bench_orig/` holds the testbench shipped with the core. The core specification
(`doc/i2c_specs.pdf`, title page Rev. 0.9, July 3, 2003) is not copied into
this repository.

## SHA-256

```
1f9e5988d047897d5322a06095e209750d21712d2d2c6936703cb8fc802ca527  rtl/i2c/i2c_master_bit_ctrl.v
fabdde9ac23c96333eda6de38d5c96c979075e064954d6f3ff0eab221dc060f4  rtl/i2c/i2c_master_byte_ctrl.v
64fa14fb58af069c5b497cbefca28945761d69ba2ce3482a557170026de39d16  rtl/i2c/i2c_master_defines.v
25e1f2d83aa7747378c9e20c45f0425293891fb974b33275d4934b9ae5221a87  rtl/i2c/i2c_master_top.v
51d0bd23e68fff1dc81b7e51aed20d46b743807bbadc1265bdbd34c1f1465c8f  rtl/i2c/timescale.v
e57e0da6ee8e32abefac4b657c7f708b2a6be015322019c89ef0d84c5f9970e7  bench_orig/i2c_slave_model.v
b7c02d82f8ba2293bb4974805cd9e6e8e08a46fb991e72208309ec7fa31395bf  bench_orig/tst_bench_top.v
7d4531f80b97964673dce5538c0c4c052ab963aad17922a18ed508cd90dd142c  bench_orig/wb_master_model.v
d65ab1bc90ddaf8e73cc7005a4dd8a941230ba43fad42d99a390c36bc5d43758  doc/i2c_specs.pdf
```
