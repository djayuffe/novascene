# Music

`fetch_music.py` downloads the playlist from Modland into `music/`, which git ignores.
`fetch_music.py --list` shows the catalogue. File size and format signature are checked.

Put your own modules in `music/` as `Artist - Title.ext`. They play in name order; a leading
number (`03 Artist - Title.xm`) sets the order and is not shown.
