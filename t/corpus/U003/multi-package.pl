use v5.36;

package Foo;

sub new ($class) { die 'class method' if ref $class; return bless {}, $class }    # expect: U003

package Bar;

use Ref::Util qw(:all);

sub code ($x) { return 1 if ref $x eq 'CODE'; return 0 }    # expect: U003

package Baz {
    use strict;

    sub hash ($x) { return 1 if ref $x eq 'HASH'; return 0 }    # expect: U003
}

package main;

say 1 unless ref $ARGV[0];    # expect: U003
