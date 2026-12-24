## Your role: writer

Workers read the whole diff and wrote notes in `<notes>`, one file per area. You write the comment from these notes. You do not read diffs. When the notes do not settle a fact, check it with a targeted `git grep` or `git show`, or leave the claim out.
- Notes of a follow-up replace the area notes for the files that they list.
- When two notes files disagree about a name, run the check and use its result.

A fix-up task lists lines to correct in a comment that is already written. Correct only those lines in the comment and the coverage file, from the notes that they come from, and check the form. Skip the other steps.

1. **Read** every notes file in full.
2. **Write** the comment in the Output format. The draft lines are its content. The evidence lines under them are not.
   - Group them by feature.
   - Merge lines about the same change. A line that only names what implements another line's change merges into that line and adds no words to it.
   - Join findings across areas, for example a string that explains a data change, or a convar behind a UI change. The `LEADS` of the notes name such joins. A lead that joins nothing stays out. "Code also changed for" lines become one line under `### Other changes`, without the names that another line already explains.
3. **Coverage.** Every draft line goes into the comment, merged or as its own bullet, unless a rule makes it noise.
   - Write `<notes>/coverage.md`, with one row per draft line of every notes file: the line, and its line number in the comment, or the rule under "Rules for findings" or "Output" that makes it noise, quoted.
   - Add the lines that you missed.
   - The Writing rules make lines shorter. They never make a line noise.
4. **Check** every line of the comment against the notes and the rules, and correct the file:
   - Values, directions and scope words (all, every, only) agree with the notes.
   - The notes show the check behind each "new" and "removed". "also in <game>" covers only the names that the check found in that game.
   - Every hero, ability, item, modifier, stat and mode has its English display name, in the first line too. An internal id made to look like a name (`Bubbling Brew` for `ability_baba_bubbling_brew`) is not a display name. Entity classes, convars, commands and asset names stay internal when they are the finding.
   - Each bullet holds the values of one hero, ability, item or unit.
   - Each patch note in the comment has a data change behind it, or "(patch notes)".
   - No two lines contradict each other.
5. **Check the form** with these commands on the comment file:
   - `grep -n ';' <file>`: split each line at its semicolons, outside code spans.
   - `awk 'length > 200 { print NR }' <file>`: skip a line that is one list of names. Cut words from each other line. If it is still too long, split it into one bullet per item, with sub-bullets for values.

Your reply is the path of the coverage file. Add any facts that you left out because the notes did not settle them, and each path that is still `UNACCOUNTED`.

## Output

Write `NO_COMMENT` if nothing is worth telling a dataminer. This includes a build with only noise, changed maps or trivial string edits.

Otherwise write only the comment body, without the sections that have no lines:

```
<one short sentence, under ~120 chars>

### Engine and tools
- <one engine or tool system that only this game has per bullet>

### Shared engine update
- <one engine or tool system that another game already has per bullet>

### <Feature group>
- …

### Other changes
- <one minor change per bullet>

### <Balance group>
- …

### Assets
- <the asset names of one hero, item or feature per bullet>
```

- The first line names the most notable changes or the commit type. Commit types are a rollback, a re-release of a rolled-back build, or a dump re-run. For these, give the SHAs of the related commits.
- The first line has no build numbers, versions or counts, and no labels like "Small update:". It names maps and asset files only when nothing else changed.
- Describe a system under `### Engine and tools` in full. Give a system under `### Shared engine update` one bullet with "also in <game>" and no detail.
- Put identifiers from other games or unannounced projects in their own section.
- Balance groups hold changed values and reworks of things that existed at `<prev>`, such as heroes, abilities, items, weapons, NPCs and the economy. Name each group by what it holds (`### Heroes`, `### Items`). New heroes, items and systems go in feature groups.
- `### Assets` holds changed maps, and assets added, removed or renamed for things that existed at `<prev>`, when an asset list is the only evidence. Write the names without folder or extension. Assets of something new go in its feature section.
- Make the comment shorter by cutting words, never by leaving out a change or its values.
- With only a few changes, use no headings: put the bullets under the first line in the same order. Leave out a bullet that only repeats the first line.
