use v5.36;

my $x = {};
if ( ref $x    # expect: U003
    eq 'HASH' ) { }
say 'ref' if ref $x;    # expect: U003
