# Writer

```python
from f2fs.files import f2fs_file_pack, f2fs_file_plan
plan = f2fs_file_pack("work\\data", "new.img", total_bytes=0, extra_bytes=0, label="", overprovision=5, segs_per_sec=1)
```

- `total_bytes` = 0: smallest image that fits, plus `extra_bytes` of free space. Otherwise the exact size (error if too small). Smallest possible image is about 72 MiB (mkfs.f2fs reserves 27 segments plus the metadata areas).
- `f2fs_file_plan` computes the plan without writing. The returned `F2fsPlan` has `total_bytes`, `inodes`, `nodes`, `data_blocks`, `valid_blocks`.
- Lower level (`f2fs.writer`): `f2fs_plan` then `f2fs_write_image`; `f2fs_build` does both into memory. `F2fsSpec` describes an item, `F2fsParams` the options (label, uuid, total_bytes, extra_bytes, overprovision, reserved_segments, segs_per_sec, mkfs_time, default_mtime, holes, inline_data, inline_dentry), `DataSource.read` supplies file content (optionally `data_runs` for huge sparse sources), `ImageSink` receives only non-zero blocks.
- All-zero blocks of a file become holes. Directory contents are placed as the kernel's hash buckets.
- Check the result with `f2fs.check.f2fs_check(path)`: it returns a list of problems, empty when consistent.

## Feature flags written

Superblock `feature` = `0x968`: `extra_attr` 0x8, `inode_checksum` 0x20, `flexible_inline_xattr` 0x40, `inode_crtime` 0x100, `sb_checksum` 0x800. Not set: encrypt, quota, project_quota, verity, casefold, compression, lost+found, readonly, blkzoned. extra_isize is 24. The checkpoint flags are `UMOUNT | COMPACT_SUM`.

## Limits

Linux mounting is **not verified** (no kernel, `fsck.f2fs` or reference image was available). Block size 4096 only, one device, no compression / encryption / casefold / quota / verity / orphan inodes, no NAT bits. Risky from-memory points: directory entry hash, reserved NAT entries 1 and 2 (address 1), CRC seeds.