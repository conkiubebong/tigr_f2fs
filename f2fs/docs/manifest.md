# Manifest `f2fs.txt`

Names that differ only by letter case, or that Windows cannot hold, are stored under another name in `rootfs` (`Name~2`). A `d<TAB>path<TAB>path below rootfs` line records each, and packing gives them their real names back.

`f2fs_file_extract` writes it next to `rootfs\`; `f2fs_file_pack` reads it. One line per item, tab separated:

`kind  mode  uid  gid  mtime  size  ino  nlink  rdevmajor  rdevminor  name  linktarget  selinux  caps`

- kind: `dir`, `file`, `symlink`, `chr`, `blk`, `fifo`, `sock` (`compressed` / `encrypted` appear only when extracting; packing them is refused).
- mode: octal permission bits; mtime in seconds; caps: the `security.capability` value in hex.
- Hard links: lines with the same `ino` and `nlink` > 1 are linked (the later ones become links to the first).
- Pack takes file sizes from the files on disk; files in `rootfs` that are not listed get mode 0644 (dirs 0755), uid/gid 0; a listed file that does not exist is an error.