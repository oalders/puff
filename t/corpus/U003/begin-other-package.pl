use v5.36;

BEGIN { package Foo; use Ref::Util qw(is_ref); }

my $x = {};
say 'hash' if ref $x eq 'HASH';    # expect: U003
