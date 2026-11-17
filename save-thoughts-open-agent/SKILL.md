---
name: save-thoughts-open-agent
description: >-
  Exports this chat's assistant thoughts and commands to markdown, then opens
  that export in a new agent tab. Use when the user asks to save thoughts in a
  new agent tab, open thoughts in a new agent, or run save-thoughts-open-agent.
---

# Save Thoughts in a New Agent Tab

Export this chat's assistant thoughts and commands, then open them in a new agent tab.

## Default output

- Directory: `<cwd>/cursor/thoughts/`
- File: `YYYY-MM-DD-HH-MM-SS.md` (one file per save; does not overwrite earlier saves that day)
- Override the path if the user names one

Do not commit the file unless the user asks.

## Workflow

1. Resolve the workspace transcript folder:

   ```text
   ~/.cursor/projects/<workspace-slug>/agent-transcripts/
   ```

   `<workspace-slug>` is the workspace path with `/` replaced by `-`.

2. Run the existing exporter from the workspace root (newest `.jsonl` unless the user names another chat):

   ```bash
   python3 ~/.cursor/skills/save-thoughts/scripts/save_thoughts.py \
     --transcripts-dir "$HOME/.cursor/projects/<workspace-slug>/agent-transcripts" \
     --out-dir "$PWD/cursor/thoughts"
   ```

   Optional:

   - `--title "My title"`
   - `--out /path/to/file.md`
   - `--include-other-tools` (list non-shell tools too)

3. If the script reports that no transcript exists, say the chat is not on disk yet. Do not invent thoughts or commands, and do not open an agent tab.

4. Open a new agent tab with the Task tool:

   - `description`: `Saved thoughts`
   - `subagent_type`: `generalPurpose`
   - `run_in_background`: `true`
   - `prompt`: tell that agent to read the saved markdown file at its absolute path and reply with the thoughts and commands from that file. It must not edit the repository, re-run the commands, or replace values in the file.

5. Tell the user the saved path, how many thoughts and commands were written, and link the new tab as `[Saved thoughts](agent-id)` using the id returned by the Task tool.

## Values

The exporter writes thoughts and commands as they appear in the transcript. Do not replace secret-like values with `[redacted]`. Do not paste the whole export into a deeplink; the file is the source the new tab reads.
