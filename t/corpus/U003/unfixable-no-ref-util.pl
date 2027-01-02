use v5.36;
no Ref::Util;

my $x = {};
say 'hash' if ref $x eq 'HASH';    # expect: U003
