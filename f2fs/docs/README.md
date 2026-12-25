# tigr_f2fs documentation

- [Quick start and API](quick-start.md)
- [Writer: packing a folder into an image](writer.md)
- [Manifest f2fs.txt](manifest.md)
- [On-disk layout as implemented](format.md)

`import f2fs.features`: `f2fs_match_features(path, feature)` puts an original image's encrypt, casefold and verity flags back on a written image (Android userdata); `f2fs_features(path)` reads the flags.