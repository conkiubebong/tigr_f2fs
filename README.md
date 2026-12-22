# tigr_f2fs

F2FS (Flash-Friendly File System) image reader and extractor in pure Tigr: Android `userdata` / `data` partitions. Read only in v0.1.0.

See [the documentation](f2fs/docs/README.md).

## Install

```sh
daomai install tigr_f2fs
daomai install tigr_fs          # the image is read with tigrfs_windows.read_range
daomai install tigr_win32       # needed by tigr_fs on Windows
```

DaoMai 0.2.4 does not install dependencies, hence the extra lines.

## Import

```python
import f2fs
from f2fs.files import f2fs_file_extract
```

## Quick start

```python
from f2fs import f2fs_open, f2fs_walk

img = f2fs_open("userdata.raw")        # raw image; convert a sparse one with tigr_sparse_img first
for e in f2fs_walk(img):
    print(e.kind, oct(e.mode), e.uid, e.gid, e.size, e.path)
```

## Capabilities

- Superblock (2 copies, CRC), checkpoint (2 packs, newest valid), NAT with bitmap and journal, node blocks, direct / indirect / double indirect maps.
- Inline data, inline dentries, dentry blocks, xattrs (SELinux label, capabilities), symlinks, device nodes.
- Blocks are read on demand, so multi-gigabyte images do not go into memory.
- `f2fs_file_extract`: a folder with `rootfs` and a manifest `f2fs.txt` (mode, uid, gid, mtime, symlink target, SELinux label); unsafe names are refused.

Runtime: DaoMai/Tigr on Windows x64. Not supported: writing (mkfs/sload), compressed and encrypted files (listed, content skipped), multi device images. Tested on images built by the test suite from the format description; not yet on an image made by mkfs.f2fs.

## Origin

The format follows the Linux kernel f2fs documentation and on-disk structure definitions. No code from the kernel or f2fs-tools is included. See `f2fs/LICENSE-UPSTREAM`.