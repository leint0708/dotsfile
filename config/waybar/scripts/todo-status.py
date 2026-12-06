#!/usr/bin/env python3
import html
import json
import os
import re

todo_path = os.path.expanduser("~/todo-list.md")
open_tasks = 0
done_tasks = 0
tooltip_lines = []

if os.path.exists(todo_path):
    with open(todo_path, "r", encoding="utf-8") as f:
        for raw in f:
            line = raw.rstrip("\n")
            if not line.strip():
                continue
            esc = html.escape(line)
            if re.match(r"^\s*#+\s+", line):
                heading = re.sub(r"^\s*#+\s+", "", esc)
                tooltip_lines.append(f"<span color='#fabd2f'><b>{heading}</b></span>")
            elif re.match(r"^\s*-\s*\[\s\]\s*", line):
                open_tasks += 1
                item = re.sub(r"^\s*-\s*\[\s\]\s*", "", esc)
                tooltip_lines.append(f"<span color='#fe8019'>☐</span> {item}")
            elif re.match(r"^\s*-\s*\[[xX]\]\s*", line):
                done_tasks += 1
                item = re.sub(r"^\s*-\s*\[[xX]\]\s*", "", esc)
                tooltip_lines.append(f"<span color='#928374'><s>☑ {item}</s></span>")
            else:
                tooltip_lines.append(esc)

if tooltip_lines:
    tooltip_lines.append("")
tooltip_lines.append("<span color='#a89984'><i>Click or SUPER + N to edit</i></span>")

text = f" {open_tasks}" if open_tasks > 0 else " 0"
print(json.dumps({
    "text": text,
    "tooltip": "\n".join(tooltip_lines),
    "class": "done" if open_tasks == 0 else "pending",
}))
