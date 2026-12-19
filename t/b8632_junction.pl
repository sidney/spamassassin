#!/usr/bin/perl
# Bug 8632 CI probe: make "C:\cc dir" a junction to the directory above
# gcc's bin, then check that gcc runs from that spaced path.
use strict;
use warnings;
use File::Basename qw(dirname basename);

my ($bin) = grep { -f "$_\\gcc.exe" } split /;/, $ENV{PATH};
die "gcc.exe not on PATH\n" unless $bin;
$bin =~ s{[\\/]+$}{};
my $top = dirname($bin);
my $leaf = basename($bin);
print "b8632: gcc dir $bin (leaf $leaf)\n";

system('cmd', '/c', 'mklink', '/J', 'C:\\cc dir', $top) unless -d 'C:\\cc dir';
my $gcc = "C:\\cc dir\\$leaf\\gcc.exe";
print "b8632: $gcc exists=", (-f $gcc ? 1 : 0), "\n";

open(my $fh, '>', 't\\b8632_hello.c') or die "t\\b8632_hello.c: $!\n";
print $fh "int main(void) { return 0; }\n";
close $fh;
my $rc = system($gcc, '-O0', '-o', 't\\b8632_hello.exe', 't\\b8632_hello.c');
print "b8632: compile with spaced gcc, system LIST: status=$rc\n";
