#!/bin/sh
# Bug 8632 CI probe: build the tree, then run each test copy.
set +e
uname -a
ls -l /bin/sh
command -v perl
perl -V:cc -V:version -V:make
MAKE=$(command -v gmake || command -v make)
echo "b8632: make is $MAKE"
PERL_MM_USE_DEFAULT=1 perl Makefile.PL < /dev/null > /tmp/b8632_mfpl.log 2>&1
echo "b8632: Makefile.PL status=$?"
tail -15 /tmp/b8632_mfpl.log
$MAKE > /tmp/b8632_make.log 2>&1
echo "b8632: make status=$?"
tail -15 /tmp/b8632_make.log
ls -l spamc/config.h
perl t/b8632_spacedcc.pl
for t in t/spamc_randomize_hosts.t t/b8632_*.t; do
  echo "=== $t"
  perl -T -I. -Iblib/lib -It "$t" 2>&1
done
