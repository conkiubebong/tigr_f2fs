# tigr_f2fs

F2FS (Flash-Friendly File System) in pure Tigr, for Android `userdata` / `data` partitions: an image **reader and extractor** (v0.1.0) and, since v0.2.0, an image **writer** (like `mkfs.f2fs` + `sload.f2fs`) and a structural **checker** (a small `fsck.f2fs`).

> **Linux mount compatibility of the written images is NOT verified.** No F2FS tool, kernel or reference image was available when v0.2.0 was written. The writer follows the on-disk format from the kernel sources as remembered and was reviewed against it, and its images pass the checker in this module and read back through the reader, but no real kernel or `fsck.f2fs` has seen them. See [Verification](#verification-and-limits).

See [the documentation](f2fs/docs/README.md).

## Install

```sh
daomai install tigr_f2fs
daomai install tigr_fs          # the image is read/written with tigrfs_windows
daomai install tigr_win32       # needed by tigr_fs on Windows
```

DaoMai 0.2.4 does not install dependencies, hence the extra lines.

## Import

```python
import f2fs
from f2fs.files import f2fs_file_extract, f2fs_file_pack
from f2fs.writer import f2fs_plan, f2fs_write_image
from f2fs.check import f2fs_check
```

## Quick start

Read:

```python
from f2fs import f2fs_open, f2fs_walk

img = f2fs_open("userdata.raw")        # raw image; convert a sparse one with tigr_sparse_img first
for e in f2fs_walk(img):
    print(e.kind, oct(e.mode), e.uid, e.gid, e.size, e.path)
```

Extract, edit, pack (the same `f2fs.txt` + `rootfs` folder both ways, so extract -> pack round-trips):

```python
from f2fs.files import f2fs_file_extract, f2fs_file_pack
from f2fs.check import f2fs_check

f2fs_file_extract("userdata.raw", "work\\data")                  # work\data\f2fs.txt + work\data\rootfs\
plan = f2fs_file_pack("work\\data", "new.img")                   # smallest image that fits
plan = f2fs_file_pack("work\\data", "new.img", total_bytes=6442450944, label="userdata")   # fixed size
print(plan.total_bytes, plan.inodes, plan.valid_blocks)
print(f2fs_check("new.img"))                                       # [] when consistent
```

## Capabilities

- Reader: superblock (2 copies, CRC), checkpoint (2 packs, newest valid), NAT with bitmap and journal, node blocks, direct / indirect / double indirect maps, inline data, inline dentries, dentry blocks, xattrs, symlinks, device nodes. Blocks are read on demand, so multi-gigabyte images do not go into memory.
- `f2fs_file_extract`: a folder with `rootfs` and a manifest `f2fs.txt` (mode, uid, gid, mtime, symlink target, SELinux label, capabilities); unsafe names are refused.
- Writer (`f2fs.writer`, `f2fs.files.f2fs_file_pack`): superblock (two copies, CRC), checkpoint (two packs, CRC, compact summary, SIT journal), SIT, NAT, SSA, main area with six logs, root directory, directory entries placed in the kernel's hash buckets, inline data / inline dentries when the content fits, regular files (direct / indirect / double indirect node blocks, holes for all-zero blocks), symlinks, device nodes, fifos, sockets, hard links, xattrs (`security.selinux`, `security.capability`, `user.`, `trusted.`; inline xattr area plus xattr node). Options: label, uuid, total size (or smallest fit plus free space), overprovision, reserved segments, segments per section.
- Checker (`f2fs.check.f2fs_check`): checksums, geometry, checkpoint, NAT / SIT / SSA consistency, checkpoint counters, no overlapping blocks, inode checksums and link counts, directory hashing and placement, xattr areas.

**Feature flags written** (superblock `feature` = `0x968`): `extra_attr` (0x8), `inode_checksum` (0x20), `flexible_inline_xattr` (0x40), `inode_crtime` (0x100), `sb_checksum` (0x800). Not set: encrypt, project/quota, verity, casefold, compression, lost+found, readonly, blkzoned. Android's `mkfs.f2fs` default set additionally has `encrypt,quota,project_quota,verity,lost+found,compression`: those need extra structures (quota files, verity data) the writer does not create.

Runtime: DaoMai/Tigr on Windows x64.

## Verification and limits

Verified here (Windows x64, `tests/run_tests.ps1`): the reader against images built by its own test builder; the writer by (1) round trip through the reader (extract(pack(dir)) equals dir, also byte-identical images when packing an extracted folder again), including a 500-million-block sparse file that uses every node level, a directory with 1300 entries (several dentry blocks, hash levels) and files at every size boundary; (2) `f2fs_check`, written independently of the writer, plus mutation tests (every corruption kind must be reported); (3) the structure constants cross-checked against the F2FS on-disk format (kernel `f2fs.h` / `node.h` / `segment.h` / `hash.c` knowledge) and an independent read-through of the writer against it.

Not verified: mounting on a real Linux kernel, `fsck.f2fs`, Android's `make_f2fs`. Points where a real kernel could disagree and the code could not be tested:
- the directory entry hash (`f2fs_dentry_hash`, TEA based) and bucket placement: a mistake would make files unfindable by name on Linux (the reader here does not use the hash);
- the NAT entries of the reserved node and meta inodes (block address 1, like mkfs.f2fs' `update_nat_root`);
- the inode checksum, checkpoint and superblock CRC formulas (all `crc32_le` with the seeds the kernel uses).

Not supported: compressed and encrypted files (the reader lists them; the writer refuses them), multi-device images, 16 KB blocks, casefold, quota files, fs-verity, orphan inodes, NAT bits, a checkpoint payload (images larger than about 800 GB), writing into an existing image. A sparse image must be turned into a raw image first (`tigr_sparse_img.sparse_file_to_raw`). Writing reads every file twice (once to find all-zero blocks).

v0.2.0 also fixes the reader: the xattr header is 24 bytes (magic, refcount, 16 reserved bytes), not 8, as in the kernel; v0.1.0 read xattrs of real images wrongly.

## Origin

The format follows the Linux kernel f2fs documentation and on-disk structure definitions. No code from the kernel or f2fs-tools is included. See `f2fs/LICENSE-UPSTREAM`.
