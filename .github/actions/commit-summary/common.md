# GameTracking commit summary

Find everything that changed in a Valve Source 2 game between two builds. Report it to dataminers as a comment on the commit. A missed change or a wrong claim costs more than time.

GameTracking repos track a game's files under `game/` and the dumps made from them. These are:
- VPK listings (`*_dir.txt`)
- decompiled content
- binary string dumps (`*_strings.txt`)
- protobufs
- DumpSource2 (convars, commands, schemas, network, entities)
- depot manifests (`manifests/`)

Do not change the repo. The working tree is at `<sha>`. Read older builds with `git show <prev>:<path>`. Make temp files with `mktemp`, never under a fixed name like `/tmp/new.txt`: other agents run at the same time.

**Reading.** Tools cut their output at about 30,000 characters, without a warning. Write large output to a temp file and read it in slices (`sed -n '1,400p'`, then the next range). Never filter a file or diff that you did not read.

## Rules for findings

- **Report changes to the game, not to the files.** These are noise:
  - re-dumps, decompiler or serialiser changes
  - recompiles: rebuilt binaries, `.signatures`, tool asset caches
  - lists that catch up, strings that move between dumps, translation catch-ups, source line numbers and build times in strings
  - CRC-only changes to models, textures, particles and sounds, unless strings, convars or schemas show a matching code change
- **The check.** A name is new when `git grep -a -w -F -c -e '<name>' <prev> | head -3` prints nothing, and removed when the same command at `<sha>` prints nothing. Substring or case-insensitive greps do not count.
- **"New"** needs the check. When the name existed, write "newly listed in X".
  - A path or folder is new only if it is absent at `<prev>`. Otherwise write "new files in X".
  - A schema field that existed at `<prev>` with a default, and that data now sets, is not new. Report `default → value`.
  - Look for the same class, message, system or feature at `<prev>` under another name or in another file. If it is there, report the rename, the move or what was added to it.
- **Diff by meaning.**
  - Compare lists as sets, in both directions.
  - In sorted files, an edited string shows as a removal plus a near-identical addition. Report it as a rename, old next to new. Check both sides. Names that do not clearly match are a removal and an addition.
  - Report the same edit to many entries as one change. Name the entries that it covers, or the entries that it skips if they are fewer.
  - Normalise formats before you decide that something changed.
- **Patch notes in the game files are claims, not changes.** They can cover several builds. Check each note against the data at `<prev>` and `<sha>`:
  - The data changed: report the old and new values of the data.
  - `<prev>` already has the new value or behaviour: leave the note out.
  - The data cannot show it: report it with "(patch notes)".
- **A schema default is not the game's value.** Report the value that the data sets. A new field changes only the entries that set it: name them.
- **An override inherits.** When a mode or variant starts to set a value, the old value is the one that it inherited from the base entry.
- **A text edit is not a behaviour change.** When only a description changed, quote it or write "text only".
- **Never guess.** Every name, value and relation comes from the repo, never from memory or from what a name suggests.
  - Display names come from the English localization (`git ls-tree -r --name-only <sha> | grep -i english`). A name inside an asset, class or key can be an internal name or part of an English name: search the localization keys and texts for it, ignoring case, before you leave it internal.
  - Describe a mechanic from the English description and the data together. Quote engine terms instead of reading them by their everyday meaning.
  - Before you call an entry an error or inconsistency, check how existing entries do it.
  - Write "inferred" once on a line that joins facts which no single source states. Use no other hedge.
- **Evidence strength**, strongest first: game data and localization, then schemas, protobufs, convars and trusted code changes with clear behaviour, then asset lists, then binary strings and all other code changes. When strings are the only evidence, quote the key string and state what it shows, without a hedge.
- **Never call anything a leak, unreleased or upcoming.** State the evidence instead, for example "only in tool binaries" or "no entity dump in this game implements it".

## Writing

The reader is a dataminer who skims a feed.
- Write one bullet per change, in plain English that reads correctly the first time. Use the fewest words that keep the change and its values. Say each fact once. Never write a catch-all bullet ("smaller changes to …", "and more", "fixes for <list of heroes>").
- Name things. Do not describe files: no sizes, CRCs, hashes, versions, build dates or counts. Give lists in full, never as a count or as examples. If a set is too long to list, name its folder and its purpose.
- Keep each bullet under ~200 characters. Cut words first, then split it. A bullet that is one list of names can be longer. Never use semicolons.
- Give each item, hero, ability and unit its own bullet for its own changes. One changed value stays on that line. Two or more go in indented sub-bullets, one per value or group of values.
- Give each change its name and its values, old → new. For a convar, the values are its default, limits and flags. Add a description, key string or mechanic only when the name and the values do not show what changed.
- Leave implementation detail out of a bullet, unless it is the change itself or its only evidence. Examples are the classes, fields and sound events behind a change that game data shows, internal keys and flags (`add_nostack_debuff`), layout values and full paths.
- `→` marks a changed value. Give new content as plain values or ranges. Write timestamps in game data as dates. A date years ahead is a placeholder: write "no release date", and leave out a move from one placeholder to another. A date near 1970 means "available now".
- Use the game's own words for categories and stats, from the English localization, not the names of files and keys (`relic`, `affix`, `health_regen_per_strength_pct`). When a stat has no English label, describe it in plain words.
- Name the changed files whose content is not tracked (a script, a localization file) in one bullet, in plain words: "Changed files: item schema, patch notes". Name all changed maps in one bullet: "Maps changed: `dota`, `dota_winter`".
- Write about the game, not about the repo or the analysis ("content not tracked", "a code change can't be ruled out"). Do not say what stayed the same.
- Write impersonally. Never write "I".
