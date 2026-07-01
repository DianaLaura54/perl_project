#!/usr/bin/env perl
use strict;
use warnings;
use v5.20;

# ---------------------------------------------------------------------------
# todo.pl - a tiny command-line to-do list manager
#
# Usage:
#   ./todo.pl add "Buy milk"
#   ./todo.pl list
#   ./todo.pl done 2
#   ./todo.pl rm 2
#   ./todo.pl clear
#
# Tasks are stored one-per-line in ~/.todo.pl.tasks as:
#   <done_flag>\t<task text>
# ---------------------------------------------------------------------------

use File::Spec;
use Getopt::Long qw(GetOptionsFromArray);

my $DATA_FILE = File::Spec->catfile($ENV{HOME} // '.', '.todo.pl.tasks');

# ANSI colors (skip if not a terminal, e.g. piping to a file)
my %COLOR = (
    reset  => "\e[0m",
    green  => "\e[32m",
    red    => "\e[31m",
    yellow => "\e[33m",
    dim    => "\e[2m",
);
my $USE_COLOR = -t STDOUT ? 1 : 0;

sub c {
    my ($name, $text) = @_;
    return $text unless $USE_COLOR;
    return "$COLOR{$name}$text$COLOR{reset}";
}

sub load_tasks {
    my @tasks;
    return @tasks unless -e $DATA_FILE;

    open my $fh, '<', $DATA_FILE or die "Can't read $DATA_FILE: $!\n";
    while (my $line = <$fh>) {
        chomp $line;
        next unless length $line;
        my ($done, $text) = split /\t/, $line, 2;
        push @tasks, { done => $done ? 1 : 0, text => $text };
    }
    close $fh;
    return @tasks;
}

sub save_tasks {
    my (@tasks) = @_;
    open my $fh, '>', $DATA_FILE or die "Can't write $DATA_FILE: $!\n";
    for my $t (@tasks) {
        print {$fh} ($t->{done} ? 1 : 0), "\t", $t->{text}, "\n";
    }
    close $fh;
}

sub cmd_add {
    my (@args) = @_;
    my $text = join ' ', @args;
    die "Usage: todo.pl add <task text>\n" unless length $text;

    my @tasks = load_tasks();
    push @tasks, { done => 0, text => $text };
    save_tasks(@tasks);

    say c('green', "Added: ") . $text;
}

sub cmd_list {
    my @tasks = load_tasks();

    if (!@tasks) {
        say c('dim', "No tasks yet. Add one with: todo.pl add \"Something to do\"");
        return;
    }

    my $i = 0;
    for my $t (@tasks) {
        $i++;
        my $box = $t->{done} ? c('green', '[x]') : '[ ]';
        my $text = $t->{done} ? c('dim', $t->{text}) : $t->{text};
        printf "%2d. %s %s\n", $i, $box, $text;
    }
}

sub cmd_done {
    my ($n) = @_;
    die "Usage: todo.pl done <task number>\n" unless defined $n && $n =~ /^\d+$/;

    my @tasks = load_tasks();
    die "No such task: $n\n" unless $n >= 1 && $n <= @tasks;

    $tasks[$n - 1]{done} = 1;
    save_tasks(@tasks);
    say c('green', "Marked done: ") . $tasks[$n - 1]{text};
}

sub cmd_rm {
    my ($n) = @_;
    die "Usage: todo.pl rm <task number>\n" unless defined $n && $n =~ /^\d+$/;

    my @tasks = load_tasks();
    die "No such task: $n\n" unless $n >= 1 && $n <= @tasks;

    my ($removed) = splice(@tasks, $n - 1, 1);
    save_tasks(@tasks);
    say c('red', "Removed: ") . $removed->{text};
}

sub cmd_clear {
    save_tasks();
    say c('yellow', "All tasks cleared.");
}

sub usage {
    print <<"USAGE";
todo.pl - a tiny command-line to-do list

Usage:
  todo.pl add <text>     Add a new task
  todo.pl list            List all tasks (default if no command given)
  todo.pl done <n>        Mark task number <n> as done
  todo.pl rm <n>          Remove task number <n>
  todo.pl clear           Remove all tasks
  todo.pl help            Show this message
USAGE
}

# --- main -------------------------------------------------------------

my $cmd = shift @ARGV // 'list';

if    ($cmd eq 'add')   { cmd_add(@ARGV) }
elsif ($cmd eq 'list')  { cmd_list() }
elsif ($cmd eq 'done')  { cmd_done(@ARGV) }
elsif ($cmd eq 'rm')    { cmd_rm(@ARGV) }
elsif ($cmd eq 'clear') { cmd_clear() }
elsif ($cmd eq 'help' || $cmd eq '--help' || $cmd eq '-h') { usage() }
else {
    warn "Unknown command: $cmd\n\n";
    usage();
    exit 1;
}
