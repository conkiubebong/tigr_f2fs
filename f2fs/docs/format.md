# Format as implemented

All integers are little endian; blocks are 4096 bytes; a segment is 512 blocks.

- Superblock: block 0 and block 1, at byte offset 1024 inside the block. Magic `0xF2F52010`, block geometry, area start addresses (`cp_blkaddr`, `sit_blkaddr`, `nat_blkaddr`, `ssa_blkaddr`, `main_blkaddr`), `root_ino`, volume name (UTF-16), `feature` at offset 2180. With feature `SB_CHKSUM` (0x800) a CRC at `checksum_offset` covers the bytes before it.
- Checkpoint: two packs, at `cp_blkaddr` and `cp_blkaddr + 512`. The header block holds `checkpoint_ver`, flags, counts, the SIT and NAT version bitmaps (offset 192) and a CRC at `checksum_offset`; the last block of the pack (`cp_pack_total_block_count`) repeats the header. A pack is valid when both CRCs match and the versions agree; the higher version wins.
- NAT: entries of 9 bytes (version, ino, block address), 455 per block. Each NAT block exists twice (`+512` blocks apart); a set bit (MSB first) in the NAT bitmap selects the second copy. The journal in the checkpoint's data summary (compact: start of the summary block, otherwise offset 3584) overrides the NAT blocks.
- Node block: 4072 bytes of body, a 24 byte footer (nid, ino, flag, checkpoint version, next address). The footer nid is checked on every read.
- Inode: mode, flags, uid, gid, size, times, name, then `i_addr[]` (923 words, fewer with extra attributes or an inline xattr area) and five node ids (two direct, two indirect, one double indirect, 1018 entries each). Inline data starts one word into `i_addr`. Inline dentries use the same area: bitmap, reserved bytes, 11 byte entries, 8 byte name slots.
- Dentry block: 27 bytes of bitmap, 3 reserved, 214 entries of 11 bytes (hash, ino, name length, type), 214 name slots of 8 bytes. A longer name takes consecutive slots.
- Xattr: header magic `0xF2F52011`, entries of (index, name length, value length, name, value) padded to 4 bytes, ended by a zero word. The header is 24 bytes (magic, refcount, 16 reserved). The inline area (end of the inode) and the xattr node form one continuous buffer.
## Writer layout

Segment 0 starts after a 2 MiB zone: superblocks, checkpoint (2 segments, two packs), SIT, NAT, SSA, then the main area with six logs (hot/warm/cold data and node), each filling its own sections. Directory dentry blocks go to hot data, file data to warm data, directory inodes/dnodes to hot node, file inodes/dnodes to warm node, indirect and xattr nodes to cold node. Features written: 0x968 (see writer.md). Inode checksum: crc32 seeded with crc(~0, uuid) over ino, generation and the inode with its checksum field zeroed.
