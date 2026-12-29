use v5.36;

package Foo;
use Ref::Util qw(is_ref);

sub new ($class) { die 'class method' if is_ref($class); return bless {}, $class }    # expect: U003

package Bar;

use Ref::Util qw(:all);

sub code ($x) { return 1 if is_plain_coderef($x); return 0 }    # expect: U003

package Baz {
    use strict;
    use Ref::Util qw(is_plain_hashref);

    sub hash ($x) { return 1 if is_plain_hashref($x); return 0 }    # expect: U003
}

package main;
use Ref::Util qw(is_ref);

say 1 unless is_ref($ARGV[0]);    # expect: U003
