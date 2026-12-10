#!/usr/bin/env bats

load './test_helper.bash'

setup() {
  REPO_ROOT="$(repo_root)"
  require_command zsh

  TEST_HOME="${BATS_TEST_TMPDIR}/home-zsh"
  TEST_BIN="${TEST_HOME}/bin"
  mkdir -p "$TEST_HOME/.zplug" "$TEST_BIN"

  cat >"$TEST_HOME/.zplug/init.zsh" <<'ZPLUG'
# Minimal zplug shim for tests.
zplug() { return 0; }
ZPLUG
}

@test '.zshrc _check_zplug resolves HOME init path first' {
  run env HOME="$TEST_HOME" zsh -c "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; _check_zplug; printf '%s' \"\$ZPLUG_INIT_PATH\""

  [ "$status" -eq 0 ]
  [ "$output" = "$TEST_HOME/.zplug/init.zsh" ]
}

@test '.zshrc does not hard-fail when TERM_PROGRAM=vscode and code is missing' {
  run env HOME="$TEST_HOME" TERM_PROGRAM=vscode PATH="/usr/bin:/bin" zsh -c "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1"

  [ "$status" -eq 0 ]
}

@test '.zshrc does not hard-fail when fzf is missing' {
  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -c "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1"

  [ "$status" -eq 0 ]
}

@test '.zshrc codex stub provides current install guidance when codex is missing' {
  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; codex"

  [ "$status" -eq 0 ]
  [[ "$output" == *"Codex CLI not found."* ]]
  [[ "$output" == *"npm install -g @openai/codex"* ]]
}

@test '.zshrc codexr stub provides current install guidance when codex is missing' {
  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; codexr"

  [ "$status" -eq 0 ]
  [[ "$output" == *"Codex CLI not found."* ]]
  [[ "$output" == *"npm install -g @openai/codex"* ]]
}

@test '.zshrc does not hard-fail when codex completion is available' {
  make_stub_cmd "$TEST_BIN" codex 'if [[ "${1:-}" == "completion" && "${2:-}" == "zsh" ]]; then printf "%s\n" "# codex completion stub"; fi; exit 0'

  run env HOME="$TEST_HOME" PATH="$TEST_BIN:/usr/bin:/bin" zsh -c "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1"

  [ "$status" -eq 0 ]
}

@test '.zshrc binds Ctrl+Space to its own history widget when fzf exists' {
  make_stub_cmd "$TEST_BIN" fzf 'cat | head -n 1'

  run env HOME="$TEST_HOME" PATH="$TEST_BIN:/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; bindkey '^ '"

  [ "$status" -eq 0 ]
  [[ "$output" == *"_zshrc-fzf-history-widget"* ]]
}

@test '.zshrc keeps Ctrl+F bound to autosuggest-accept' {
  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; bindkey '^F'"

  [ "$status" -eq 0 ]
  [[ "$output" == *"autosuggest-accept"* ]]
}

@test '.zshrc still loads aliases when zplug is missing' {
  rm -rf "$TEST_HOME/.zplug"
  ln -s "$REPO_ROOT/.aliasrc" "$TEST_HOME/.aliasrc"

  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; alias rm"

  [ "$status" -eq 0 ]
  [[ "$output" == *"rm -i"* ]]
}


@test '.zshrc loads .aliasrc from the repo when ~/.aliasrc is not linked yet' {
  ln -s "$REPO_ROOT/.zshrc" "$TEST_HOME/.zshrc"

  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -ic "source '$TEST_HOME/.zshrc' >/dev/null 2>&1; alias gs"

  [ "$status" -eq 0 ]
  [[ "$output" == *"git status"* ]]
}

@test 'shell files have no syntax errors' {
  zsh -n "$REPO_ROOT/.zshrc"
  zsh -n "$REPO_ROOT/.aliasrc"
  bash -n "$REPO_ROOT/install.sh"
}

@test '.zshrc leaves all aliases to .aliasrc' {
  run grep -cE '^[[:space:]]*alias ' "$REPO_ROOT/.zshrc"

  [ "$output" = "0" ]
}

@test '.zshrc lets ~/.aliasrc.local override a shared alias' {
  ln -s "$REPO_ROOT/.aliasrc" "$TEST_HOME/.aliasrc"
  echo "alias gs='echo from-local'" >"$TEST_HOME/.aliasrc.local"

  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; alias gs"

  [ "$status" -eq 0 ]
  [[ "$output" == *"from-local"* ]]
}

@test '.zshrc devinfo runs and reports the OS' {
  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; devinfo"

  [ "$status" -eq 0 ]
  [[ "$output" == *"OS"* ]]
}

@test '.zshrc ghcs sends the question to the Copilot CLI' {
  make_stub_cmd "$TEST_BIN" copilot 'printf "%s\n" "$@"'

  run env HOME="$TEST_HOME" PATH="$TEST_BIN:/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; ghcs list big files"

  [ "$status" -eq 0 ]
  [[ "$output" == *"-p"* && "$output" == *"list big files"* ]]
}

@test '.zshrc ghcs says how to install the Copilot CLI when it is missing' {
  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; ghcs anything"

  [ "$status" -eq 1 ]
  [[ "$output" == *"Copilot CLI not found"* ]]
}

@test '.zshrc keeps commands that start with a space out of history' {
  run env HOME="$TEST_HOME" PATH="/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; [[ -o histignorespace ]] && echo ignored"

  [ "$status" -eq 0 ]
  [[ "$output" == *"ignored"* ]]
}

@test '.zshrc codexr makes Codex ask before changing anything' {
  make_stub_cmd "$TEST_BIN" codex 'printf "%s " "$@"'

  run env HOME="$TEST_HOME" PATH="$TEST_BIN:/usr/bin:/bin" zsh -ic "source '$REPO_ROOT/.zshrc' >/dev/null 2>&1; codexr"

  [ "$status" -eq 0 ]
  [[ "$output" == *"-s read-only -a on-request resume --all"* ]]
}
