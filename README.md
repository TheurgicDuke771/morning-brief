# The Morning Brief

A newspaper-style PDF made every morning from your own RSS feeds and saved articles, for reading on an e-ink reader.

Each issue has:

- a front page with the top stories, the weather and the books you are reading
- a page of more news, tech headlines and, optionally, headlines in a second language
- a few full articles, sized to about 20 minutes of reading. Articles you saved in Readeck come first; long ones print their opening and a link to the rest.
- a lined page for notes

It runs on your own server from cron. Stories are chosen by plain rules, such as how many feeds cover the same story, how new it is, and how much you weight each feed.

## What it uses

| Part | Needed? | What for |
|---|---|---|
| [FreshRSS](https://freshrss.org) in Docker | yes | The stories. It is read through a read-only query inside the container. |
| [calibre](https://calibre-ebook.com) | yes | Hyphenation for the newspaper columns, and `ebook-convert` for the plain fallback PDF |
| Python 3.10+ with the packages in `requirements.txt` | yes | `PyQt6-WebEngine` lays out the pages and `pypdf` joins them |
| [Readeck](https://readeck.org) in Docker | optional | Saved articles printed in full, then marked as read |
| [Kavita](https://www.kavitareader.com) in Docker | optional | The "On the nightstand" box with reading progress |
| [Open-Meteo](https://open-meteo.com) | built in | Weather and air quality. Free, no key needed. Only your coordinates are sent. |

Anything optional that is missing is skipped, with a warning in the log.

On Debian and Raspberry Pi OS the packages are `calibre python3-requests python3-bs4 python3-lxml python3-pil python3-pyqt6 python3-pyqt6.qtwebengine python3-pypdf`.

## Setup

```sh
git clone <this repo> ~/morning-brief && cd ~/morning-brief
./get-fonts.sh                      # Libre Franklin, Playfair Display, Source Serif 4, UnifrakturCook (OFL)
$EDITOR settings.py                 # your feeds, city, page size, where the PDF goes
python3 paper.py                    # a test issue in out/, changes nothing
```

Put private values, such as user names, addresses or a `SEND_COMMAND` with your device's address, in `settings_local.py`. Any setting written there overrides `settings.py`, and git ignores the file.

To connect Readeck (optional, only for marking articles read): run `python3 readeck_read.py --connect` and approve the link within 5 minutes. The access key it gets can only change bookmarks. It is stored in `~/.config/morning-brief/` and never in the repo.

## Every morning

```cron
0 6 * * * cd $HOME/morning-brief && { timeout 900 python3 paper.py --publish || python3 daily.py --publish; } >> daily.log 2>&1
```

`--publish` does these things:
- remembers which articles were printed, so none repeats
- marks saved articles printed in full as read in Readeck
- hands the PDF on: it copies the file to `PUBLISH_DIR` and/or runs `SEND_COMMAND`, for example `scp` to your e-reader

Without `--publish`, a run only writes `out/Morning Brief <date>.pdf`.

If the newspaper layout fails, `daily.py` makes a plainer PDF from the same stories.

## Settings worth knowing

They are all in `settings.py`.

- **Your feeds**: `FULL_TEXT_FEEDS`, `TOP_WEIGHT` and `BRIEF_FEEDS` use feed names as FreshRSS shows them. A name matches every feed that starts with it, and the defaults are only examples.
- **Top story categories**: `TOP_CATEGORIES` sets, per FreshRSS category, how many top stories it may give and in what order they're printed.
- **Length**: `READ_MINUTES`, `FULL_ARTICLES`, `LONG_WORDS`, `WPM`
- **Second-language section**: `REGIONAL_*`, off by default
- **Your screen**: `SCREEN_INCHES` and `SCREEN_PX`, with examples for Kobo, Kindle and reMarkable. The page gets your screen's size and shape. Box sizes follow the page, and text keeps its real size (`TEXT_SCALE` to change that). How it adapts:
  - The number of front-page stories under the lead follows the screen size (`FRONT_STORIES` to fix it). Stories that don't fit move to "More news" on page 2.
  - When a box is full, summaries get shorter first. Then the lead photo shrinks, and the smaller details give way.
  - Below 130 mm page width (6–8-inch readers), articles use one column, the boxes beside the masthead are left out, and "In this issue" shows one line per article.
  - Tested at 6, 6.8, 7, 8, 10.2 and 11.8 inches.
- **Unwanted titles**: `JUNK` drops deals, coupons, puzzles and horoscopes.

## Notes

- On a headless machine, QtWebEngine prints GPU and Vulkan warnings. They are harmless.
- `paper.py` ends with `os._exit(0)` because Chromium can hang on exit. Keep the `timeout` in cron.
- An issue takes well under a minute, even on a small ARM board.

## Licence

MIT, see `LICENSE`. The fonts that `get-fonts.sh` downloads are under the SIL Open Font License.
