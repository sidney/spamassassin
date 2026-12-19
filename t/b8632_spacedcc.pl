#!/usr/bin/perl
# Bug 8632 CI probe: put the compiler named by $Config{cc} at "/tmp/cc dir/"
# and check that it runs from there.
use strict;
use warnings;
use Config;
use File::Spec;

my @w = split ' ', $Config{cc};
my $c = shift @w;
unless ($c =~ m{/}) {
  my ($d) = grep { -x "$_/$c" } File::Spec->path;
  die "b8632: $c not on PATH\n" unless $d;
  $c = "$d/$c";
}
(my $b = $c) =~ s{.*/}{};
print "b8632: perl $^V, cc [$Config{cc}], compiler $c\n";

mkdir '/tmp/cc dir';
symlink($c, "/tmp/cc dir/$b") or die "b8632: symlink: $!\n";
open(my $fh, '>', '/tmp/b8632_hello.c') or die "b8632: hello.c: $!\n";
print $fh "int main(void) { return 0; }\n";
close $fh;
my $rc = system("/tmp/cc dir/$b", @w, '-o', '/tmp/b8632_hello', '/tmp/b8632_hello.c');
print "b8632: compile with spaced compiler, system LIST: status=$rc\n";
