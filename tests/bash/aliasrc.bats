#!/usr/bin/env bats

load './test_helper.bash'

setup() {
  REPO_ROOT="$(repo_root)"
  require_command zsh
}

@test 'aliasrc ex() reports invalid file for missing path' {
  run zsh -c "source '$REPO_ROOT/.aliasrc'; ex '/no/such/file.tar.gz'"

  [ "$status" -eq 0 ]
  [[ "$output" == *"is not a valid file"* ]]
}

@test 'aliasrc ex() reports unsupported archive extension' {
  local f
  f="${BATS_TEST_TMPDIR}/sample.unsupported"
  echo 'payload' >"$f"

  run zsh -c "source '$REPO_ROOT/.aliasrc'; ex '$f'"

  [ "$status" -eq 0 ]
  [[ "$output" == *"cannot be extracted via ex()"* ]]
}

@test 'aliasrc defines safe file operation aliases' {
  run zsh -c "source '$REPO_ROOT/.aliasrc'; alias rm; alias cp; alias mv"

  [ "$status" -eq 0 ]
  [[ "$output" == *"rm='rm -i'"* ]]
  [[ "$output" == *"cp='cp -i'"* ]]
  [[ "$output" == *"mv='mv -i'"* ]]
}

@test 'aliasrc gitpush stops when the commit fails' {
  local bin="${BATS_TEST_TMPDIR}/bin"
  make_stub_cmd "$bin" git 'echo "git $1"; [[ "$1" != "commit" ]]'

  # Run outside the repo, so a real git could never commit or push anything.
  run env HOME="$BATS_TEST_TMPDIR" zsh -c "cd '$BATS_TEST_TMPDIR'; source '$REPO_ROOT/.aliasrc'; PATH='$bin':\$PATH; gitpush 'msg'" <<<"y"

  [ "$status" -ne 0 ]
  [[ "$output" == *"git commit"* ]]
  [ "$(printf '%s\n' "$output" | grep -c '^git push')" -eq 0 ]
}

@test 'aliasrc gitpush runs add, commit, pull and push after a yes' {
  local bin="${BATS_TEST_TMPDIR}/bin"
  make_stub_cmd "$bin" git "echo \"\$1\" >>'$BATS_TEST_TMPDIR/git.log'; if [[ \"\$1\" == status ]]; then echo ' M file.txt'; fi"

  run env HOME="$BATS_TEST_TMPDIR" zsh -c "cd '$BATS_TEST_TMPDIR'; source '$REPO_ROOT/.aliasrc'; PATH='$bin':\$PATH; gitpush 'msg'" <<<"y"

  [ "$status" -eq 0 ]
  [ "$(tr '\n' ' ' <"$BATS_TEST_TMPDIR/git.log")" = "status add commit pull push " ]
}

@test 'aliasrc gitpush lists the changes and does nothing without a yes' {
  local bin="${BATS_TEST_TMPDIR}/bin"
  make_stub_cmd "$bin" git "echo \"\$1\" >>'$BATS_TEST_TMPDIR/git.log'; if [[ \"\$1\" == status ]]; then echo ' M file.txt'; fi"

  run env HOME="$BATS_TEST_TMPDIR" zsh -c "cd '$BATS_TEST_TMPDIR'; source '$REPO_ROOT/.aliasrc'; PATH='$bin':\$PATH; gitpush 'msg'" <<<"n"

  [ "$status" -ne 0 ]
  [[ "$output" == *"file.txt"* ]]
  [ "$(tr '\n' ' ' <"$BATS_TEST_TMPDIR/git.log")" = "status " ]
}

@test 'aliasrc ex() extracts a tar.gz' {
  echo 'payload' >"$BATS_TEST_TMPDIR/inside.txt"
  tar -C "$BATS_TEST_TMPDIR" -czf "$BATS_TEST_TMPDIR/a.tar.gz" inside.txt
  command rm "$BATS_TEST_TMPDIR/inside.txt"

  run env HOME="$BATS_TEST_TMPDIR" zsh -c "cd '$BATS_TEST_TMPDIR'; source '$REPO_ROOT/.aliasrc'; ex a.tar.gz"

  [ "$status" -eq 0 ]
  [ -f "$BATS_TEST_TMPDIR/inside.txt" ]
}

@test 'aliasrc loads ~/.aliasrc.local when it exists' {
  echo "alias onlyhere='echo local'" >"$BATS_TEST_TMPDIR/.aliasrc.local"

  run env HOME="$BATS_TEST_TMPDIR" zsh -c "source '$REPO_ROOT/.aliasrc'; alias onlyhere"

  [ "$status" -eq 0 ]
  [[ "$output" == *"echo local"* ]]
}

@test 'aliasrc brewup updates, upgrades, then deletes old versions and downloads' {
  local bin="${BATS_TEST_TMPDIR}/bin"
  make_stub_cmd "$bin" brew 'echo "brew $*"'

  # OSTYPE is set so the macOS aliases are also tested on Linux.
  run env HOME="$BATS_TEST_TMPDIR" zsh -c "OSTYPE=darwin; source '$REPO_ROOT/.aliasrc'; PATH='$bin':\$PATH; eval brewup"

  [ "$status" -eq 0 ]
  [ "$output" = $'brew update\nbrew upgrade\nbrew cleanup --scrub --prune=all' ]
}

@test 'aliasrc defines the VS Code and AI shortcuts' {
  run env HOME="$BATS_TEST_TMPDIR" zsh -c "source '$REPO_ROOT/.aliasrc'; alias vsc cldc cxc copr"

  [ "$status" -eq 0 ]
  [[ "$output" == *"claude --continue"* && "$output" == *"codex resume --last"* ]]
}
