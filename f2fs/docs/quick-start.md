# Quick start

An F2FS partition image from a ROM (`userdata.img`, `data.img`) is often a sparse image. Convert it first:

```python
from sparse_img.files import sparse_file_to_raw
sparse_file_to_raw("userdata.img", "userdata.raw")
```

Read:

```python
from f2fs import f2fs_open, f2fs_walk, f2fs_lookup, f2fs_inode, f2fs_read_file, f2fs_selinux

img = f2fs_open("userdata.raw")                 # reads blocks on demand, not the whole file
print(img.volume_name, img.cp_ver)
for e in f2fs_walk(img):                        # parents before children
    print(e.kind, oct(e.mode), e.uid, e.gid, e.size, e.path, e.selinux)
ino = f2fs_inode(img, f2fs_lookup(img, "/system/etc/hosts"))
data = f2fs_read_file(img, ino)                 # or f2fs_read_data(img, ino, offset, count)
```

Extract into a folder (`rootfs` plus the manifest `f2fs.txt`):

```python
from f2fs.files import f2fs_file_extract
f2fs_file_extract("userdata.raw", "out")
```

Pack a folder back (same layout; smallest image, or a fixed size) and check it:

```python
from f2fs.files import f2fs_file_pack
from f2fs.check import f2fs_check
plan = f2fs_file_pack("out", "new.img", total_bytes=0, label="userdata")
print(f2fs_check("new.img"))   # [] = consistent
```

See [writer.md](writer.md) and [manifest.md](manifest.md). Mounting on Linux is not verified.

Manifest line (tab separated): kind, mode, uid, gid, mtime, size, ino, nlink, rdevmajor, rdevminor, name, link target, selinux label, capabilities (hex). Symlinks, devices, fifos and sockets are only in the manifest. Compressed and encrypted items appear with kind `compressed` / `encrypted` and no file.

Errors: every problem in the image raises `ValueError` with an `f2fs:` message. Extraction refuses names that are empty, absolute, contain `..`, `:`, a tab or a newline.

Memory: only metadata blocks are cached (up to 512 blocks); file content is streamed in 1 MiB pieces.