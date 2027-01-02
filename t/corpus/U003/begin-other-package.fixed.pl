use v5.36;
use Ref::Util qw(is_plain_hashref);

BEGIN { package Foo; use Ref::Util qw(is_ref); }

my $x = {};
say 'hash' if is_plain_hashref($x);    # expect: U003
