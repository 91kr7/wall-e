#!/usr/bin/env bash
# Runs a command with a time limit, and stops it with all the processes it started.
# Usage: with-limit.sh <seconds> <command> [arguments]
# Exit code: the one of the command, or 124 when the limit is reached.

case "${1:-}" in '' | *[!0-9]* | 0) echo "usage: with-limit.sh <seconds> <command>" >&2; exit 2 ;; esac
[ $# -gt 1 ] || { echo "usage: with-limit.sh <seconds> <command>" >&2; exit 2; }

# macOS has no `timeout`, and perl is already a requirement of the workflow.
exec perl -e '
  my $limit = shift;
  my $pid = fork;
  die "fork failed\n" unless defined $pid;
  if (!$pid) { setpgrp(0, 0); exec @ARGV or do { warn "cannot run $ARGV[0]: $!\n"; exit 127 } }
  setpgrp($pid, $pid);
  my $stop = sub { kill "TERM", -$pid; sleep 3; kill "KILL", -$pid; exit $_[0] };
  $SIG{ALRM} = sub { warn "time limit of $limit seconds reached\n"; $stop->(124) };
  $SIG{TERM} = $SIG{INT} = $SIG{HUP} = sub { $stop->(143) };
  alarm $limit;
  waitpid $pid, 0;
  exit($? & 127 ? 128 + ($? & 127) : $? >> 8);
' "$@"
