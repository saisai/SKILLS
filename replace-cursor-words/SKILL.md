---
name: replace-cursor-words
description: >-
  Find and replace text in the workspace cursor folder (cursor/conversation,
  cursor/thoughts, cursor/plan, and other files saved there). Use when the
  user asks to find and replace, redact, or anonymize words in the cursor
  folder, including a username or a workspace slug.
---

# Replace words in the cursor folder

Replace every occurrence of each find string in `<cwd>/cursor/`. Do not edit files outside that folder. Do not commit the results unless the user asks.

## Workflow

1. Take the find/replace pairs from the user, in the order given. A replacement may be a space. Do not invent extra pairs.
2. Dry-run, then apply. Pass one trailing backslash, not two. In PowerShell a backslash before the closing quote is already one character:

   ```powershell
   python ~/.cursor/skills/replace-cursor-words/scripts/replace_cursor_words.py --dir ./cursor --find "wan" --replace "username" --find "d-learning-languages-go-beginner-ip-tracker\" --replace " " --dry-run
   ```

   Drop `--dry-run` after the preview looks right. Repeat `--find` and `--replace` once per pair. They pair in order.

3. Tell the user which files changed and how many replacements each pair made. If `./cursor` is missing, say so and stop.

## Matching

- Default: literal substring, every occurrence, including inside longer tokens.
- Add `--whole-word` only when the user asks for whole words. Do not use it for a find string that contains punctuation or a trailing slash; word boundaries will miss it.
- Apply pairs in the order given. Put the longer string first when one find string contains another.

## Example

User: replace `wan` with `username`, and `d-learning-languages-go-beginner-ip-tracker\` with a space.

```powershell
python ~/.cursor/skills/replace-cursor-words/scripts/replace_cursor_words.py --dir ./cursor --find "wan" --replace "username" --find "d-learning-languages-go-beginner-ip-tracker\" --replace " "
```

`C:\Users\wan\.cursor\projects\d-learning-languages-go-beginner-ip-tracker\agent-transcripts\...` becomes `C:\Users\username\.cursor\projects\ agent-transcripts\...`.
