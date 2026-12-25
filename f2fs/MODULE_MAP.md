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
| Pack a folder into an image (mkfs + sload) | `f2fs.files`: `f2fs_file_pack`, `f2fs_file_plan`, `FileSink`, `DirData` | windows-x64 |
| Build an image from entries | `f2fs.writer`: `f2fs_plan`, `f2fs_write_image`, `f2fs_build`, `F2fsSpec`, `F2fsParams`, `F2fsPlan`, `F2fsGeo`, `DataSource`, `MemData`, `ImageSink`, `MemSink`, `f2fs_parse_manifest`, `f2fs_dentry_hash` | windows-x64 |
| Original feature flags | `f2fs.features`: `f2fs_match_features`, `f2fs_features` (adds encrypt, casefold with its encoding, verity to a written image; quota flags are not faked) | windows-x64 |
| Check an image (fsck-like) | `f2fs.check`: `f2fs_check` | windows-x64 |

Public import: `f2fs`; install with `daomai install tigr_f2fs`.
Direct dependencies: `tigr_fs` and `tigr_win32` (all of `f2fs`, `f2fs.files`, `f2fs.check` use `tigrfs_windows`; `f2fs.writer` has no file access of its own).

## Scope

Reads: superblock (two copies, checksum when the feature is on), checkpoint (two packs, the newest valid by version and CRC), NAT with the NAT bitmap and the NAT journal (compact and normal summary), node blocks, direct / indirect / double indirect block maps, inline data, inline dentries, dentry blocks, inline and node xattrs (24 byte xattr header), extra attributes, flexible inline xattr size, symlinks, device nodes.

Writes (`f2fs.writer`): 4096 byte blocks, 512 blocks per segment, one device, segment0 after a 2 MiB zone as mkfs.f2fs does. Superblock `feature` = 0x968: extra_attr, inode_checksum, flexible_inline_xattr, inode_crtime, sb_checksum (see README). Layout: superblock x2, checkpoint (2 segments, packs at `cp_blkaddr` and `+512`, versions 1 and 2, `UMOUNT | COMPACT_SUM`, compact data summary, SIT journal with the six current segments, node summaries at the end of the pack), SIT (copy 0), NAT (copy 0, nids 1 and 2 reserved), SSA, main area with six logs (hot/warm/cold data and node) each filling its own sections, six distinct current segments. Inodes: extra_isize 24, inode checksum, crtime; inline xattr area (50 words) when the inode has xattrs, xattr node when they do not fit; inline data up to the inode's space; inline dentries when the directory fits, otherwise dentry blocks placed in the kernel's hash buckets (`i_current_depth` set); files get direct / indirect / double indirect nodes and holes for all-zero blocks. Size: fixed `total_bytes`, or the smallest that fits plus `extra_bytes`; overprovision 5 % and reserved segments `(100/5 + 1 + 6) * segs_per_sec` as mkfs.f2fs, so the smallest image is about 72 MiB.

Not done:
- Compressed files (inode flag COMPR): the reader lists and flags them `compressed`, content refused; the writer refuses them.
- Encrypted directories and files: listed and flagged `encrypted`; names shown as `enc-<hex>`; extraction skips them; the writer refuses them.
- Multi device images (only the first device), 16 KB blocks (only 4096), casefold name hashing, quota files, fs-verity data, orphan inodes, NAT bits, checkpoint payload blocks, inline xattr ACL decoding (values returned raw), writing into an existing image.
- A sparse image must be turned into a raw image first (`tigr_sparse_img.sparse_file_to_raw`).

Not verified: Linux kernel mount, `fsck.f2fs`; the images pass `f2fs.check` and the reader only. See README "Verification and limits".

## Source ownership

Written from the format description. No upstream source is copied.

## Upstream references

- Linux kernel `Documentation/filesystems/f2fs.rst` and the on-disk structure definitions: the format. See `LICENSE-UPSTREAM`.
