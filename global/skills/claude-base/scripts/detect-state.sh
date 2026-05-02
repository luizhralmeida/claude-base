#!/usr/bin/env bash
# detect-state.sh
# Imprime JSON com estado da instalacao claude-base.
# Pure bash, sem dependencias de jq/python.

set -u

CLAUDE_DIR="$HOME/.claude"
INSTALL_DIR="$HOME/.claude-base"

bool() {
  if [ -e "$1" ]; then echo "true"; else echo "false"; fi
}

get_version() {
  if [ -f "$INSTALL_DIR/VERSION" ]; then
    cat "$INSTALL_DIR/VERSION" | tr -d '\n'
  else
    echo "not-installed"
  fi
}

get_git_commit() {
  if [ -d "$INSTALL_DIR/.git" ]; then
    git -C "$INSTALL_DIR" log -1 --format='%h' 2>/dev/null || echo "unknown"
  else
    echo "not-installed"
  fi
}

get_remote_commit() {
  if [ -d "$INSTALL_DIR/.git" ]; then
    git -C "$INSTALL_DIR" fetch --quiet 2>/dev/null
    git -C "$INSTALL_DIR" log -1 origin/main --format='%h' 2>/dev/null || \
      git -C "$INSTALL_DIR" log -1 origin/master --format='%h' 2>/dev/null || \
      echo "unknown"
  else
    echo "not-installed"
  fi
}

count_files_in() {
  if [ -d "$1" ]; then
    find "$1" -type f 2>/dev/null | wc -l | tr -d ' '
  else
    echo "0"
  fi
}

cat <<EOF
{
  "claude_dir_exists": $(bool "$CLAUDE_DIR"),
  "install_dir_exists": $(bool "$INSTALL_DIR"),
  "global_claude_md_exists": $(bool "$CLAUDE_DIR/CLAUDE.md"),
  "init_projeto_command_exists": $(bool "$CLAUDE_DIR/commands/init-projeto.md"),
  "update_command_exists": $(bool "$CLAUDE_DIR/commands/atualizar-claude-base.md"),
  "claude_base_skill_exists": $(bool "$CLAUDE_DIR/skills/claude-base/SKILL.md"),
  "project_template_exists": $(bool "$INSTALL_DIR/project-template"),
  "version": "$(get_version)",
  "installed_commit": "$(get_git_commit)",
  "remote_commit": "$(get_remote_commit)",
  "template_file_count": $(count_files_in "$INSTALL_DIR/project-template"),
  "global_skills_count": $(find "$CLAUDE_DIR/skills" -maxdepth 1 -mindepth 1 -type d 2>/dev/null | wc -l | tr -d ' '),
  "install_dir": "$INSTALL_DIR",
  "claude_dir": "$CLAUDE_DIR"
}
EOF
