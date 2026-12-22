# Module map

## Capabilities

| Capability | Public API | Verified target |
| --- | --- | --- |
| Open an image (file, range, bytes) | `f2fs_open`, `f2fs_open_bytes`, `f2fs_is_image`, `F2fsImage` | windows-x64 |
| Inodes and file data | `f2fs_inode`, `f2fs_read_data`, `f2fs_read_file`, `f2fs_readlink`, `f2fs_rdev`, `f2fs_block_addr`, `F2fsInode` | windows-x64 |
| Directories | `f2fs_read_dir`, `f2fs_lookup`, `f2fs_walk`, `F2fsDirEntry`, `F2fsEntry` | windows-x64 |
| Extended attributes | `f2fs_xattrs`, `f2fs_xattr_get`, `f2fs_selinux`, `F2fsXattr` | windows-x64 |
| Checksum | `f2fs_crc32` | windows-x64 |
| Extract to a folder with a manifest | `f2fs.files`: `f2fs_file_extract`, `f2fs_extract_image`, `f2fs_manifest_line` | windows-x64 |

Public import: `f2fs`; install with `daomai install tigr_f2fs`.
Direct dependencies: `tigr_fs` and `tigr_win32` (both `f2fs` and `f2fs.files` read the image with `tigrfs_windows.read_range`).

## Scope (v0.1.0: read only)

Reads: superblock (two copies, checksum when the feature is on), checkpoint (two packs, the newest valid by version and CRC), NAT with the NAT bitmap and the NAT journal (compact and normal summary), node blocks, direct / indirect / double indirect block maps, inline data, inline dentries, dentry blocks, inline and node xattrs, extra attributes, flexible inline xattr size, symlinks, device nodes.

Not done:
- Writing (mkfs.f2fs, sload.f2fs, any change to an image). Planned for a later version.
- Compressed files (inode flag COMPR): listed and flagged `compressed`, content refused.
- Encrypted directories and files: listed and flagged `encrypted`; names shown as `enc-<hex>`; extraction skips them.
- Multi device images (only the first device), 16 KB blocks (only 4096), casefold name hashing, SIT/SSA validation, orphan inodes, quota files, fs-verity data, inline xattr ACL decoding (values returned raw).
- A sparse image must be turned into a raw image first (`tigr_sparse_img.sparse_file_to_raw`).

Not yet verified on an image produced by mkfs.f2fs or by Android; see LICENSE-UPSTREAM.

## Source ownership

Written from the format description. No upstream source is copied.

## Upstream references

- Linux kernel `Documentation/filesystems/f2fs.rst` and the on-disk structure definitions: the format. See `LICENSE-UPSTREAM`.